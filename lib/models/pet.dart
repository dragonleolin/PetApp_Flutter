class Pet {
  final int id;
  final String name;
  final String species;
  final String breed;
  final String birthDate; // 加上這行
  final String gender;
  final String avatarUrl;

  Pet({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.birthDate, // 加上這行
    required this.gender,
    required this.avatarUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'species': species,
    'breed': breed,
    'birthDate': birthDate, // 加上
    'gender': gender,
    'avatarUrl': avatarUrl,
  };

  factory Pet.fromJson(Map<String, dynamic> json) => Pet(
    id: json['id'] ?? 0, // 預設 0，避免 null
    name: json['name'] ?? "",
    species: json['species'] ?? "",
    breed: json['breed'] ?? "",
    birthDate: json['birthDate'] ?? "",
    gender: json['gender'] ?? "Unknown",
    avatarUrl: json['avatarUrl'] ?? "", // 預防 null
  );
}
