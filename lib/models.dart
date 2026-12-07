typedef Json = Map<String, dynamic>;

class HealthEntry {
  const HealthEntry(
    this.kind,
    this.name,
    this.professional,
    this.date,
    this.due,
  );
  final String kind, name, professional;
  final DateTime date, due;

  factory HealthEntry.fromJson(Json data) => HealthEntry(
    data['kind'] as String,
    data['name'] as String,
    data['professional'] as String,
    DateTime.parse(data['date'] as String),
    DateTime.parse(data['due'] as String),
  );

  Json toJson() => {
    'kind': kind,
    'name': name,
    'professional': professional,
    'date': date.toIso8601String(),
    'due': due.toIso8601String(),
  };
}

class Pet {
  Pet({
    required this.id,
    required this.name,
    required this.species,
    this.breed = '',
    this.sex = 'Sin especificar',
    this.born,
    this.weight,
    this.photo,
    this.entries = const {},
  });

  final String id, name, species, breed, sex;
  final DateTime? born;
  final double? weight;
  final String? photo;
  final Map<String, HealthEntry> entries;

  factory Pet.fromJson(String id, Json data) => Pet(
    id: id,
    name: data['name'] as String,
    species: data['species'] as String,
    breed: data['breed'] as String? ?? '',
    sex: data['sex'] as String? ?? 'Sin especificar',
    born: DateTime.tryParse(data['born'] as String? ?? ''),
    weight: (data['weight'] as num?)?.toDouble(),
    photo: data['photo'] as String?,
    entries: (data['entries'] as Map<String, dynamic>? ?? {}).map(
      (key, value) => MapEntry(key, HealthEntry.fromJson(value as Json)),
    ),
  );

  Json profile() => {
    'name': name,
    'species': species,
    'breed': breed,
    'sex': sex,
    'born': born?.toIso8601String(),
    'weight': weight,
    'photo': photo,
  };

  Json toJson() => {
    ...profile(),
    'entries': entries.map((key, value) => MapEntry(key, value.toJson())),
  };
}
