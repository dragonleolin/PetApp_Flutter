class NewPet {
  final String name;
  final String species;
  final String breed;
  final String birthDate;
  final String gender;
  final String avatarUrl;

  NewPet({
    required this.name,
    required this.species,
    required this.breed,
    required this.birthDate,
    required this.gender,
    required this.avatarUrl,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'species': species,
    'breed': breed,
    'birthDate': birthDate,
    'gender': gender,
    'avatarUrl': avatarUrl,
  };
}
