import 'package:cloud_firestore/cloud_firestore.dart';

/// Firestore-backed staff member (`staff` collection).
/// Only [owner], [admin], and [staff] roles exist (no Receptionist role).
class StaffMemberModel {
  final String id;
  final String uid; // Linked Firebase Auth UID (if provisioned)
  final String name;
  final String role; // 'owner', 'admin', 'staff'
  final String specialization;
  final String experience;
  final double rating;
  final String phone;
  final String email;
  final String imageUrl;
  final String description;
  final bool active;
  final bool onDuty;
  final List<String> workingDays;
  final String startTime;
  final String endTime;
  final List<String> eligibleCategoryIds;
  final List<String> eligibleServiceIds;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const StaffMemberModel({
    required this.id,
    this.uid = '',
    required this.name,
    this.role = 'staff',
    this.specialization = '',
    this.experience = '',
    this.rating = 0,
    this.phone = '',
    this.email = '',
    this.imageUrl = '',
    this.description = '',
    this.active = true,
    this.onDuty = true,
    this.workingDays = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
    this.startTime = '10:00 AM',
    this.endTime = '08:00 PM',
    this.eligibleCategoryIds = const [],
    this.eligibleServiceIds = const [],
    this.createdAt,
    this.updatedAt,
  });

  bool canPerformService({String? serviceId, String? categoryId}) {
    if (eligibleServiceIds.isEmpty && eligibleCategoryIds.isEmpty) {
      return true;
    }
    if (serviceId != null &&
        serviceId.isNotEmpty &&
        eligibleServiceIds.contains(serviceId)) {
      return true;
    }
    if (categoryId != null &&
        categoryId.isNotEmpty &&
        eligibleCategoryIds.contains(categoryId)) {
      return true;
    }
    return false;
  }

  bool worksOnDate(DateTime date) {
    if (workingDays.isEmpty) return false;
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return workingDays.contains(names[date.weekday - 1]);
  }

  StaffMemberModel copyWith({
    String? id,
    String? uid,
    String? name,
    String? role,
    String? specialization,
    String? experience,
    double? rating,
    String? phone,
    String? email,
    String? imageUrl,
    String? description,
    bool? active,
    bool? onDuty,
    List<String>? workingDays,
    String? startTime,
    String? endTime,
    List<String>? eligibleCategoryIds,
    List<String>? eligibleServiceIds,
  }) {
    return StaffMemberModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      name: name ?? this.name,
      role: role ?? this.role,
      specialization: specialization ?? this.specialization,
      experience: experience ?? this.experience,
      rating: rating ?? this.rating,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      active: active ?? this.active,
      onDuty: onDuty ?? this.onDuty,
      workingDays: workingDays ?? this.workingDays,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      eligibleCategoryIds: eligibleCategoryIds ?? this.eligibleCategoryIds,
      eligibleServiceIds: eligibleServiceIds ?? this.eligibleServiceIds,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'uid': uid,
      'name': name.trim(),
      'role': role,
      'specialization': specialization.trim(),
      'experience': experience.trim(),
      'rating': rating,
      'phone': phone.trim(),
      'email': email.trim().toLowerCase(),
      'imageUrl': imageUrl.trim(),
      'description': description.trim(),
      'active': active,
      'onDuty': onDuty,
      'workingDays': workingDays,
      'startTime': startTime,
      'endTime': endTime,
      'eligibleCategoryIds': eligibleCategoryIds,
      'eligibleServiceIds': eligibleServiceIds,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory StaffMemberModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return StaffMemberModel(
      id: doc.id,
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      role: map['role'] as String? ?? 'staff',
      specialization: map['specialization'] as String? ?? '',
      experience: map['experience'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      phone: map['phone'] as String? ?? '',
      email: map['email'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      description: map['description'] as String? ?? '',
      active: map['active'] as bool? ?? true,
      onDuty: map['onDuty'] as bool? ?? true,
      workingDays: List<String>.from(
        map['workingDays'] ?? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
      ),
      startTime: map['startTime'] as String? ?? '10:00 AM',
      endTime: map['endTime'] as String? ?? '08:00 PM',
      eligibleCategoryIds:
          List<String>.from(map['eligibleCategoryIds'] ?? const []),
      eligibleServiceIds:
          List<String>.from(map['eligibleServiceIds'] ?? const []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
