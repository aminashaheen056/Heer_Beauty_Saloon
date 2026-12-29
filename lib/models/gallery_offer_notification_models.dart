import 'package:cloud_firestore/cloud_firestore.dart';

/// Gallery photograph metadata (`gallery` collection). Image file is in Firebase Storage.
class GalleryItemModel {
  final String id;
  final String title;
  final String category;
  final String imageUrl;
  final bool visible;
  final int sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const GalleryItemModel({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    this.visible = true,
    this.sortOrder = 0,
    this.createdAt,
    this.updatedAt,
  });

  static const List<String> defaultCategories = [
    'Haircuts & Hairstyles',
    'Hair Coloring & Care',
    'Bridal & Party Makeup',
    'Skincare Results',
    'Manicure & Pedicure',
    'Mehndi Designs',
  ];

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'title': title.trim(),
      'category': category.trim(),
      'imageUrl': imageUrl.trim(),
      'visible': visible,
      'sortOrder': sortOrder,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory GalleryItemModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return GalleryItemModel(
      id: doc.id,
      title: map['title'] as String? ?? '',
      category: map['category'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      visible: map['visible'] as bool? ?? true,
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Promotional offer (`offers` collection).
class OfferItemModel {
  final String id;
  final String title;
  final int discountPercent;
  final String description;
  final DateTime validUntil;
  final String imageUrl;
  final bool active;
  final String applicableCategory;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const OfferItemModel({
    required this.id,
    required this.title,
    required this.discountPercent,
    required this.description,
    required this.validUntil,
    this.imageUrl = 'assets/images/salon_lounge.jpg',
    this.active = true,
    this.applicableCategory = 'All Services',
    this.createdAt,
    this.updatedAt,
  });

  bool get expired {
    final t = DateTime.now();
    return DateTime(validUntil.year, validUntil.month, validUntil.day)
        .isBefore(DateTime(t.year, t.month, t.day));
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'title': title.trim(),
      'discountPercent': discountPercent,
      'description': description.trim(),
      'validUntil': Timestamp.fromDate(validUntil),
      'imageUrl': imageUrl.trim(),
      'active': active,
      'applicableCategory': applicableCategory.trim(),
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory OfferItemModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return OfferItemModel(
      id: doc.id,
      title: map['title'] as String? ?? '',
      discountPercent: (map['discountPercent'] as num?)?.toInt() ?? 0,
      description: map['description'] as String? ?? '',
      validUntil: (map['validUntil'] as Timestamp?)?.toDate() ?? DateTime.now(),
      imageUrl: map['imageUrl'] as String? ?? 'assets/images/salon_lounge.jpg',
      active: map['active'] as bool? ?? true,
      applicableCategory: map['applicableCategory'] as String? ?? 'All Services',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Notification document (`notifications` collection).
class AppNotificationModel {
  final String id;
  final String title;
  final String message;
  final String audience; // 'All Customers', 'Package Holders', 'Staff', 'Individual'
  final String targetUserId;
  final String targetUserName;
  final String category; // 'Appointment', 'Payment', 'Offers', 'Package', 'General'
  final List<String> readBy;
  final DateTime createdAt;

  const AppNotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.audience,
    this.targetUserId = '',
    this.targetUserName = '',
    this.category = 'General',
    this.readBy = const [],
    required this.createdAt,
  });

  bool isReadBy(String uid) => uid.isNotEmpty && readBy.contains(uid);

  Map<String, dynamic> toMap() {
    return {
      'title': title.trim(),
      'message': message.trim(),
      'audience': audience,
      'targetUserId': targetUserId,
      'targetUserName': targetUserName,
      'category': category,
      'readBy': readBy,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory AppNotificationModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return AppNotificationModel(
      id: doc.id,
      title: map['title'] as String? ?? '',
      message: map['message'] as String? ?? '',
      audience: map['audience'] as String? ?? 'All Customers',
      targetUserId: map['targetUserId'] as String? ?? '',
      targetUserName: map['targetUserName'] as String? ?? '',
      category: map['category'] as String? ?? 'General',
      readBy: List<String>.from(map['readBy'] ?? const []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

/// Immutable audit log entry (`auditLogs` collection).
class AuditLogModel {
  final String id;
  final String actorUid;
  final String actorName;
  final String actorRole;
  final String action;
  final String targetType;
  final String targetId;
  final String details;
  final DateTime createdAt;

  const AuditLogModel({
    required this.id,
    required this.actorUid,
    required this.actorName,
    required this.actorRole,
    required this.action,
    required this.targetType,
    this.targetId = '',
    this.details = '',
    required this.createdAt,
  });

  factory AuditLogModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return AuditLogModel(
      id: doc.id,
      actorUid: map['actorUid'] as String? ?? '',
      actorName: map['actorName'] as String? ?? '',
      actorRole: map['actorRole'] as String? ?? '',
      action: map['action'] as String? ?? '',
      targetType: map['targetType'] as String? ?? '',
      targetId: map['targetId'] as String? ?? '',
      details: map['details'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

/// Customer contact message (`contactMessages` collection).
class ContactMessageModel {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String message;
  final String status; // 'Unread', 'Reviewed'
  final DateTime createdAt;

  const ContactMessageModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.message,
    this.status = 'Unread',
    required this.createdAt,
  });

  factory ContactMessageModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return ContactMessageModel(
      id: doc.id,
      userId: map['userId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      message: map['message'] as String? ?? '',
      status: map['status'] as String? ?? 'Unread',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
