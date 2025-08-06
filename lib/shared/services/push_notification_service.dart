import 'package:firebase_messaging/firebase_messaging.dart';

/// A service wrapper for Firebase Cloud Messaging (FCM).
/// This centralizes all push notification logic.
class PushNotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // Request permission for iOS
    await _fcm.requestPermission();

    // Get the FCM token for this device
    final token = await _fcm.getToken();
    print('Firebase Messaging Token: $token');

    // TODO: Save this token to the user's profile in Firestore to send targeted notifications.

    // Handle incoming messages while the app is in the foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');
      print('Message data: ${message.data}');

      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
        // You can show a local notification here using a package like `flutter_local_notifications`.
      }
    });

    // Handle messages when the app is opened from a terminated state
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('A new onMessageOpenedApp event was published!');
      // TODO: Navigate to a specific screen based on the message content.
    });
  }
}
