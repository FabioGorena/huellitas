import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huellitas/models.dart';
import 'package:huellitas/reminders.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'solicita el aviso Android dos días antes y permite probar el canal',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      AndroidFlutterLocalNotificationsPlugin.registerWith();
      const channel = MethodChannel(
        'dexterous.com/flutter/local_notifications',
      );
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return call.method == 'initialize' ? true : null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final now = DateTime.now();
      final due = DateTime(now.year, now.month, now.day + 8);
      final expected = DateTime(now.year, now.month, now.day + 6, 9);
      final reminders = Reminders();
      await reminders.initialize();
      await reminders.sync([
        Pet(
          id: 'luna',
          name: 'Luna',
          species: 'Perro',
          entries: {'v1': HealthEntry('Vacuna', 'Rabia', '', now, due)},
        ),
      ]);
      final args =
          calls.singleWhere((c) => c.method == 'zonedSchedule').arguments
              as Map;
      expect(args['title'], 'Próximo cuidado de Luna');
      expect(args['body'], 'Rabia');
      expect(
        DateTime.parse(args['scheduledDateTimeISO8601'] as String).toUtc(),
        expected.toUtc(),
      );
      expect(args['id'], isNot(0));

      await reminders.showSample();
      final sample =
          calls.singleWhere((c) => c.method == 'show').arguments as Map;
      expect(sample['id'], 0);
      expect(sample['title'], 'Recordatorio de prueba');
      calls.clear();
      await reminders.sync([]);
      expect(calls.map((c) => c.method), ['cancelAll']);
    },
  );
}
