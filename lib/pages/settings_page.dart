// import 'package:flutter/material.dart';
// import 'package:test_app/services/fcm_notification_service.dart';

// class SettingsPage extends StatefulWidget {
//   const SettingsPage({super.key});

//   @override
//   State<SettingsPage> createState() => _SettingsPageState();
// }

// class _SettingsPageState extends State<SettingsPage> {
//   bool _notificationsEnabled = true;
//   String? _fcmToken;
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadSettings();
//   }

//   Future<void> _loadSettings() async {
//     setState(() {
//       _isLoading = true;
//     });

//     final enabled = await FCMNotificationService.isNotificationEnabled();
//     final token = await FCMNotificationService.getFCMToken();

//     setState(() {
//       _notificationsEnabled = enabled;
//       _fcmToken = token;
//       _isLoading = false;
//     });
//   }

//   Future<void> _toggleNotifications(bool value) async {
//     setState(() {
//       _isLoading = true;
//     });

//     await FCMNotificationService.setNotificationEnabled(value);

//     setState(() {
//       _notificationsEnabled = value;
//       _isLoading = false;
//     });

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(value
//             ? 'Push notifications enabled'
//             : 'Push notifications disabled'),
//         backgroundColor: value ? Colors.green : Colors.orange,
//       ),
//     );
//   }

//   Future<void> _sendTestNotification() async {
//     setState(() {
//       _isLoading = true;
//     });

//     await FCMNotificationService.sendTestNotification();

//     setState(() {
//       _isLoading = false;
//     });

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Test push notification sent!'),
//         backgroundColor: Colors.green,
//       ),
//     );
//   }

//   Future<void> _subscribeToWeeklyUpdates() async {
//     setState(() {
//       _isLoading = true;
//     });

//     await FCMNotificationService.subscribeToTopic('weekly_updates');

//     setState(() {
//       _isLoading = false;
//     });

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Subscribed to weekly updates!'),
//         backgroundColor: Colors.green,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Push Notification Settings'),
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Card(
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Push Notifications',
//                             style: Theme.of(context)
//                                 .textTheme
//                                 .titleLarge
//                                 ?.copyWith(
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                           ),
//                           const SizedBox(height: 16),
//                           SwitchListTile(
//                             title: const Text('Enable Push Notifications'),
//                             subtitle: const Text(
//                                 'Receive push notifications about Flutter updates'),
//                             value: _notificationsEnabled,
//                             onChanged: _toggleNotifications,
//                           ),
//                           const SizedBox(height: 16),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: ElevatedButton.icon(
//                                   onPressed: _notificationsEnabled
//                                       ? _sendTestNotification
//                                       : null,
//                                   icon: const Icon(Icons.notifications),
//                                   label: const Text('Send Test'),
//                                 ),
//                               ),
//                               const SizedBox(width: 16),
//                               Expanded(
//                                 child: ElevatedButton.icon(
//                                   onPressed: _notificationsEnabled
//                                       ? _subscribeToWeeklyUpdates
//                                       : null,
//                                   icon: const Icon(Icons.subscriptions),
//                                   label: const Text('Subscribe'),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   Card(
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'FCM Token',
//                             style: Theme.of(context)
//                                 .textTheme
//                                 .titleLarge
//                                 ?.copyWith(
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                           ),
//                           const SizedBox(height: 8),
//                           if (_fcmToken != null)
//                             Container(
//                               padding: const EdgeInsets.all(12),
//                               decoration: BoxDecoration(
//                                 color: Colors.grey[100],
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               child: SelectableText(
//                                 _fcmToken!,
//                                 style: Theme.of(context).textTheme.bodySmall,
//                               ),
//                             )
//                           else
//                             const Text('Token not available'),
//                           const SizedBox(height: 8),
//                           TextButton.icon(
//                             onPressed: _loadSettings,
//                             icon: const Icon(Icons.refresh),
//                             label: const Text('Refresh Token'),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   Card(
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Setup Instructions',
//                             style: Theme.of(context)
//                                 .textTheme
//                                 .titleLarge
//                                 ?.copyWith(
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                           ),
//                           const SizedBox(height: 8),
//                           const Text(
//                             '1. Configure Firebase project\n'
//                             '2. Add google-services.json (Android)\n'
//                             '3. Add GoogleService-Info.plist (iOS)\n'
//                             '4. Update server key in FCMNotificationService\n'
//                             '5. Test on physical device',
//                             style: TextStyle(fontSize: 12),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }
// }
