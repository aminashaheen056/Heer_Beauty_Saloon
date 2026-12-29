import 'package:cloud_firestore/cloud_firestore.dart';

/// Appointment status constants.
class AppointmentStatus {
  AppointmentStatus._();

  static const String pending = 'Pending';
  static const String upcoming = 'Upcoming';
  static const String completed = 'Completed';
  static const String cancelled = 'Cancelled';

  static const List<String> all = [
    pending,
    upcoming,
    completed,
    cancelled,
  ];
}

/// Payment status constants.
class PaymentStatus {
  PaymentStatus._();

  static const String pending = 'Pending';
  static const String partiallyPaid = 'Partially Paid';
  static const String paid = 'Paid';
  static const String refunded = 'Refunded';
  static const String failed = 'Failed';

  static const List<String> all = [
    pending,
    partiallyPaid,
    paid,
    refunded,
    failed,
  ];
}

/// Firestore-backed appointment model used across customer, staff, and admin modules.
class AppointmentModel {
  final String id;
  final String userId;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String serviceId;
  final String serviceName;
  final String serviceCategory;
  final String serviceSubcategory;
  final int durationMinutes;
  final double price;
  final double paidAmount;
  final DateTime appointmentDate;
  final String appointmentTime;
  final String appointmentStatus;
  final String paymentStatus;
  final String paymentMethod;
  final bool isConfirmed;
  final String staffId; // Document ID in `staff`
  final String staffUid; // Firebase Auth UID of assigned staff
  final String staffName;
  final String description;
  final String image;
  final String receiptNumber;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AppointmentModel({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.customerEmail,
    this.customerPhone = '',
    this.serviceId = '',
    required this.serviceName,
    required this.serviceCategory,
    this.serviceSubcategory = '',
    this.durationMinutes = 45,
    required this.price,
    double? paidAmount,
    required this.appointmentDate,
    required this.appointmentTime,
    this.appointmentStatus = AppointmentStatus.pending,
    this.paymentStatus = PaymentStatus.pending,
    this.paymentMethod = 'Cash at Salon',
    this.isConfirmed = false,
    this.staffId = '',
    this.staffUid = '',
    this.staffName = '',
    this.description = '',
    this.image = 'assets/images/salon_lounge.jpg',
    this.receiptNumber = '',
    this.createdAt,
    this.updatedAt,
  }) : paidAmount = paidAmount ?? (paymentStatus == PaymentStatus.paid ? price : 0);

  AppointmentModel copyWith({
    String? id,
    String? userId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? serviceId,
    String? serviceName,
    String? serviceCategory,
    String? serviceSubcategory,
    int? durationMinutes,
    double? price,
    double? paidAmount,
    DateTime? appointmentDate,
    String? appointmentTime,
    String? appointmentStatus,
    String? paymentStatus,
    String? paymentMethod,
    bool? isConfirmed,
    String? staffId,
    String? staffUid,
    String? staffName,
    String? description,
    String? image,
    String? receiptNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      serviceCategory: serviceCategory ?? this.serviceCategory,
      serviceSubcategory: serviceSubcategory ?? this.serviceSubcategory,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      price: price ?? this.price,
      paidAmount: paidAmount ?? this.paidAmount,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      appointmentStatus: appointmentStatus ?? this.appointmentStatus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isConfirmed: isConfirmed ?? this.isConfirmed,
      staffId: staffId ?? this.staffId,
      staffUid: staffUid ?? this.staffUid,
      staffName: staffName ?? this.staffName,
      description: description ?? this.description,
      image: image ?? this.image,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Normalized date key (YYYY-MM-DD) for conflict and day checks.
  String get dateKey {
    final y = appointmentDate.year.toString().padLeft(4, '0');
    final m = appointmentDate.month.toString().padLeft(2, '0');
    final d = appointmentDate.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'userId': userId,
      'customerName': customerName.trim(),
      'customerEmail': customerEmail.trim().toLowerCase(),
      'customerPhone': customerPhone.trim(),
      'serviceId': serviceId,
      'serviceName': serviceName.trim(),
      'serviceCategory': serviceCategory.trim(),
      'serviceSubcategory': serviceSubcategory.trim(),
      'durationMinutes': durationMinutes,
      'price': price,
      'paidAmount': paidAmount,
      'appointmentDate': Timestamp.fromDate(
        DateTime(
          appointmentDate.year,
          appointmentDate.month,
          appointmentDate.day,
        ),
      ),
      'dateKey': dateKey,
      'appointmentTime': appointmentTime.trim(),
      'appointmentStatus': appointmentStatus,
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
      'isConfirmed': isConfirmed,
      'staffId': staffId,
      'staffUid': staffUid,
      'staffName': staffName,
      'description': description.trim(),
      'image': image,
      'receiptNumber': receiptNumber,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory AppointmentModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
      return DateTime.now();
    }

    DateTime? parseNullableDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    final rawPrice = map['price'];
    final parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '') ?? 0.0;
    final payStatus = map['paymentStatus'] as String? ?? PaymentStatus.pending;
    final rawPaid = map['paidAmount'];
    final parsedPaid = rawPaid is num
        ? rawPaid.toDouble()
        : (payStatus == PaymentStatus.paid ? parsedPrice : 0.0);

    return AppointmentModel(
      id: id.isNotEmpty ? id : (map['id'] as String? ?? ''),
      userId: map['userId'] as String? ?? '',
      customerName: map['customerName'] as String? ?? '',
      customerEmail: map['customerEmail'] as String? ?? '',
      customerPhone: map['customerPhone'] as String? ?? '',
      serviceId: map['serviceId'] as String? ?? '',
      serviceName: map['serviceName'] as String? ?? '',
      serviceCategory: map['serviceCategory'] as String? ?? 'General',
      serviceSubcategory: map['serviceSubcategory'] as String? ?? '',
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 45,
      price: parsedPrice,
      paidAmount: parsedPaid,
      appointmentDate: parseDate(map['appointmentDate']),
      appointmentTime: map['appointmentTime'] as String? ?? '',
      appointmentStatus:
          map['appointmentStatus'] as String? ?? AppointmentStatus.pending,
      paymentStatus: payStatus,
      paymentMethod: map['paymentMethod'] as String? ?? 'Cash at Salon',
      isConfirmed: map['isConfirmed'] as bool? ?? false,
      staffId: map['staffId'] as String? ?? '',
      staffUid: map['staffUid'] as String? ?? '',
      staffName: map['staffName'] as String? ?? '',
      description: map['description'] as String? ?? '',
      image: map['image'] as String? ?? 'assets/images/salon_lounge.jpg',
      receiptNumber: map['receiptNumber'] as String? ?? '',
      createdAt: parseNullableDate(map['createdAt']),
      updatedAt: parseNullableDate(map['updatedAt']),
    );
  }

  factory AppointmentModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return AppointmentModel.fromMap(doc.data() ?? {}, id: doc.id);
  }
}
