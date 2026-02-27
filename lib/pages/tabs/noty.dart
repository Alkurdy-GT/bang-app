import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as fln;
import "package:flutter_timezone/flutter_timezone.dart";
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';

class NotifyService {
  NotifyService._();
  static final NotifyService instance = NotifyService._();

  final fln.FlutterLocalNotificationsPlugin _plugin =
      fln.FlutterLocalNotificationsPlugin();

  bool _initialized = false;


  Future<void> init() async {
  if (_initialized) return;

  // 1. Initialize Timezones first
  tz.initializeTimeZones();
  final tzInfo = await FlutterTimezone.getLocalTimezone();
  tz.setLocalLocation(tz.getLocation(tzInfo.identifier));

  // 2. Setup Android Settings
  const androidInit = fln.AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = fln.InitializationSettings(android: androidInit);

  // 3. Await the actual initialization of the plugin
  await _plugin.initialize(
    initSettings,
    onDidReceiveNotificationResponse: (details) {
      // Handle tap if needed
    },
  );

  // 4. Create channels BEFORE requesting permissions
  await _createAllMoAzinChannels();

  // 5. Request permissions ONLY after initialization is confirmed
  final androidImpl = _plugin.resolvePlatformSpecificImplementation<
      fln.AndroidFlutterLocalNotificationsPlugin>();

  if (androidImpl != null) {
    // This is often where the null pointer happens if called too early
    try {
      await androidImpl.requestNotificationsPermission();
      await androidImpl.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint("Permission request failed: $e");
    }
  }

  _initialized = true;
}

  // Future<void> init() async {
  //   if (_initialized) return;

  //   await _plugin.show(
  //     999,
  //     'TEXT',
  //     'If you see this, notifications are working fine. You can safely ignore this message.',
  //     await _detailsForSelectedMoAzin(),
  //   );

  //   // timezone init
  //   tz.initializeTimeZones();

  //   final tzInfo = await FlutterTimezone.getLocalTimezone();
  //   final String currentTz = tzInfo.identifier;

  //   tz.setLocalLocation(tz.getLocation(currentTz));
  //   debugPrint('Current timezone: $currentTz');

  //   // plugin init
  //   const androidInit =
  //       fln.AndroidInitializationSettings('@mipmap/ic_launcher');

  //   final initSettings = fln.InitializationSettings(android: androidInit);

  //   await _plugin.initialize(initSettings);

  //   // android 13+ permission request
  //   final androidImpl = _plugin.resolvePlatformSpecificImplementation<
  //       fln.AndroidFlutterLocalNotificationsPlugin>();

  //   await androidImpl?.requestNotificationsPermission();
  //   await androidImpl?.requestExactAlarmsPermission();

  //   // create channels
  //   await _createAllMoAzinChannels();

  //   _initialized = true;
  // }

  Future<void> _createAllMoAzinChannels() async {
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        fln.AndroidFlutterLocalNotificationsPlugin>();

    if (androidImpl == null) return;

    // these must match files in res/raw
    final sounds = <String>[
      'mshari_bn_rashid_alafasi_fajr',
      'rabh_bn_darah_aljazairi',
      'ahmed_alkurdy',
      'abdolmbasit_abdolsamad',
      'abdolmonam_abdolmabdai',
      'ali_bn_ahmad_maka',
      'mansor_alzahrani',
      'nasir_alqatami',
      'muhsin_kara_suudi_arabistan',
    ];

    for (int i = 0; i < sounds.length; i++) {
      final channelId = 'moazin_$i';

      final channel = fln.AndroidNotificationChannel(
        channelId,
        'MoAzin ${i + 1}',
        description: 'Bang prayer notifications using selected MoAzin',
        importance: fln.Importance.max,
        sound: fln.RawResourceAndroidNotificationSound(sounds[i]),
        playSound: true,
      );

      await androidImpl.createNotificationChannel(channel);
    }
  }

  Future<int> getSelectedMoAzinIndex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('MoAzin') ?? 0;
  }

  Future<fln.NotificationDetails> _detailsForSelectedMoAzin() async {
    final index = await getSelectedMoAzinIndex();
    final channelId = 'moazin_$index';

    final android = fln.AndroidNotificationDetails(
      channelId,
      'MoAzin ${index + 1}',
      channelDescription: 'Bang prayer notifications',
      importance: fln.Importance.max,
      priority: fln.Priority.high,
    );

    return fln.NotificationDetails(android: android);
  }

  Future<void> sheduleAt({
    required int id,
    required DateTime when,
    required String title,
    required String body,
  }) async {
    await init(); // ensure everything ready

    final details = await _detailsForSelectedMoAzin();

    var tzTime = tz.TZDateTime.from(when, tz.local);

    // if time already passed today, skip (move to next day)
    if (tzTime.isBefore(tz.TZDateTime.now(tz.local))) {
      tzTime = tzTime.add(const Duration(days: 1));
      debugPrint(
          'Scheduled time for "$title" already passed today, moving to next day.');
    } else {
      debugPrint('Scheduled "$title" at $tzTime');
    }

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzTime,
      details,
      androidScheduleMode: fln.AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          fln.UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: fln.DateTimeComponents.time, // repeat daily at same time,
    );
  }

  Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAll();
  }

  Future<void> reschedulePrayerNotifications({
    required DateTime fajr,
    required DateTime dhuhr,
    required DateTime asr,
    required DateTime maghrib,
    required DateTime isha,
  }) async {
    await cancelAll();

    await sheduleAt(
      id: 0,
      when: fajr,
      title: 'الفجر',
      body: 'حان وقت صلاة الفجر',
    );

    await sheduleAt(
      id: 1,
      when: dhuhr,
      title: 'الظهر',
      body: 'حان وقت صلاة الظهر',
    );

    await sheduleAt(
      id: 2,
      when: asr,
      title: 'العصر',
      body: 'حان وقت صلاة العصر',
    );

    await sheduleAt(
      id: 3,
      when: maghrib,
      title: 'المغرب',
      body: 'حان وقت صلاة المغرب',
    );

    await sheduleAt(
      id: 4,
      when: isha,
      title: 'العشاء',
      body: 'حان وقت صلاة العشاء',
    );
  }
}
