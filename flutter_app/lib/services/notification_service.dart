import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:smart_expense_tracker/core/constants/app_constants.dart';

/// Manages local and push notifications using flutter_local_notifications
/// and Firebase Cloud Messaging (FCM).
class NotificationService {
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  // ── Initialization ────────────────────────────────────────────────────────

  /// Initialize the notification service. Call this once from main.dart or
  /// after the user logs in.
  Future<void> initialize() async {
    // Request permission on iOS
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Android initialization settings
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(initSettings);

    // Create the Android notification channel
    await _createNotificationChannel();

    // Handle foreground FCM messages by showing a local notification
    FirebaseMessaging.onMessage.listen(_onFcmMessage);
  }

  /// Creates the Android notification channel for the app.
  Future<void> _createNotificationChannel() async {
    const channel = AndroidNotificationChannel(
      AppConstants.notifChannelId,
      AppConstants.notifChannelName,
      description: 'Smart Expense Tracker notifications',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// Handles incoming FCM messages while the app is in the foreground.
  Future<void> _onFcmMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification != null) {
      await _showLocalNotification(
        id: AppConstants.notifExpenseLoggedId,
        title: notification.title ?? AppConstants.appName,
        body: notification.body ?? '',
      );
    }
  }

  // ── FCM Token ─────────────────────────────────────────────────────────────

  /// Retrieves the FCM token and saves it to the user's Firestore document.
  Future<void> saveTokenToFirestore(String userId) async {
    try {
      final token = await _fcm.getToken();
      if (token != null) {
        await FirebaseFirestore.instance
            .collection(AppConstants.usersCollection)
            .doc(userId)
            .update({'fcmToken': token});
      }

      // Listen for token refresh
      _fcm.onTokenRefresh.listen((newToken) async {
        await FirebaseFirestore.instance
            .collection(AppConstants.usersCollection)
            .doc(userId)
            .update({'fcmToken': newToken});
      });
    } catch (e) {
      // Token save failure is non-critical
    }
  }

  // ── Specific Notifications ────────────────────────────────────────────────

  /// Shows "Expense Logged ✅" notification after an expense is saved.
  Future<void> showExpenseLoggedNotification({
    required String title,
    required double amount,
    required String currency,
  }) async {
    await _showLocalNotification(
      id: AppConstants.notifExpenseLoggedId,
      title: 'Expense Logged ✅',
      body: '$title — ${amount.toStringAsFixed(2)} $currency',
    );
  }

  /// Shows "⚠️ Budget Alert" at the 80% threshold.
  Future<void> showBudgetWarningNotification({
    required String percentage,
  }) async {
    await _showLocalNotification(
      id: AppConstants.notifBudgetAlertId,
      title: '⚠️ Budget Alert',
      body: "You've used $percentage% of your monthly budget.",
    );
  }

  /// Shows "🚨 Budget Exceeded" at the 100% threshold.
  Future<void> showBudgetExceededNotification() async {
    await _showLocalNotification(
      id: AppConstants.notifBudgetAlertId,
      title: '🚨 Budget Exceeded',
      body: "You've gone over your monthly limit!",
    );
  }

  /// Shows a daily reminder notification.
  Future<void> showDailyReminderNotification() async {
    await _showLocalNotification(
      id: AppConstants.notifDailyReminderId,
      title: '💸 Daily Check-in',
      body: "Don't forget to log today's expenses.",
    );
  }

  // ── Core Show Method ──────────────────────────────────────────────────────

  /// Shows a local notification with the given [id], [title], and [body].
  Future<void> _showLocalNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      AppConstants.notifChannelId,
      AppConstants.notifChannelName,
      channelDescription: 'Smart Expense Tracker notifications',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(id, title, body, details);
  }
}
