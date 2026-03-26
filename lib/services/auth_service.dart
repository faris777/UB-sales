// lib/services/auth_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/salesman.dart';

class AuthService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Salesman? currentSalesman;

  Future<Salesman?> login(int userId, String password) async {
    try {
      // Try int match first
      final query = await _db
          .collection('salesman')
          .where('userId', isEqualTo: userId)
          .get();

      if (query.docs.isNotEmpty) {
        for (final doc in query.docs) {
          final data = doc.data();
          if (data['password']?.toString() == password) {
            currentSalesman = Salesman.fromMap(data, doc.id);
            return currentSalesman;
          }
        }
      }

      // Fallback: scan all and compare as strings
      final all = await _db.collection('salesman').get();
      for (final doc in all.docs) {
        final data = doc.data();
        final idMatch = data['userId'].toString() == userId.toString();
        final passMatch = data['password']?.toString() == password;
        if (idMatch && passMatch) {
          currentSalesman = Salesman.fromMap(data, doc.id);
          return currentSalesman;
        }
      }
      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  void logout() {
    currentSalesman = null;
  }

  Future<int> getNextUserId() async {
    final query = await _db
        .collection('salesman')
        .orderBy('userId', descending: true)
        .limit(1)
        .get();
    if (query.docs.isEmpty) return 101000;
    final lastId = int.tryParse(
        query.docs.first.data()['userId'].toString()) ?? 101000;
    return lastId + 1;
  }
}