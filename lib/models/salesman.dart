// lib/models/salesman.dart
class Salesman {
  final String id;
  final String name;
  final int userId;
  final String password;

  Salesman({
    required this.id,
    required this.name,
    required this.userId,
    required this.password,
  });

  factory Salesman.fromMap(Map<String, dynamic> map, String docId) {
    return Salesman(
      id: docId,
      name: map['name'] ?? '',
      userId: map['userId'] ?? 101000,
      password: map['password'] ?? '12345',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'userId': userId,
      'password': password,
    };
  }
}
