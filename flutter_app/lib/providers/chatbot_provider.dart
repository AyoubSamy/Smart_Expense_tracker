import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_expense_tracker/providers/auth_provider.dart';
import 'package:smart_expense_tracker/services/chatbot_service.dart';

// ── Service Provider ───────────────────────────────────────────────────────

/// Provides the singleton [ChatbotService] instance.
final chatbotServiceProvider =
    Provider<ChatbotService>((ref) => ChatbotService());

// ── Chat Message Model ─────────────────────────────────────────────────────

/// A chat message as displayed in the UI (adds timestamp + isUser flag).
class UiChatMessage {
  final String content;
  final bool isUser;       // True if sent by the user, false if by FinBot
  final DateTime timestamp;
  final bool isError;      // True if this is an error message

  const UiChatMessage({
    required this.content,
    required this.isUser,
    required this.timestamp,
    this.isError = false,
  });
}

// ── Chatbot State ──────────────────────────────────────────────────────────

/// Holds the state for the chatbot screen.
class ChatbotState {
  final List<UiChatMessage> messages;
  final bool isTyping;     // True while waiting for the API response
  final String? error;

  const ChatbotState({
    this.messages = const [],
    this.isTyping = false,
    this.error,
  });

  ChatbotState copyWith({
    List<UiChatMessage>? messages,
    bool? isTyping,
    String? error,
  }) {
    return ChatbotState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
      error: error,
    );
  }
}

// ── Chatbot Notifier ───────────────────────────────────────────────────────

/// Manages the chatbot conversation state and API calls.
class ChatbotNotifier extends StateNotifier<ChatbotState> {
  final ChatbotService _service;
  final String _userId;

  ChatbotNotifier(this._service, this._userId)
      : super(ChatbotState(messages: [
          // Greeting message shown on first open
          UiChatMessage(
            content:
                "Hi! I'm FinBot 🤖 — your personal finance advisor. Ask me anything about your spending.",
            isUser: false,
            timestamp: DateTime.now(),
          ),
        ]));

  /// Sends [text] to the FinBot API and appends both user and assistant messages.
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Append the user's message
    final userMsg = UiChatMessage(
      content: text.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isTyping: true,
    );

    try {
      // Build conversation history from current messages (excluding greeting)
      final history = state.messages
          .skip(1) // Skip the initial greeting
          .map((m) => ChatMessage(
                role: m.isUser ? 'user' : 'assistant',
                content: m.content,
              ))
          .toList();

      // Call the API
      final response = await _service.sendMessage(
        userId: _userId,
        message: text.trim(),
        conversationHistory: history,
      );

      // Append the assistant's response
      final botMsg = UiChatMessage(
        content: response.answer,
        isUser: false,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, botMsg],
        isTyping: false,
      );
    } catch (e) {
      // Append an error message in the chat
      final errorMsg = UiChatMessage(
        content: e.toString().replaceFirst('Exception: ', ''),
        isUser: false,
        timestamp: DateTime.now(),
        isError: true,
      );
      state = state.copyWith(
        messages: [...state.messages, errorMsg],
        isTyping: false,
      );
    }
  }

  /// Clears all messages and resets to the initial greeting.
  void clearConversation() {
    state = ChatbotState(messages: [
      UiChatMessage(
        content:
            "Hi! I'm FinBot 🤖 — your personal finance advisor. Ask me anything about your spending.",
        isUser: false,
        timestamp: DateTime.now(),
      ),
    ]);
  }
}

/// Provider for [ChatbotNotifier]. Requires an authenticated user.
final chatbotNotifierProvider =
    StateNotifierProvider<ChatbotNotifier, ChatbotState>((ref) {
  final authState = ref.watch(authStateProvider);
  final userId = authState.value?.uid ?? '';
  return ChatbotNotifier(ref.watch(chatbotServiceProvider), userId);
});
