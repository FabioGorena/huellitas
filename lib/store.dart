import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class Agenda {
  Agenda(this.uid);
  final String? uid;
  final _changes = StreamController<List<Pet>>.broadcast();
  final _prefs = SharedPreferencesAsync();
  Future<void> _pending = Future.value();

  static const _demoKey = 'huellitas.demo.pets.v1';
  CollectionReference<Json> get _cloud => FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('pets');

  String newId() {
    final random = Random.secure();
    return List.generate(
      20,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
  }

  Stream<List<Pet>> watch() {
    if (uid != null) {
      return _cloud
          .snapshots(includeMetadataChanges: true)
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => Pet.fromJson(doc.id, doc.data()))
                .toList(),
          );
    }
    final stream = StreamController<List<Pet>>();
    final subscription = _changes.stream.listen(stream.add);
    stream.onCancel = subscription.cancel;
    unawaited(
      _read()
          .then((data) {
            if (!stream.isClosed) stream.add(_decode(data));
          })
          .catchError((Object error, StackTrace stack) {
            if (!stream.isClosed) stream.addError(error, stack);
          }),
    );
    return stream.stream;
  }

  Future<Json> _read() async =>
      jsonDecode(await _prefs.getString(_demoKey) ?? '{}') as Json;

  List<Pet> _decode(Json data) => data.entries
      .map((item) => Pet.fromJson(item.key, item.value as Json))
      .toList();

  Future<void> _change(void Function(Json) apply) {
    final operation = _pending.then((_) async {
      final data = await _read();
      apply(data);
      await _prefs.setString(_demoKey, jsonEncode(data));
      if (!_changes.isClosed) _changes.add(_decode(data));
    });
    _pending = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  Future<void> savePet(Pet pet) {
    if (uid != null) {
      return _cloud.doc(pet.id).set(pet.profile(), SetOptions(merge: true));
    }
    return _change((data) {
      data[pet.id] = {...?data[pet.id] as Json?, ...pet.profile()};
    });
  }

  Future<void> deletePet(String id) {
    if (uid != null) return _cloud.doc(id).delete();
    return _change((data) => data.remove(id));
  }

  Future<void> saveEntry(String petId, String id, HealthEntry? entry) {
    if (uid != null) {
      return _cloud.doc(petId).update({
        'entries.$id': entry == null ? FieldValue.delete() : entry.toJson(),
      });
    }
    return _change((data) {
      final pet = data[petId] as Json;
      final entries =
          pet.putIfAbsent('entries', () => <String, dynamic>{}) as Json;
      if (entry == null) {
        entries.remove(id);
      } else {
        entries[id] = entry.toJson();
      }
    });
  }

  void dispose() => unawaited(_changes.close());
}
