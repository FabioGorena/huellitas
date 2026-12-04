import 'package:flutter_test/flutter_test.dart';
import 'package:huellitas/models.dart';
import 'package:huellitas/store.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  test('guarda, recupera y elimina un carnet en modo local', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final first = Agenda(null);
    final petId = first.newId();
    final entryId = first.newId();
    await first.savePet(Pet(id: petId, name: 'Luna', species: 'Gato'));
    await first.saveEntry(
      petId,
      entryId,
      HealthEntry(
        'Vacuna',
        'Rabia',
        'Clínica',
        DateTime(2026, 12, 4),
        DateTime(2027, 12, 4),
      ),
    );
    await first.savePet(
      Pet(id: petId, name: 'Luna P.', species: 'Gato', weight: 3.8),
    );
    first.dispose();

    final reopened = Agenda(null);
    final pets = await reopened.watch().first;
    expect(pets.single.name, 'Luna P.');
    expect(pets.single.entries[entryId]?.name, 'Rabia');
    await reopened.deletePet(petId);
    expect(await reopened.watch().first, isEmpty);
    reopened.dispose();
  });
}
