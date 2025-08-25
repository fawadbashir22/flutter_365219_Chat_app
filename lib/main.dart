// import 'package:chat_app/authentication/Authenticate.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:chat_app/authentication/LoginScren.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   print("Handling a background message: ${message.messageId}");
// }

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();
//   await FirebaseAuth.instance.signInAnonymously();
//   FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(debugShowCheckedModeBanner: false, home: Loginscren());
//   }
// }
// class MyApp extends StatefulWidget {
//   @override
//   _MyAppState createState() => _MyAppState();

// }

// class _MyAppState extends State<MyApp> {
//   String? _fcmToken;

//   void requestNotificationPermission() async {
//     await FirebaseMessaging.instance.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//     );
//   }
//   void initLocalNotifications() {
//   const AndroidInitializationSettings initializationSettingsAndroid =
//       AndroidInitializationSettings('@mipmap/ic_launcher');

//   const InitializationSettings initializationSettings =
//       InitializationSettings(android: initializationSettingsAndroid);

//   flutterLocalNotificationsPlugin.initialize(initializationSettings);
// }

//   void initFirebaseMessaging() {
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       print('📩 Foreground notification received!');
//       print('Title: ${message.notification?.title}');
//       print('Body: ${message.notification?.body}');
//     });

//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       print('🔔 Notification clicked!');
//     });
//   }

//   @override
//   void initState() {
//     super.initState();
//     getToken();
//     initFirebaseMessaging();
//     requestNotificationPermission();
//   }

//   void getToken() async {
//     String? token = await FirebaseMessaging.instance.getToken();
//     print("FCM Token: $token");
//     setState(() {
//       _fcmToken = token;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: Scaffold(
//         appBar: AppBar(title: Text("FCM Token")),
//         body: Center(child: Text(_fcmToken ?? "Fetching token...")),
//       ),
//     );
//   }
// }

import 'package:chat_app/authentication/LoginScren.dart'; // Your login screen
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

/// Handles background messages
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("🔙 Background message: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await FirebaseAuth.instance.signInAnonymously(); // Anonymous login
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? _fcmToken;

  // Local notification plugin instance
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    getToken();
    requestNotificationPermission();
    initFirebaseMessaging();
    initLocalNotifications();
    requestAndroidNotificationPermission();
  }

  void requestAndroidNotificationPermission() async {
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
  }

  // 🔑 Request permission (especially for iOS)
  void requestNotificationPermission() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  // 🔧 Get the FCM token
  void getToken() async {
    String? token = await FirebaseMessaging.instance.getToken();
    print("✅ FCM Token: $token");
    setState(() {
      _fcmToken = token;
    });

    // Optional: handle token refresh
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      print("🔁 Token refreshed: $newToken");
    });
  }

  // 💬 Foreground & background message handlers
  void initFirebaseMessaging() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📩 Foreground notification received!');
      print('Title: ${message.notification?.title}');
      print('Body: ${message.notification?.body}');

      if (message.notification != null) {
        showLocalNotification(message.notification!);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('🔔 Notification clicked!');
    });
  }

  // 🔔 Initialize local notification settings
  void initLocalNotifications() {
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
    );

    flutterLocalNotificationsPlugin.initialize(initSettings);
  }

  // 🖥 Show notification using flutter_local_notifications
  void showLocalNotification(RemoteNotification notification) {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'channel_id',
          'channel_name',
          importance: Importance.max,
          priority: Priority.high,
        );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    flutterLocalNotificationsPlugin.show(
      0,
      notification.title,
      notification.body,
      platformDetails,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: Loginscren());
  }
}
