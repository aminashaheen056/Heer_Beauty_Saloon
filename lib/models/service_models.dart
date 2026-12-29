import 'package:cloud_firestore/cloud_firestore.dart';

/// Main service category (`categories` collection).
class ServiceCategoryModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final bool active;
  final int sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ServiceCategoryModel({
    required this.id,
    required this.name,
    this.description = '',
    this.imageUrl = 'assets/images/salon_interior.png',
    this.active = true,
    this.sortOrder = 0,
    this.createdAt,
    this.updatedAt,
  });

  ServiceCategoryModel copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    bool? active,
    int? sortOrder,
  }) {
    return ServiceCategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      active: active ?? this.active,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'name': name.trim(),
      'nameLower': name.trim().toLowerCase(),
      'description': description.trim(),
      'imageUrl': imageUrl.trim(),
      'active': active,
      'sortOrder': sortOrder,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory ServiceCategoryModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return ServiceCategoryModel(
      id: doc.id,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? 'assets/images/salon_interior.png',
      active: map['active'] as bool? ?? true,
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Service subcategory linked to a parent [ServiceCategoryModel] (`subcategories` collection).
class ServiceSubcategoryModel {
  final String id;
  final String categoryId;
  final String categoryName;
  final String name;
  final String description;
  final String imageUrl;
  final bool active;
  final int sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ServiceSubcategoryModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    this.description = '',
    this.imageUrl = 'assets/images/salon_lounge.jpg',
    this.active = true,
    this.sortOrder = 0,
    this.createdAt,
    this.updatedAt,
  });

  ServiceSubcategoryModel copyWith({
    String? id,
    String? categoryId,
    String? categoryName,
    String? name,
    String? description,
    String? imageUrl,
    bool? active,
    int? sortOrder,
  }) {
    return ServiceSubcategoryModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      active: active ?? this.active,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'categoryId': categoryId,
      'categoryName': categoryName.trim(),
      'name': name.trim(),
      'nameLower': name.trim().toLowerCase(),
      'description': description.trim(),
      'imageUrl': imageUrl.trim(),
      'active': active,
      'sortOrder': sortOrder,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory ServiceSubcategoryModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return ServiceSubcategoryModel(
      id: doc.id,
      categoryId: map['categoryId'] as String? ?? '',
      categoryName: map['categoryName'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? 'assets/images/salon_lounge.jpg',
      active: map['active'] as bool? ?? true,
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Individual salon service linked to Main Category -> Subcategory (`services` collection).
class ServiceItemModel {
  final String id;
  final String categoryId;
  final String categoryName;
  final String subcategoryId;
  final String subcategoryName;
  final String name;
  final String description;
  final int price;
  final int durationMinutes;
  final String imageUrl;
  final bool active;
  final bool available;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ServiceItemModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.subcategoryId,
    required this.subcategoryName,
    required this.name,
    this.description = '',
    required this.price,
    required this.durationMinutes,
    this.imageUrl = 'assets/images/salon_lounge.jpg',
    this.active = true,
    this.available = true,
    this.createdAt,
    this.updatedAt,
  });

  /// True when both price and duration have been configured by the Owner/Admin.
  bool get isConfigured => price > 0 && durationMinutes > 0;

  ServiceItemModel copyWith({
    String? id,
    String? categoryId,
    String? categoryName,
    String? subcategoryId,
    String? subcategoryName,
    String? name,
    String? description,
    int? price,
    int? durationMinutes,
    String? imageUrl,
    bool? active,
    bool? available,
  }) {
    return ServiceItemModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      subcategoryName: subcategoryName ?? this.subcategoryName,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      imageUrl: imageUrl ?? this.imageUrl,
      active: active ?? this.active,
      available: available ?? this.available,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toMap({bool isNew = false}) {
    return {
      'categoryId': categoryId,
      'categoryName': categoryName.trim(),
      'subcategoryId': subcategoryId,
      'subcategoryName': subcategoryName.trim(),
      'name': name.trim(),
      'nameLower': name.trim().toLowerCase(),
      'description': description.trim(),
      'price': price,
      'durationMinutes': durationMinutes,
      'imageUrl': imageUrl.trim(),
      'active': active,
      'available': available,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory ServiceItemModel.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return ServiceItemModel(
      id: doc.id,
      categoryId: map['categoryId'] as String? ?? '',
      categoryName: map['categoryName'] as String? ?? '',
      subcategoryId: map['subcategoryId'] as String? ?? '',
      subcategoryName: map['subcategoryName'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 0,
      imageUrl: map['imageUrl'] as String? ?? 'assets/images/salon_lounge.jpg',
      active: map['active'] as bool? ?? true,
      available: map['available'] as bool? ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Template entry for the Owner's manual service catalog configuration assistant.
/// Never auto-populated into Firestore on startup; only available when the Owner
/// explicitly chooses to create items from this approved structure.
class ApprovedServiceTemplate {
  final String name;
  final String description;
  final String suggestedImage;
  final int suggestedDurationMinutes;

  const ApprovedServiceTemplate({
    required this.name,
    required this.description,
    required this.suggestedImage,
    this.suggestedDurationMinutes = 45,
  });
}

class ApprovedSubcategoryTemplate {
  final String name;
  final String description;
  final String suggestedImage;
  final List<ApprovedServiceTemplate> services;

  const ApprovedSubcategoryTemplate({
    required this.name,
    required this.description,
    required this.suggestedImage,
    required this.services,
  });
}

class ApprovedCategoryTemplate {
  final String name;
  final String description;
  final String suggestedImage;
  final List<ApprovedSubcategoryTemplate> subcategories;

  const ApprovedCategoryTemplate({
    required this.name,
    required this.description,
    required this.suggestedImage,
    required this.subcategories,
  });
}

/// Approved service catalog blueprint from Section 4 of the project specification.
/// Strictly excludes: Highlights, Balayage, Hair Wash, Dandruff Treatment,
/// Hair Smoothening, HD Makeup, Soft Glam Makeup, Eyebrow Cleanup, Full Leg Wax,
/// Full Arm Wax, Underarm Wax, Bikini Wax, Full Body Wax.
class ApprovedServiceCatalog {
  ApprovedServiceCatalog._();

  static const List<ApprovedCategoryTemplate> categories = [
    ApprovedCategoryTemplate(
      name: 'Hair Services',
      description: 'Structured hair cutting, styling, coloring, and owner-selected treatments.',
      suggestedImage: 'assets/images/hair_styling.jpg',
      subcategories: [
        ApprovedSubcategoryTemplate(
          name: 'Hair Cutting',
          description: 'Precision haircuts and trims tailored to face shape.',
          suggestedImage: 'assets/images/hair_cut.jpg',
          services: [
            ApprovedServiceTemplate(name: 'Bob Cut', description: 'Classic or textured bob haircut with clean framing.', suggestedImage: 'assets/images/hair_cut.jpg', suggestedDurationMinutes: 45),
            ApprovedServiceTemplate(name: 'Wolf Cut', description: 'Shaggy layered wolf cut with soft face-framing volume.', suggestedImage: 'assets/images/hair_cut.jpg', suggestedDurationMinutes: 50),
            ApprovedServiceTemplate(name: 'Layer Cut', description: 'Multi-level layers for movement and bounce.', suggestedImage: 'assets/images/hair_cut.jpg', suggestedDurationMinutes: 45),
            ApprovedServiceTemplate(name: 'Step Cut', description: 'Graduated step-cut silhouette for fuller volume.', suggestedImage: 'assets/images/hair_cut.jpg', suggestedDurationMinutes: 45),
            ApprovedServiceTemplate(name: 'U-Cut', description: 'Rounded U-shaped back hemline with soft ends.', suggestedImage: 'assets/images/hair_cut.jpg', suggestedDurationMinutes: 40),
            ApprovedServiceTemplate(name: 'V-Cut', description: 'Tapered V-shaped hemline for long hair.', suggestedImage: 'assets/images/hair_cut.jpg', suggestedDurationMinutes: 40),
            ApprovedServiceTemplate(name: 'Pixie Cut', description: 'Short sculpted pixie haircut.', suggestedImage: 'assets/images/hair_cut.jpg', suggestedDurationMinutes: 45),
            ApprovedServiceTemplate(name: 'Blunt Cut', description: 'Sharp even-length blunt hemline.', suggestedImage: 'assets/images/hair_cut.jpg', suggestedDurationMinutes: 35),
            ApprovedServiceTemplate(name: 'Feather Cut', description: 'Light feathered ends for soft, airy texture.', suggestedImage: 'assets/images/hair_cut.jpg', suggestedDurationMinutes: 45),
            ApprovedServiceTemplate(name: 'Front Bangs', description: 'Curtain, wispy, or straight front bangs styling.', suggestedImage: 'assets/images/hair_cut.jpg', suggestedDurationMinutes: 20),
            ApprovedServiceTemplate(name: 'Hair Trimming', description: 'Split-end trimming to maintain healthy length.', suggestedImage: 'assets/images/hair_cut.jpg', suggestedDurationMinutes: 30),
          ],
        ),
        ApprovedSubcategoryTemplate(
          name: 'Hair Styling',
          description: 'Blow dry, curls, waves, updos, and event hairstyles.',
          suggestedImage: 'assets/images/hair_styling.jpg',
          services: [
            ApprovedServiceTemplate(name: 'Blow Dry Styling', description: 'Voluminous salon blow-dry finish.', suggestedImage: 'assets/images/hair_blow_dry.jpg', suggestedDurationMinutes: 40),
            ApprovedServiceTemplate(name: 'Straight Hairstyle', description: 'Sleek heat-protected straightened styling.', suggestedImage: 'assets/images/hair_straightening.jpg', suggestedDurationMinutes: 45),
            ApprovedServiceTemplate(name: 'Curl Styling', description: 'Defined bouncy curls for events.', suggestedImage: 'assets/images/hair_curling.jpg', suggestedDurationMinutes: 50),
            ApprovedServiceTemplate(name: 'Beach Waves', description: 'Effortless soft textured waves.', suggestedImage: 'assets/images/hair_bridal_waves.jpg', suggestedDurationMinutes: 45),
            ApprovedServiceTemplate(name: 'Party Hairstyle', description: 'Polished festive hairstyle for gatherings.', suggestedImage: 'assets/images/hair_styling.jpg', suggestedDurationMinutes: 60),
            ApprovedServiceTemplate(name: 'Bridal Hairstyle', description: 'Signature bridal hair styling with dupatta setting.', suggestedImage: 'assets/images/hair_bridal_waves.jpg', suggestedDurationMinutes: 90),
            ApprovedServiceTemplate(name: 'Updo Hairstyle', description: 'Classic structured chignon or bun updo.', suggestedImage: 'assets/images/hair_styling.jpg', suggestedDurationMinutes: 60),
            ApprovedServiceTemplate(name: 'Braided Hairstyle', description: 'Intricate braided styling for casual or formal looks.', suggestedImage: 'assets/images/hair_styling.jpg', suggestedDurationMinutes: 50),
            ApprovedServiceTemplate(name: 'Simple Everyday Hairstyle', description: 'Neat everyday styling for daily wear.', suggestedImage: 'assets/images/hair_blow_dry.jpg', suggestedDurationMinutes: 30),
          ],
        ),
        ApprovedSubcategoryTemplate(
          name: 'Hair Coloring',
          description: 'Basic coloring, root touch-ups, and grey coverage.',
          suggestedImage: 'assets/images/hair_coloring.jpg',
          services: [
            ApprovedServiceTemplate(name: 'Global Hair Color', description: 'Full single-tone hair color application.', suggestedImage: 'assets/images/hair_coloring.jpg', suggestedDurationMinutes: 90),
            ApprovedServiceTemplate(name: 'Root Touch-Up', description: 'Seamless root color refresh.', suggestedImage: 'assets/images/hair_coloring.jpg', suggestedDurationMinutes: 60),
            ApprovedServiceTemplate(name: 'Grey Hair Coverage', description: 'Natural-looking full grey coverage.', suggestedImage: 'assets/images/hair_coloring.jpg', suggestedDurationMinutes: 75),
            ApprovedServiceTemplate(name: 'Hair Color Consultation', description: 'Shade matching and hair tone consultation.', suggestedImage: 'assets/images/hair_coloring.jpg', suggestedDurationMinutes: 20),
          ],
        ),
        ApprovedSubcategoryTemplate(
          name: 'Hair Treatments',
          description: 'Owner-selected nourishing hair care treatments.',
          suggestedImage: 'assets/images/hair_bridal_waves.jpg',
          services: [],
        ),
      ],
    ),
    ApprovedCategoryTemplate(
      name: 'Makeup Services',
      description: 'Bridal, nikkah, walima, engagement, party, formal, and natural makeup.',
      suggestedImage: 'assets/images/makeup_bridal.jpg',
      subcategories: [
        ApprovedSubcategoryTemplate(
          name: 'Bridal & Wedding Makeup',
          description: 'Bridal, engagement, nikkah, and walima makeovers.',
          suggestedImage: 'assets/images/makeup_bridal.jpg',
          services: [
            ApprovedServiceTemplate(name: 'Bridal Makeup', description: 'Complete bridal makeover with dupatta and jewellery setting.', suggestedImage: 'assets/images/makeup_bridal.jpg', suggestedDurationMinutes: 180),
            ApprovedServiceTemplate(name: 'Engagement Makeup', description: 'Radiant engagement look for photography and ceremonies.', suggestedImage: 'assets/images/makeup_engagement.jpg', suggestedDurationMinutes: 120),
            ApprovedServiceTemplate(name: 'Nikkah Makeup', description: 'Graceful pastel bridal look for Nikkah ceremonies.', suggestedImage: 'assets/images/makeup_nikkah.jpg', suggestedDurationMinutes: 150),
            ApprovedServiceTemplate(name: 'Walima Makeup', description: 'Luminous Walima reception makeover.', suggestedImage: 'assets/images/makeup_reception.jpg', suggestedDurationMinutes: 150),
          ],
        ),
        ApprovedSubcategoryTemplate(
          name: 'Party & Everyday Makeup',
          description: 'Party, formal, and natural makeup looks.',
          suggestedImage: 'assets/images/makeup_party.jpg',
          services: [
            ApprovedServiceTemplate(name: 'Party Makeup', description: 'Long-wear event makeup for festive occasions.', suggestedImage: 'assets/images/makeup_party.jpg', suggestedDurationMinutes: 75),
            ApprovedServiceTemplate(name: 'Formal Makeup', description: 'Refined evening and formal dinner makeup.', suggestedImage: 'assets/images/makeup_reception.jpg', suggestedDurationMinutes: 75),
            ApprovedServiceTemplate(name: 'Natural Makeup', description: 'Light, breathable everyday makeup enhancing natural features.', suggestedImage: 'assets/images/makeup_eye.jpg', suggestedDurationMinutes: 60),
          ],
        ),
      ],
    ),
    ApprovedCategoryTemplate(
      name: 'Skin Care',
      description: 'Professional facials, cleanups, and soothing skin care.',
      suggestedImage: 'assets/images/facial_hydrafacial.jpg',
      subcategories: [
        ApprovedSubcategoryTemplate(
          name: 'Facials & Cleanups',
          description: 'Cleansing, hydrating, and glow facial treatments.',
          suggestedImage: 'assets/images/facial_hydrafacial.jpg',
          services: [
            ApprovedServiceTemplate(name: 'Basic Facial', description: 'Gentle cleanse, exfoliation, and relaxing facial massage.', suggestedImage: 'assets/images/facial_treatment.jpg', suggestedDurationMinutes: 45),
            ApprovedServiceTemplate(name: 'Deep Cleansing Facial', description: 'Thorough pore cleansing and calming mask.', suggestedImage: 'assets/images/facial_hydrafacial.jpg', suggestedDurationMinutes: 60),
            ApprovedServiceTemplate(name: 'Hydrating Facial', description: 'Moisture-boosting facial care for dry or dull skin.', suggestedImage: 'assets/images/facial_hydrafacial.jpg', suggestedDurationMinutes: 60),
            ApprovedServiceTemplate(name: 'Glow Facial', description: 'Radiance-enhancing facial for festive occasions.', suggestedImage: 'assets/images/facial_gold.jpg', suggestedDurationMinutes: 60),
            ApprovedServiceTemplate(name: 'Face Cleanup', description: 'Express steam, scrub, and purifying care.', suggestedImage: 'assets/images/facial_scrub.jpg', suggestedDurationMinutes: 35),
            ApprovedServiceTemplate(name: 'Face Mask', description: 'Nourishing skin mask treatment.', suggestedImage: 'assets/images/facial_mask.jpg', suggestedDurationMinutes: 25),
          ],
        ),
      ],
    ),
    ApprovedCategoryTemplate(
      name: 'Hands & Feet Care',
      description: 'Manicures, pedicures, nail care, and hand & foot treatments.',
      suggestedImage: 'assets/images/nails_manicure.jpg',
      subcategories: [
        ApprovedSubcategoryTemplate(
          name: 'Manicure, Pedicure & Nail Care',
          description: 'Essential hand, foot, and nail care services.',
          suggestedImage: 'assets/images/nails_manicure.jpg',
          services: [
            ApprovedServiceTemplate(name: 'Basic Manicure', description: 'Nail shaping, cuticle care, scrub, and hand massage.', suggestedImage: 'assets/images/nails_manicure.jpg', suggestedDurationMinutes: 40),
            ApprovedServiceTemplate(name: 'Basic Pedicure', description: 'Soothing foot soak, heel smoothing, and nail care.', suggestedImage: 'assets/images/nails_pedicure.jpg', suggestedDurationMinutes: 50),
            ApprovedServiceTemplate(name: 'Nail Care', description: 'Clean shaping, buffing, and cuticle nourishment.', suggestedImage: 'assets/images/nails_french_manicure.jpg', suggestedDurationMinutes: 30),
            ApprovedServiceTemplate(name: 'Hand Care', description: 'Exfoliating and moisturizing hand treatment.', suggestedImage: 'assets/images/nails_manicure.jpg', suggestedDurationMinutes: 30),
            ApprovedServiceTemplate(name: 'Foot Care', description: 'Relaxing foot scrub and hydration care.', suggestedImage: 'assets/images/nails_pedicure.jpg', suggestedDurationMinutes: 35),
          ],
        ),
      ],
    ),
    ApprovedCategoryTemplate(
      name: 'Waxing',
      description: 'Appropriate waxing services configured by the Owner.',
      suggestedImage: 'assets/images/waxing_pot.jpg',
      subcategories: [
        ApprovedSubcategoryTemplate(
          name: 'Owner-Configured Waxing',
          description: 'Manage approved waxing services through the Admin Panel.',
          suggestedImage: 'assets/images/waxing_pot.jpg',
          services: [],
        ),
      ],
    ),
    ApprovedCategoryTemplate(
      name: 'Threading & Eyebrow Services',
      description: 'Precision eyebrow shaping and facial threading.',
      suggestedImage: 'assets/images/threading_eyebrows.jpg',
      subcategories: [
        ApprovedSubcategoryTemplate(
          name: 'Threading & Brow Shaping',
          description: 'Eyebrow shaping and gentle cotton-thread facial threading.',
          suggestedImage: 'assets/images/threading_eyebrows.jpg',
          services: [
            ApprovedServiceTemplate(name: 'Eyebrow Shaping', description: 'Custom brow shaping to frame your eyes naturally.', suggestedImage: 'assets/images/threading_eyebrows.jpg', suggestedDurationMinutes: 20),
            ApprovedServiceTemplate(name: 'Upper Lip Threading', description: 'Quick and gentle upper lip threading.', suggestedImage: 'assets/images/threading_precision.jpg', suggestedDurationMinutes: 10),
            ApprovedServiceTemplate(name: 'Forehead Threading', description: 'Smooth forehead threading for a neat hairline.', suggestedImage: 'assets/images/threading_facial.jpg', suggestedDurationMinutes: 15),
            ApprovedServiceTemplate(name: 'Chin Threading', description: 'Gentle chin threading.', suggestedImage: 'assets/images/threading_precision.jpg', suggestedDurationMinutes: 10),
            ApprovedServiceTemplate(name: 'Full Face Threading', description: 'Complete facial threading with soothing finish.', suggestedImage: 'assets/images/threading_facial.jpg', suggestedDurationMinutes: 30),
          ],
        ),
      ],
    ),
    ApprovedCategoryTemplate(
      name: 'Mehndi',
      description: 'Traditional, Arabic, bridal, party, and simple henna artistry.',
      suggestedImage: 'assets/images/mehndi_bridal.jpg',
      subcategories: [
        ApprovedSubcategoryTemplate(
          name: 'Henna Artistry',
          description: 'Pure henna designs for every occasion.',
          suggestedImage: 'assets/images/mehndi_bridal.jpg',
          services: [
            ApprovedServiceTemplate(name: 'Simple Mehndi', description: 'Minimalist hand motif for casual wear.', suggestedImage: 'assets/images/mehndi_arabic.jpg', suggestedDurationMinutes: 30),
            ApprovedServiceTemplate(name: 'Bridal Mehndi', description: 'Intricate traditional Pakistani bridal henna.', suggestedImage: 'assets/images/mehndi_bridal.jpg', suggestedDurationMinutes: 150),
            ApprovedServiceTemplate(name: 'Arabic Mehndi', description: 'Flowing Arabic floral trails.', suggestedImage: 'assets/images/mehndi_arabic.jpg', suggestedDurationMinutes: 45),
            ApprovedServiceTemplate(name: 'Traditional Mehndi', description: 'Dense paisley and mandala patterns.', suggestedImage: 'assets/images/mehndi_traditional.jpg', suggestedDurationMinutes: 60),
            ApprovedServiceTemplate(name: 'Party Mehndi', description: 'Festive henna designs for wedding guests and Eid.', suggestedImage: 'assets/images/mehndi_feet.jpg', suggestedDurationMinutes: 45),
          ],
        ),
      ],
    ),
  ];
}
