// import 'dart:async';
// import 'dart:convert';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;

// class FCMNotificationService {
//   static final FCMNotificationService _instance =
//       FCMNotificationService._internal();
//   factory FCMNotificationService() => _instance;
//   FCMNotificationService._internal();

//   static final FirebaseMessaging _firebaseMessaging =
//       FirebaseMessaging.instance;

//   // TODO: Replace with your Firebase project configuration
//   static const String _serverKey =
//       'YOUR_FIREBASE_SERVER_KEY'; // Get from Firebase Console > Project Settings > Cloud Messaging
//   static const String _fcmUrl = 'https://fcm.googleapis.com/fcm/send';

//   static const String _lastNotificationKey = 'last_weekly_notification';
//   static const String _notificationEnabledKey = 'notification_enabled';
//   static const String _fcmTokenKey = 'fcm_token';

//   /// Initialize the FCM service
//   static Future<void> initialize() async {
//     // Initialize Firebase
//     await Firebase.initializeApp();

//     // Request notification permissions
//     await _requestPermissions();

//     // Setup FCM message handlers
//     _setupFCMHandlers();

//     // Get and store FCM token
//     await _getAndStoreFCMToken();
//   }

//   /// Request notification permissions
//   static Future<void> _requestPermissions() async {
//     NotificationSettings settings = await _firebaseMessaging.requestPermission(
//       alert: true,
//       announcement: false,
//       badge: true,
//       carPlay: false,
//       criticalAlert: false,
//       provisional: false,
//       sound: true,
//     );

//     if (settings.authorizationStatus == AuthorizationStatus.authorized) {
//       print('✅ User granted FCM permission');
//     } else if (settings.authorizationStatus ==
//         AuthorizationStatus.provisional) {
//       print('⚠️ User granted provisional FCM permission');
//     } else {
//       print('❌ User declined FCM permission');
//     }
//   }

//   /// Setup FCM message handlers
//   static void _setupFCMHandlers() {
//     // Handle background messages
//     FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

//     // Handle foreground messages
//     FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

//     // Handle notification tap when app is in background
//     FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

//     // Handle notification tap when app is terminated
//     _handleInitialMessage();
//   }

//   /// Background message handler
//   static Future<void> _firebaseMessagingBackgroundHandler(
//       RemoteMessage message) async {
//     await Firebase.initializeApp();
//     print('📱 Handling background message: ${message.messageId}');
//     print('📱 Message data: ${message.data}');

//     // Process the notification data
//     await _processNotificationData(message.data);
//   }

//   /// Handle foreground messages
//   static Future<void> _handleForegroundMessage(RemoteMessage message) async {
//     print('📱 Got foreground message: ${message.messageId}');
//     print(' Message data: ${message.data}');
//     print(
//         ' Notification: ${message.notification?.title} - ${message.notification?.body}');

//     // Show in-app notification or update UI
//     await _processNotificationData(message.data);
//   }

//   /// Handle notification tap
//   static Future<void> _handleNotificationTap(RemoteMessage message) async {
//     print('👆 Notification tapped: ${message.messageId}');
//     print('👆 Message data: ${message.data}');

//     // Navigate to specific page based on notification data
//     _handleNotificationNavigation(message.data);
//   }

//   /// Handle initial message (when app is opened from terminated state)
//   static Future<void> _handleInitialMessage() async {
//     RemoteMessage? initialMessage =
//         await _firebaseMessaging.getInitialMessage();
//     if (initialMessage != null) {
//       print(' App opened from terminated state via notification');
//       _handleNotificationNavigation(initialMessage.data);
//     }
//   }

