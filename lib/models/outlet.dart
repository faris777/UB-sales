class Outlet {
  final String id;
  final String area;
  final String distributor;
  final String landmark;
  final String outletNameEn;
  final String outletNameAm;
  final String ownerName;
  final String ownerNumber;
  final String channel; // ✅ from Firestore 'channel' field

  Outlet({
    required this.id,
    required this.area,
    required this.distributor,
    required this.landmark,
    required this.outletNameEn,
    required this.outletNameAm,
    required this.ownerName,
    required this.ownerNumber,
    required this.channel,
  });

  factory Outlet.fromMap(Map<String, dynamic> map, String id) {
    return Outlet(
      id:           id,
      area:         map['area']         as String? ?? '',
      distributor:  map['distributor']  as String? ?? '',
      landmark:     map['landmark']     as String? ?? '',
      outletNameEn: map['nameEn']       as String? ?? '',
      outletNameAm: map['nameAm']       as String? ?? '',
      ownerName:    map['ownerName']    as String? ?? '',
      ownerNumber:  map['ownerPhone']   as String? ?? '', // ✅ Firestore field is ownerPhone
      channel:      map['channel']      as String? ?? '',
    );
  }
}