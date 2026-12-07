import 'package:flutter_test/flutter_test.dart';
import 'package:huellitas/main.dart';
import 'package:huellitas/models.dart';
import 'package:huellitas/reminders.dart';
import 'package:huellitas/store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _PhoneReminders extends Reminders {
  @override
  bool get supported => false;
}

void main() {
  testWidgets('filtra por semana, busca mascotas y registra desde Inicio', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateUtils.dateOnly(DateTime.now());
    DateTime after(int days) =>
        DateTime(today.year, today.month, today.day + days);
    final data = Agenda(null);
    await data.savePet(
      Pet(id: 'luna', name: 'Luna', species: 'Perro', breed: 'Mestiza'),
    );
    await data.savePet(Pet(id: 'milo', name: 'Milo', species: 'Gato'));
    await data.saveEntry(
      'luna',
      'v1',
      HealthEntry('Vacuna', 'Rabia', '', today, after(6)),
    );
    await data.saveEntry(
      'milo',
      'd1',
      HealthEntry('Desparasitación', 'Control de Milo', '', today, after(7)),
    );
    data.dispose();

    await tester.pumpWidget(
      Huellitas(reminders: _PhoneReminders(), cloudIssue: 'Prueba local'),
    );
    Future<void> tap(Finder node) async {
      await tester.ensureVisible(node.last);
      await tester.tap(node.last);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Probar sin cuenta · modo local'));
    expect(find.text('Control de Milo'), findsOneWidget);
    await tap(find.text('Próximos 7 días'));
    expect(find.text('Rabia'), findsOneWidget);
    expect(find.text('Control de Milo'), findsNothing);
    await tap(find.text('Todos'));
    await tap(find.text('Registrar cuidado'));
    expect(find.text('¿Para qué mascota?'), findsOneWidget);
    await tap(find.text('Milo'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Vacuna o producto'),
      'Nueva dosis',
    );
    await tap(find.text('Elegir próxima dosis'));
    final picker = tester.element(find.byType(DatePickerDialog));
    await tap(find.text(MaterialLocalizations.of(picker).okButtonLabel));
    await tap(find.text('Guardar'));
    expect(find.text('Nueva dosis'), findsOneWidget);
    expect(find.textContaining('Milo · Vacuna'), findsOneWidget);
    await tap(find.text('Mascotas'));
    await tester.enterText(find.byType(TextField), ' LUn ');
    await tester.pumpAndSettle();
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Milo'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Sin coincidencias'), findsOneWidget);
    await tap(find.byTooltip('Limpiar búsqueda'));
    expect(find.text('Milo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
