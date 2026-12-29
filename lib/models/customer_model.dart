import 'package:cloud_firestore/cloud_firestore.dart';

/// Registered customer model backed by Firestore `users/{uid}`.
class CustomerModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String photoUrl;
  final bool blocked;
  final bool notificationsEnabled;
  final List<String> favouriteServices;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CustomerModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.address = '',
    this.photoUrl = '',
    this.blocked = false,
    this.notificationsEnabled = true,
    this.favouriteServices = const [],
    this.createdAt,
    this.updatedAt,
  });

  String get id => uid;

  CustomerModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? photoUrl,
    bool? blocked,
    bool? notificationsEnabled,
    List<String>? favouriteServices,
  }) {
    return CustomerModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      photoUrl: photoUrl ?? this.photoUrl,
      blocked: blocked ?? this.blocked,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      favouriteServices: favouriteServices ?? this.favouriteServices,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory CustomerModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return CustomerModel(
      uid: doc.id,
      fullName: map['fullName'] as String? ??
          (map['email'] as String?)?.split('@').first ??
          'Customer',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      address: map['address'] as String? ?? '',
      photoUrl: map['photoUrl'] as String? ?? '',
      blocked: map['blocked'] as bool? ?? false,
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      favouriteServices:
          List<String>.from(map['favouriteServices'] ?? const []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
