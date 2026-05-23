import 'package:dio/dio.dart';
import 'package:smart_expense_tracker/core/constants/app_constants.dart';

/// Data model for a single chat message (user or assistant).
class ChatMessage {
  final String role;    // 'user' or 'assistant'
  final String content;

  const ChatMessage({required this.role, required this.content});

  Map<String, dynamic> toJson() => {'role': role, 'content': content};
}

/// Response returned by the FinBot API.
class ChatResponse {
  final String answer;
  final String? sessionId;

  const ChatResponse({required this.answer, this.sessionId});

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    return ChatResponse(
      answer: json['answer'] as String,
      sessionId: json['session_id'] as String?,
    );
  }
}

/// Calls the FinBot FastAPI chatbot server via Dio.
/// The server performs RAG over the user's Firestore expenses.
class ChatbotService {
  late final Dio _dio;

  ChatbotService() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.chatbotApiBaseUrl,
      connectTimeout: const Duration(seconds: AppConstants.apiTimeoutSeconds),
      receiveTimeout: const Duration(seconds: AppConstants.apiTimeoutSeconds),
      headers: {'Content-Type': 'application/json'},
    ));

    // Add logging in debug mode
    _dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: false,
    ));
  }

  /// Sends [message] to the FinBot API on behalf of [userId].
  /// [conversationHistory] provides context for multi-turn conversation.
  Future<ChatResponse> sendMessage({
    required String userId,
    required String message,
    List<ChatMessage> conversationHistory = const [],
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/chat/',
        data: {
          'user_id': userId,
          'message': message,
          'conversation_history':
              conversationHistory.map((m) => m.toJson()).toList(),
        },
      );

      if (response.data == null) {
        throw Exception('Empty response from chatbot API');
      }

      return ChatResponse.fromJson(response.data!);
    } on DioException catch (e) {
      // Map Dio errors to user-friendly messages
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('FinBot is taking too long to respond. Try again.');
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception(
            'Cannot connect to FinBot. Make sure the API server is running.');
      } else {
        throw Exception('FinBot error: ${e.message}');
      }
    }
  }

  /// Checks if the API server is reachable (health check).
  Future<bool> checkHealth() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/health');
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
