import 'package:flutter_test/flutter_test.dart';
import 'package:huellitas/main.dart';
import 'package:huellitas/models.dart';
import 'package:huellitas/reminders.dart';

void main() {
  testWidgets('ofrece una prueba local cuando Firebase falta', (tester) async {
    await tester.pumpWidget(
      Huellitas(
        reminders: Reminders(),
        cloudIssue: 'Esta compilación necesita la configuración de Firebase.',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Huellitas'), findsOneWidget);
    expect(find.text('Probar sin cuenta · modo local'), findsOneWidget);
  });

  test('conserva el carnet al convertir el perfil a JSON y recuperarlo', () {
    final pet = Pet(
      id: 'luna',
      name: 'Luna',
      species: 'Gato',
      weight: 3.8,
      entries: {
        'rabia': HealthEntry(
          'Vacuna',
          'Rabia',
          'Clínica',
          DateTime(2026, 12, 4),
          DateTime(2027, 12, 4),
        ),
      },
    );
    final restored = Pet.fromJson(pet.id, pet.toJson());
    expect(restored.weight, 3.8);
    expect(restored.entries['rabia']?.due, DateTime(2027, 12, 4));
  });
}
