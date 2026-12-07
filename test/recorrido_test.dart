import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:huellitas/main.dart';
import 'package:huellitas/reminders.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class LocalReminders extends Reminders {
  @override
  bool get supported => false;
}

void main() {
  testWidgets('registra una mascota y una vacuna desde la interfaz', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = const Size(410, 890);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Future<void> tapText(String text) async {
      final target = find.text(text).last;
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(
      Huellitas(reminders: LocalReminders(), cloudIssue: 'Demostración local'),
    );
    await tester.pumpAndSettle();
    await tapText('Probar sin cuenta · modo local');
    await tapText('Agregar mascota');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre'),
      'Luna',
    );
    await tapText('Guardar');
    await tapText('Mascotas');
    await tapText('Luna');
    await tapText('Agregar cuidado');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Vacuna o producto'),
      'Vacuna de prueba',
    );
    await tapText('Elegir próxima dosis');
    final picker = tester.element(find.byType(DatePickerDialog));
    await tapText(MaterialLocalizations.of(picker).okButtonLabel);
    await tapText('Guardar');
    expect(find.text('Vacuna de prueba'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tapText('Inicio');
    expect(find.text('Vacuna de prueba'), findsOneWidget);
    expect(find.textContaining('Luna · Vacuna'), findsOneWidget);
  });
}
