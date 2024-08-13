// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// //LocalNotifications
// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

// class Notificate {
//   static Future initialize(
//       FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin) async {
//     var androidInitialize =
//         const AndroidInitializationSettings('mipmap/ic_launcher');
//     //var iOSInitialize = new IOSInitializationSettings();
//     var initializationsSettings = InitializationSettings(
//         android: androidInitialize, 
//         //iOS: iOSInitialize
//         );
//     await flutterLocalNotificationsPlugin.initialize(initializationsSettings);
//   }

//   static Future showBigTextNotification(
//       {
//       required int id,
//       required String title,
//       required String body,
//       var payload,
//       required FlutterLocalNotificationsPlugin fln}) async {
//     AndroidNotificationDetails androidPlatformChannelSpecifics =
//         const AndroidNotificationDetails(
//       'channel_six',
//       'channel_name',
//       playSound: true,
//       sound: RawResourceAndroidNotificationSound('notification'),
//       importance: Importance.max,
//       priority: Priority.high,
//     );

//     var not = NotificationDetails(
//         android: androidPlatformChannelSpecifics,
//         //iOS: IOSNotificationDetails()
//         );
//     await fln.show(0, title, body, not);
//   }
// }
