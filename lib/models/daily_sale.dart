// lib/models/daily_sale.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class DailySale {
  final String? id;
  final int salesmanUserId;
  final String salesmanName;
  final String area;
  final String distributor;
  final String outletNameEn;
  final String outletNameAm;
  final String ownerName;
  final String ownerNumber;
  final double latitude;
  final double longitude;
  final int dropSize;
  final String channelType; // 'Kebele' or 'Stockist'
  final double incentive;
  final DateTime registeredAt;

  DailySale({
    this.id,
    required this.salesmanUserId,
    required this.salesmanName,
    required this.area,
    required this.distributor,
    required this.outletNameEn,
    required this.outletNameAm,
    required this.ownerName,
    required this.ownerNumber,
    required this.latitude,
    required this.longitude,
    required this.dropSize,
    required this.channelType,
    required this.incentive,
    required this.registeredAt,
  });

  factory DailySale.fromMap(Map<String, dynamic> map, String docId) {
    return DailySale(
      id: docId,
      salesmanUserId: map['salesmanUserId'] ?? 0,
      salesmanName: map['salesmanName'] ?? '',
      area: map['area'] ?? '',
      distributor: map['distributor'] ?? '',
      outletNameEn: map['outletNameEn'] ?? '',
      outletNameAm: map['outletNameAm'] ?? '',
      ownerName: map['ownerName'] ?? '',
      ownerNumber: map['ownerNumber'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      dropSize: map['dropSize'] ?? 0,
      channelType: map['channelType'] ?? '',
      incentive: (map['incentive'] ?? 0.0).toDouble(),
      registeredAt: (map['registeredAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'salesmanUserId': salesmanUserId,
      'salesmanName': salesmanName,
      'area': area,
      'distributor': distributor,
      'outletNameEn': outletNameEn,
      'outletNameAm': outletNameAm,
      'ownerName': ownerName,
      'ownerNumber': ownerNumber,
      'latitude': latitude,
      'longitude': longitude,
      'dropSize': dropSize,
      'channelType': channelType,
      'incentive': incentive,
      'registeredAt': Timestamp.fromDate(registeredAt),
    };
  }
}
