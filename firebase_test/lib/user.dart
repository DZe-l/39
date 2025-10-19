class User {
  final String uid;
  final String name;
  final String email;

  User({required this.uid, required this.name, required this.email});

  // Конвертация в Map для Firebase
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
    };
  }

  // Конструктор из Snapshot
  factory User.fromMap(String uid, Map<String, dynamic> map) {
    return User(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
    );
  }
}