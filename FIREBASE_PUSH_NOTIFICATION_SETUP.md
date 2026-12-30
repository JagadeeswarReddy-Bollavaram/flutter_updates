# Firebase Push Notification Setup Guide

This guide will help you set up Firebase Cloud Messaging (FCM) for push notifications in your Flutter app.

## Prerequisites

1. A Firebase project
2. Flutter development environment
3. Android Studio (for Android setup)
4. Xcode (for iOS setup)

## Step 1: Firebase Project Setup

### 1.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project"
3. Enter project name: "Flutter Updates" (or your preferred name)
4. Enable Google Analytics (optional but recommended)
5. Click "Create project"

### 1.2 Get Server Key

1. In Firebase Console, go to Project Settings (gear icon)
2. Click on "Cloud Messaging" tab
3. Copy the "Server key" - you'll need this for sending notifications
4. **IMPORTANT**: Replace `YOUR_FIREBASE_SERVER_KEY` in `FCMNotificationService` with this key

## Step 2: Android Setup

### 2.1 Add Android App to Firebase

1. In Firebase Console, click "Add app" and select Android
2. Enter package name: `com.example.test_app` (or your actual package name)
3. Enter app nickname: "Flutter Updates Android"
4. Click "Register app"

### 2.2 Download Configuration File

1. Download `google-services.json`
2. Place it in `android/app/` directory
3. **IMPORTANT**: Make sure the package name matches your app

### 2.3 Update Android Dependencies

Add to `android/build.gradle` (project level):

```gradle
buildscript {
    dependencies {
        // ... existing dependencies
        classpath 'com.google.gms:google-services:4.4.2'
    }
}
```

Add to `android/app/build.gradle` (app level):

```gradle
apply plugin: 'com.google.gms.google-services'

dependencies {
    // ... existing dependencies
    implementation platform('com.google.firebase:firebase-bom:33.7.0')
    implementation 'com.google.firebase:firebase-messaging'
}
```

### 2.4 Update Android Permissions

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />

<application>
    <!-- ... existing application tags ... -->
    
    <!-- FCM Service -->
    <service
        android:name="io.flutter.plugins.firebase.messaging.FlutterFirebaseMessagingService"
        android:exported="false">
        <intent-filter>
            <action android:name="com.google.firebase.MESSAGING_EVENT" />
        </intent-filter>
    </service>
</application>
```

## Step 3: iOS Setup

### 3.1 Add iOS App to Firebase

1. In Firebase Console, click "Add app" and select iOS
2. Enter bundle ID: `com.example.testApp` (or your actual bundle ID)
3. Enter app nickname: "Flutter Updates iOS"
4. Click "Register app"

### 3.2 Download Configuration File

1. Download `GoogleService-Info.plist`
2. Place it in `ios/Runner/` directory
3. **IMPORTANT**: Make sure the bundle ID matches your app

### 3.3 Update iOS Configuration

Add to `ios/Runner/Info.plist`:

```xml
<key>UIBackgroundModes</key>
<array>
    <string>fetch</string>
    <string>remote-notification</string>
</array>
```

### 3.4 Enable Push Notifications in Xcode

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner target
3. Go to "Signing & Capabilities"
4. Click "+ Capability"
5. Add "Push Notifications"
6. Add "Background Modes" and enable "Background fetch" and "Remote notifications"

## Step 4: Update Code Configuration

### 4.1 Update FCMNotificationService

In `lib/services/fcm_notification_service.dart`, replace:

```dart
static const String _serverKey = 'YOUR_FIREBASE_SERVER_KEY';
```

With your actual Firebase server key.

### 4.2 Update Server Endpoint (Optional)

If you have a backend server, replace:

```dart
Uri.parse('YOUR_SERVER_ENDPOINT/fcm-token')
```

With your actual server endpoint.

## Step 5: Testing

### 5.1 Test on Physical Device

Push notifications don't work on simulators. Test on a physical device.

### 5.2 Test FCM Token

1. Run the app
2. Go to Settings page
3. Check if FCM token is displayed
4. Copy the token for testing

### 5.3 Send Test Notification

1. Go to Firebase Console > Cloud Messaging
2. Click "Send your first message"
3. Enter title: "Test Notification"
4. Enter body: "This is a test message"
5. Click "Send test message"
6. Paste your FCM token
7. Click "Test"

### 5.4 Test from App

1. In the app, go to Settings
2. Click "Send Test" button
3. You should receive a push notification

## Step 6: Weekly Notification Setup

### 6.1 Server-Side Scheduling (Recommended)

For weekly notifications, implement server-side scheduling:

1. Store FCM tokens in your database
2. Create a cron job or scheduled task
3. Send notifications every week using FCM API

### 6.2 Client-Side Check

The current implementation checks for weekly notifications on app startup. For better reliability, implement server-side scheduling.

## Troubleshooting

### Common Issues

1. **No FCM Token**: Check Firebase configuration and permissions
2. **Notifications not received**: Test on physical device, check notification settings
3. **Background notifications not working**: Verify background modes and permissions
4. **iOS notifications not working**: Check APNs certificate and provisioning profile

### Debug Steps

1. Check Firebase Console for error logs
2. Verify FCM token is generated and valid
3. Test with Firebase Console test message
4. Check device notification settings
5. Verify app has notification permissions

## Security Notes

1. **Never expose server key in client code** - use environment variables
2. **Validate FCM tokens** on your server
3. **Implement proper authentication** for your API endpoints
4. **Use HTTPS** for all API calls

## Next Steps

1. Implement server-side notification scheduling
2. Add user preferences for notification types
3. Implement notification analytics
4. Add deep linking for notification taps
5. Implement notification history

## Useful Links

- [Firebase Console](https://console.firebase.google.com/)
- [FCM Documentation](https://firebase.google.com/docs/cloud-messaging)
- [Flutter FCM Plugin](https://pub.dev/packages/firebase_messaging)
- [FCM REST API](https://firebase.google.com/docs/cloud-messaging/http-server-ref) 