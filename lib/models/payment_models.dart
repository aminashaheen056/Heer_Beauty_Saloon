import 'package:cloud_firestore/cloud_firestore.dart';

/// Payment and transaction record (`transactions` collection).
class PaymentTransactionModel {
  final String id;
  final String receiptNumber;
  final String userId;
  final String customerName;
  final String appointmentId;
  final String purchasedPackageId;
  final String itemType; // 'appointment' | 'package' | 'manual'
  final String serviceName;
  final String categoryName;
  final String method;
  final int amount; // Total billed amount
  final int paidAmount; // Collected amount (supports Partially Paid)
  final String status; // Paid, Pending, Partially Paid, Refunded, Failed
  final DateTime date;
  final String notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PaymentTransactionModel({
    required this.id,
    required this.receiptNumber,
    required this.userId,
    required this.customerName,
    this.appointmentId = '',
    this.purchasedPackageId = '',
    this.itemType = 'appointment',
    required this.serviceName,
    this.categoryName = 'General',
    required this.method,
    required this.amount,
    int? paidAmount,
    required this.status,
    required this.date,
    this.notes = '',
    this.createdAt,
    this.updatedAt,
  }) : paidAmount = paidAmount ?? (status == 'Paid' ? amount : 0);

  /// Only actually collected money counts toward collected revenue.
  int get collectedAmount {
    if (status == 'Paid') return paidAmount > 0 ? paidAmount : amount;
    if (status == 'Partially Paid') return paidAmount.clamp(0, amount);
    return 0;
  }

  /// Remaining unpaid balance.
  int get outstandingAmount {
    if (status == 'Paid' || status == 'Refunded' || status == 'Failed') {
      return 0;
    }
    return (amount - collectedAmount).clamp(0, amount);
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'receiptNumber': receiptNumber,
      'userId': userId,
      'customerName': customerName.trim(),
      'appointmentId': appointmentId,
      'purchasedPackageId': purchasedPackageId,
      'itemType': itemType,
      'serviceName': serviceName.trim(),
      'categoryName': categoryName.trim(),
      'method': method,
      'amount': amount,
      'paidAmount': paidAmount,
      'status': status,
      'date': Timestamp.fromDate(date),
      'notes': notes.trim(),
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory PaymentTransactionModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    final status = map['status'] as String? ?? 'Pending';
    final amt = (map['amount'] as num?)?.toInt() ?? 0;
    final paid = (map['paidAmount'] as num?)?.toInt() ??
        (status == 'Paid' ? amt : 0);
    return PaymentTransactionModel(
      id: doc.id,
      receiptNumber: map['receiptNumber'] as String? ?? doc.id,
      userId: map['userId'] as String? ?? '',
      customerName: map['customerName'] as String? ?? '',
      appointmentId: map['appointmentId'] as String? ?? '',
      purchasedPackageId: map['purchasedPackageId'] as String? ?? '',
      itemType: map['itemType'] as String? ?? 'appointment',
      serviceName: map['serviceName'] as String? ?? '',
      categoryName: map['categoryName'] as String? ?? 'General',
      method: map['method'] as String? ?? 'Cash at Salon',
      amount: amt,
      paidAmount: paid,
      status: status,
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: map['notes'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Refund request record (`refunds` collection).
class RefundRequestModel {
  final String id;
  final String transactionId;
  final String receiptNumber;
  final String userId;
  final String customerName;
  final String serviceName;
  final String paymentMethod;
  final int transactionAmount;
  final int amount;
  final String reason;
  final String status; // Pending, Approved, Rejected
  final DateTime date;
  final String processedBy;
  final DateTime? processedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RefundRequestModel({
    required this.id,
    required this.transactionId,
    required this.receiptNumber,
    required this.userId,
    required this.customerName,
    required this.serviceName,
    required this.paymentMethod,
    required this.transactionAmount,
    required this.amount,
    required this.reason,
    this.status = 'Pending',
    required this.date,
    this.processedBy = '',
    this.processedAt,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'transactionId': transactionId,
      'receiptNumber': receiptNumber,
      'userId': userId,
      'customerName': customerName.trim(),
      'serviceName': serviceName.trim(),
      'paymentMethod': paymentMethod,
      'transactionAmount': transactionAmount,
      'amount': amount,
      'reason': reason.trim(),
      'status': status,
      'date': Timestamp.fromDate(date),
      'processedBy': processedBy,
      if (processedAt != null) 'processedAt': Timestamp.fromDate(processedAt!),
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory RefundRequestModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return RefundRequestModel(
      id: doc.id,
      transactionId: map['transactionId'] as String? ?? '',
      receiptNumber: map['receiptNumber'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      customerName: map['customerName'] as String? ?? '',
      serviceName: map['serviceName'] as String? ?? '',
      paymentMethod: map['paymentMethod'] as String? ?? 'Cash at Salon',
      transactionAmount: (map['transactionAmount'] as num?)?.toInt() ?? 0,
      amount: (map['amount'] as num?)?.toInt() ?? 0,
      reason: map['reason'] as String? ?? '',
      status: map['status'] as String? ?? 'Pending',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      processedBy: map['processedBy'] as String? ?? '',
      processedAt: (map['processedAt'] as Timestamp?)?.toDate(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
