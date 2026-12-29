import 'package:cloud_firestore/cloud_firestore.dart';

/// Salon package or membership definition (`packages` collection).
class PackageModel {
  final String id;
  final String name;
  final String description;
  final int price;
  final int validityDays;
  final String imageUrl;
  final List<String> services; // service names
  final List<String> serviceIds;
  final bool active;
  final bool isMembership;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PackageModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.price,
    this.validityDays = 30,
    this.imageUrl = 'assets/images/salon_lounge.jpg',
    this.services = const [],
    this.serviceIds = const [],
    this.active = true,
    this.isMembership = false,
    this.createdAt,
    this.updatedAt,
  });

  PackageModel copyWith({
    String? id,
    String? name,
    String? description,
    int? price,
    int? validityDays,
    String? imageUrl,
    List<String>? services,
    List<String>? serviceIds,
    bool? active,
    bool? isMembership,
  }) {
    return PackageModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      validityDays: validityDays ?? this.validityDays,
      imageUrl: imageUrl ?? this.imageUrl,
      services: services ?? this.services,
      serviceIds: serviceIds ?? this.serviceIds,
      active: active ?? this.active,
      isMembership: isMembership ?? this.isMembership,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'name': name.trim(),
      'description': description.trim(),
      'price': price,
      'validityDays': validityDays,
      'imageUrl': imageUrl.trim(),
      'services': services,
      'serviceIds': serviceIds,
      'active': active,
      'isMembership': isMembership,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory PackageModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return PackageModel(
      id: doc.id,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      validityDays: (map['validityDays'] as num?)?.toInt() ?? 30,
      imageUrl: map['imageUrl'] as String? ?? 'assets/images/salon_lounge.jpg',
      services: List<String>.from(map['services'] ?? const []),
      serviceIds: List<String>.from(map['serviceIds'] ?? const []),
      active: map['active'] as bool? ?? true,
      isMembership: map['isMembership'] as bool? ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Single redeemed service entry on a purchased package.
class PackageUsageEntry {
  final String service;
  final DateTime date;
  final String staffId;
  final String staffName;

  const PackageUsageEntry({
    required this.service,
    required this.date,
    this.staffId = '',
    this.staffName = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'service': service,
      'date': Timestamp.fromDate(date),
      'staffId': staffId,
      'staffName': staffName,
    };
  }

  factory PackageUsageEntry.fromMap(Map<String, dynamic> map) {
    final rawDate = map['date'];
    DateTime parsed = DateTime.now();
    if (rawDate is Timestamp) parsed = rawDate.toDate();
    if (rawDate is DateTime) parsed = rawDate;
    return PackageUsageEntry(
      service: map['service'] as String? ?? '',
      date: parsed,
      staffId: map['staffId'] as String? ?? '',
      staffName: map['staffName'] as String? ?? '',
    );
  }
}

/// Customer-purchased package/membership (`purchasedPackages` collection).
class PurchasedPackageModel {
  final String id;
  final String userId;
  final String customerName;
  final String customerEmail;
  final String packageId;
  final String packageName;
  final int price;
  final DateTime purchaseDate;
  final DateTime expiryDate;
  final int totalServices;
  final int remainingServices;
  final String status; // Active, Completed, Cancelled
  final String paymentStatus;
  final String paymentMethod;
  final String imageUrl;
  final List<PackageUsageEntry> usage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PurchasedPackageModel({
    required this.id,
    required this.userId,
    required this.customerName,
    this.customerEmail = '',
    required this.packageId,
    required this.packageName,
    required this.price,
    required this.purchaseDate,
    required this.expiryDate,
    required this.totalServices,
    required this.remainingServices,
    this.status = 'Active',
    this.paymentStatus = 'Pending',
    this.paymentMethod = 'Cash at Salon',
    this.imageUrl = 'assets/images/salon_lounge.jpg',
    this.usage = const [],
    this.createdAt,
    this.updatedAt,
  });

  String get currentStatus {
    if (status != 'Active') return status;
    final today = DateTime.now();
    final end = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    final now = DateTime(today.year, today.month, today.day);
    return end.isBefore(now) ? 'Expired' : 'Active';
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'userId': userId,
      'customerName': customerName.trim(),
      'customerEmail': customerEmail.trim().toLowerCase(),
      'packageId': packageId,
      'packageName': packageName.trim(),
      'price': price,
      'purchaseDate': Timestamp.fromDate(purchaseDate),
      'expiryDate': Timestamp.fromDate(expiryDate),
      'totalServices': totalServices,
      'remainingServices': remainingServices,
      'status': status,
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
      'imageUrl': imageUrl.trim(),
      'usage': usage.map((e) => e.toMap()).toList(),
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory PurchasedPackageModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    DateTime parseDt(dynamic v) =>
        v is Timestamp ? v.toDate() : DateTime.now();
    final rawUsage = (map['usage'] as List<dynamic>?) ?? const [];
    return PurchasedPackageModel(
      id: doc.id,
      userId: map['userId'] as String? ?? '',
      customerName: map['customerName'] as String? ?? '',
      customerEmail: map['customerEmail'] as String? ?? '',
      packageId: map['packageId'] as String? ?? '',
      packageName: map['packageName'] as String? ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      purchaseDate: parseDt(map['purchaseDate']),
      expiryDate: parseDt(map['expiryDate']),
      totalServices: (map['totalServices'] as num?)?.toInt() ?? 0,
      remainingServices: (map['remainingServices'] as num?)?.toInt() ?? 0,
      status: map['status'] as String? ?? 'Active',
      paymentStatus: map['paymentStatus'] as String? ?? 'Pending',
      paymentMethod: map['paymentMethod'] as String? ?? 'Cash at Salon',
      imageUrl: map['imageUrl'] as String? ?? 'assets/images/salon_lounge.jpg',
      usage: rawUsage
          .whereType<Map<String, dynamic>>()
          .map(PackageUsageEntry.fromMap)
          .toList(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
