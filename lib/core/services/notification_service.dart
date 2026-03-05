import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:url_launcher/url_launcher.dart';
import '../database/note_model.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    // Default config for Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Default config for iOS
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestSoundPermission: true,
          requestBadgePermission: true,
          requestAlertPermission: true,
        );
    const WindowsInitializationSettings initializationSettingsWindows =
        WindowsInitializationSettings(
          appName: "journal_app",
          appUserModelId: 'com.subbar.jurnalspirit.journal_app',
          guid: '0097f400-0e12-4b9d-b7ac-f24a327b8a71',
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
          windows: initializationSettingsWindows,
        );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
    );
  }

  void _onDidReceiveNotificationResponse(NotificationResponse response) async {
    if (response.payload != null && response.payload!.isNotEmpty) {
      final url = Uri.parse(response.payload!);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        debugPrint('Could not launch \$url');
      }
    }
  }

  Future<void> scheduleReminderNotification(Note note) async {
    if (note.reminder == null || note.reminder!.isBefore(DateTime.now())) {
      return;
    }

    List<AndroidNotificationAction>? actions;
    if (note.link != null && note.link!.isNotEmpty) {
      actions = [
        const AndroidNotificationAction(
          'open_link_action',
          'Open Link',
          showsUserInterface: true,
        ),
      ];
    }

    AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'note_reminders_channel',
          'Note Reminders',
          channelDescription: 'Channel for note reminders',
          importance: Importance.max,
          priority: Priority.high,
          actions: actions,
        );

    NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: const DarwinNotificationDetails(),
    );

    // Using note.id as a basis for notification id. We'll use hashcode in case id is large.
    final notificationId = note.id;

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: notificationId,
      title:
          'Pengingat: ${note.title?.isNotEmpty == true ? note.title : "Catatan"}',
      body: note.content,
      scheduledDate: tz.TZDateTime.from(note.reminder!, tz.local),
      notificationDetails: platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: note.link,
    );
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id: id);
  }
}
