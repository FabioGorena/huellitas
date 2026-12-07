import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'models.dart';

class Reminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> initialize() async {
    if (!supported) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('ic_reminder'),
      ),
    );
  }

  Future<bool> enable() async {
    if (!supported) return false;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  static const details = NotificationDetails(
    android: AndroidNotificationDetails(
      'health_reminders',
      'Recordatorios de salud',
      channelDescription: 'Próximas vacunas y desparasitaciones',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> showSample() async {
    if (!supported) return;
    await _plugin.show(
      0,
      'Recordatorio de prueba',
      'Los avisos de Huellitas están activos en este teléfono.',
      details,
    );
  }

  Future<void> sync(List<Pet> pets) async {
    if (!supported) return;
    final plans = <int, (String, String, DateTime)>{};
    final now = DateTime.now();
    for (final pet in pets) {
      for (final entry in pet.entries.entries) {
        final due = entry.value.due;
        final prior = DateTime(due.year, due.month, due.day - 2, 9);
        final sameDay = DateTime(due.year, due.month, due.day, 9);
        final date = prior.isAfter(now) ? prior : sameDay;
        if (!date.isAfter(now)) continue;
        var id = '${pet.id}/${entry.key}'.codeUnits.fold<int>(
          0,
          (hash, unit) => (hash * 31 + unit) & 0x3fffffff,
        );
        while (id == 0 || plans.containsKey(id)) {
          id++;
        }
        plans[id] = (pet.name, entry.value.name, date);
      }
    }
    await _plugin.cancelAll();
    final sorted = plans.entries.toList()
      ..sort((a, b) => a.value.$3.compareTo(b.value.$3));
    for (final plan in sorted.take(60)) {
      final (pet, name, date) = plan.value;
      await _plugin.zonedSchedule(
        plan.key,
        'Próximo cuidado de $pet',
        name,
        tz.TZDateTime.from(date, tz.UTC),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