//   /// Process notification data
//   static Future<void> _processNotificationData(
//       Map<String, dynamic> data) async {
//     // Update last notification time
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(
//         _lastNotificationKey, DateTime.now().toIso8601String());

//     // Handle specific notification types
//     final notificationType = data['type'] ?? 'general';
//     switch (notificationType) {
//       case 'weekly_update':
//         print('📅 Weekly update notification received');
//         break;
//       case 'breaking_news':
//         print('🚨 Breaking news notification received');
//         break;
//       default:
//         print('📢 General notification received');
//     }
//   }

//   /// Handle notification navigation
//   static void _handleNotificationNavigation(Map<String, dynamic> data) {
//     // TODO: Implement navigation logic based on notification data
//     final route = data['route'] ?? 'home';
//     final page = data['page'] ?? 'main';

//     print('🧭 Navigate to: $route/$page');

//     // Example navigation logic:
//     // Get.toNamed('/$route');
//     // or
//     // Get.to(() => SpecificPage());
//   }

//   /// Get and store FCM token
//   static Future<void> _getAndStoreFCMToken() async {
//     try {
//       String? token = await _firebaseMessaging.getToken();
//       if (token != null) {
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString(_fcmTokenKey, token);

//         // Send token to server - server will handle weekly scheduling
//         await _sendTokenToServer(token);
//       }
//     } catch (e) {
//       print('❌ Error getting FCM token: $e');
//     }
//   }

//   /// Send FCM token to your server
//   static Future<void> _sendTokenToServer(String token) async {
//     try {
//       // TODO: Replace with your server endpoint
//       final response = await http.post(
//         Uri.parse(
//             'YOUR_SERVER_ENDPOINT/fcm-token'), // Replace with your server URL
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer YOUR_API_KEY', // Replace with your API key
//         },
//         body: jsonEncode({
//           'token': token,
//           'platform': 'flutter',
//           'app_version': '1.0.0', // You can get this from package_info_plus
//           'user_id': 'user123', // Replace with actual user ID
//         }),
//       );

//       if (response.statusCode == 200) {
//         print('✅ FCM token sent to server successfully');
//       } else {
//         print('❌ Failed to send FCM token to server: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('❌ Error sending FCM token to server: $e');
//     }
//   }

//   /// Check if weekly notification should be sent
//   static Future<void> _checkWeeklyNotification() async {
//     final prefs = await SharedPreferences.getInstance();
//     final isEnabled = prefs.getBool(_notificationEnabledKey) ?? true;

//     if (!isEnabled) return;

//     final lastNotification = prefs.getString(_lastNotificationKey);
//     final now = DateTime.now();

//     // Check if we should send notification (once per week)
//     if (lastNotification != null) {
//       final lastDate = DateTime.parse(lastNotification);
//       final daysSinceLastNotification = now.difference(lastDate).inDays;

//       if (daysSinceLastNotification < 7) {
//         print(
//             ' Weekly notification already sent ${daysSinceLastNotification} days ago');
//         return;
//       }
//     }

//     // Send weekly notification
//     await _sendWeeklyNotification();
//   }

//   /// Send weekly notification via FCM
//   static Future<void> _sendWeeklyNotification() async {
//     try {
//       final token = await _getStoredFCMToken();
//       if (token == null) {
//         print('❌ No FCM token available');
//         return;
//       }

//       final response = await http.post(
//         Uri.parse(_fcmUrl),
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'key=$_serverKey',
//         },
//         body: jsonEncode({
//           'to': token,
//           'notification': {
//             'title': 'Weekly Flutter Updates',
//             'body': 'Check out the latest Flutter news, packages, and updates!',
//             'sound': 'default',
//             'badge': '1',
//           },
//           'data': {
//             'type': 'weekly_update',
//             'route': 'home',
//             'page': 'weekly_updates',
//             'timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
//           },
//           'android': {
//             'priority': 'high',
//             'notification': {
//               'channel_id': 'weekly_updates',
//               'priority': 'high',
//               'default_sound': true,
//               'default_vibrate_timings': true,
//             },
//           },
//           'apns': {
//             'payload': {
//               'aps': {
//                 'alert': {
//                   'title': 'Weekly Flutter Updates',
//                   'body':
//                       'Check out the latest Flutter news, packages, and updates!',
//                 },
//                 'badge': 1,
//                 'sound': 'default',
//               },
//             },
//           },
//         }),
//       );

//       if (response.statusCode == 200) {
//         print('✅ Weekly notification sent successfully');
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString(
//             _lastNotificationKey, DateTime.now().toIso8601String());
//       } else {
//         print('❌ Failed to send weekly notification: ${response.statusCode}');
//         print('Response: ${response.body}');
//       }
//     } catch (e) {
//       print('❌ Error sending weekly notification: $e');
//     }
//   }

//   /// Get stored FCM token
//   static Future<String?> _getStoredFCMToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_fcmTokenKey);
//   }

//   /// Enable/disable notifications
//   static Future<void> setNotificationEnabled(bool enabled) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool(_notificationEnabledKey, enabled);

//     if (enabled) {
//       await _getAndStoreFCMToken();
//     }
//   }

//   /// Check if notifications are enabled
//   static Future<bool> isNotificationEnabled() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getBool(_notificationEnabledKey) ?? true;
//   }

//   /// Get FCM token
//   static Future<String?> getFCMToken() async {
//     return await _getStoredFCMToken();
//   }

//   /// Send test notification
//   static Future<void> sendTestNotification() async {
//     try {
//       final token = await _getStoredFCMToken();
//       if (token == null) {
//         print('❌ No FCM token available for test notification');
//         return;
//       }

//       final response = await http.post(
//         Uri.parse(_fcmUrl),
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'key=$_serverKey',
//         },
//         body: jsonEncode({
//           'to': token,
//           'notification': {
//             'title': 'Test Notification',
//             'body': 'This is a test notification from Flutter Updates app!',
//             'sound': 'default',
//           },
//           'data': {
//             'type': 'test',
//             'route': 'home',
//             'page': 'test',
//           },
//         }),
//       );

//       if (response.statusCode == 200) {
//         print('✅ Test notification sent successfully');
//       } else {
//         print('❌ Failed to send test notification: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('❌ Error sending test notification: $e');
//     }
//   }

//   /// Subscribe to topic
//   static Future<void> subscribeToTopic(String topic) async {
//     try {
//       await _firebaseMessaging.subscribeToTopic(topic);
//       print('✅ Subscribed to topic: $topic');
//     } catch (e) {
//       print('❌ Error subscribing to topic $topic: $e');
//     }
//   }

//   /// Unsubscribe from topic
//   static Future<void> unsubscribeFromTopic(String topic) async {
//     try {
//       await _firebaseMessaging.unsubscribeFromTopic(topic);
//       print('✅ Unsubscribed from topic: $topic');
//     } catch (e) {
//       print('❌ Error unsubscribing from topic $topic: $e');
//     }
//   }
// }
