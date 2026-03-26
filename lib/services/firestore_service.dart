// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/outlet.dart';
import '../models/daily_sale.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── OUTLETS ──────────────────────────────────────────────────────────────

  Future<List<Outlet>> getAllOutlets() async {
    try {
      final snapshot = await _db.collection('outlet').get();
      return snapshot.docs
          .map((doc) => Outlet.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('getAllOutlets error: $e');
      return [];
    }
  }

  Future<List<String>> getAreas() async {
    try {
      final outlets = await getAllOutlets();
      final areas = outlets.map((o) => o.area).toSet().toList();
      areas.sort();
      return areas;
    } catch (e) {
      print('getAreas error: $e');
      return [];
    }
  }

  Future<List<String>> getDistributorsByArea(String area) async {
    try {
      final snapshot = await _db
          .collection('outlet')
          .where('area', isEqualTo: area)  // ✅ fixed: lowercase
          .get();
      final distributors = snapshot.docs
          .map((d) => Outlet.fromMap(d.data(), d.id).distributor)
          .toSet()
          .toList();
      distributors.sort();
      return distributors;
    } catch (e) {
      print('getDistributorsByArea error: $e');
      return [];
    }
  }

  Future<List<Outlet>> getOutletsByDistributor(
      String area, String distributor) async {
    try {
      final snapshot = await _db
          .collection('outlet')
          .where('area', isEqualTo: area)              // ✅ fixed: lowercase
          .where('distributor', isEqualTo: distributor) // ✅ fixed: lowercase
          .get();
      return snapshot.docs
          .map((doc) => Outlet.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('getOutletsByDistributor error: $e');
      return [];
    }
  }

  // ✅ NEW: fetch distinct channel types from outlet collection
  Future<List<String>> getChannelTypes() async {
    try {
      final snapshot = await _db.collection('outlet').get();
      final channels = snapshot.docs
          .map((doc) => (doc.data()['channel'] as String? ?? '').trim())
          .where((c) => c.isNotEmpty)
          .toSet()
          .toList();
      channels.sort();
      return channels;
    } catch (e) {
      print('getChannelTypes error: $e');
      return [];
    }
  }

  // ─── DAILY SALES ──────────────────────────────────────────────────────────

  Future<void> registerSale(DailySale sale) async {
    await _db.collection('daily_sales').add(sale.toMap());
  }

  Future<List<DailySale>> getSalesBySalesman(int salesmanUserId) async {
    try {
      final snapshot = await _db
          .collection('daily_sales')
          .where('salesmanUserId', isEqualTo: salesmanUserId)
          .get();
      final list = snapshot.docs
          .map((doc) => DailySale.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => b.registeredAt.compareTo(a.registeredAt));
      return list;
    } catch (e) {
      print('getSalesBySalesman error: $e');
      return [];
    }
  }

  Future<List<DailySale>> getAllSales() async {
    try {
      final snapshot = await _db.collection('daily_sales').get();
      final list = snapshot.docs
          .map((doc) => DailySale.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => b.registeredAt.compareTo(a.registeredAt));
      return list;
    } catch (e) {
      print('getAllSales error: $e');
      return [];
    }
  }

  Future<Map<String, double>> getSalesmanSummary(int salesmanUserId) async {
    try {
      final sales = await getSalesBySalesman(salesmanUserId);
      double totalDrop = 0;
      double totalIncentive = 0;
      for (final s in sales) {
        totalDrop += s.dropSize;
        totalIncentive += s.incentive;
      }
      return {
        'totalDrop': totalDrop,
        'totalIncentive': totalIncentive,
        'count': sales.length.toDouble(),
      };
    } catch (e) {
      print('getSalesmanSummary error: $e');
      return {'totalDrop': 0, 'totalIncentive': 0, 'count': 0};
    }
  }
}