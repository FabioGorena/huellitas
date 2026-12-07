import 'package:flutter_test/flutter_test.dart';
import 'package:huellitas/design.dart';
import 'package:huellitas/main.dart';
import 'package:huellitas/mascot.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('el acceso conserva los controles en escritorio y teléfono', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final width in [1024.0, 320.0]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpWidget(
        MaterialApp(
          theme: agendaTheme(),
          home: SignInPage(cloudIssue: null, openDemo: () {}),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(Hound), findsOneWidget);
      final eye = find.byTooltip('Mostrar contraseña');
      await tester.ensureVisible(eye);
      await tester.tap(eye);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Ocultar contraseña'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'el selector cambia de especie y conserva la opción al cancelar',
    (tester) async {
      var species = 'Perro';
      await tester.pumpWidget(
        MaterialApp(
          theme: agendaTheme(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => SelectField(
                label: 'Especie',
                icon: Icons.pets,
                value: species,
                options: const ['Perro', 'Gato'],
                onChanged: (v) => setState(() => species = v),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Especie'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gato'));
      await tester.pumpAndSettle();
      expect(species, 'Gato');
      await tester.tap(find.text('Especie'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(species, 'Gato');
    },
  );
}
