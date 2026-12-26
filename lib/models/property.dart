enum PropertyStatus {
  available('AVAILABLE', 'Available'),
  reserved('RESERVED', 'Reserved');

  const PropertyStatus(this.wireValue, this.label);
  final String wireValue;
  final String label;

  static PropertyStatus fromString(String? value) {
    if (value?.toUpperCase() == 'RESERVED') return PropertyStatus.reserved;
    return PropertyStatus.available;
  }
}

/// Firestore document model for `/properties/{id}`.
class Property {
  const Property({
    required this.id,
    required this.title,
    required this.area,
    required this.priceGhs,
    required this.description,
    required this.imagePath,
    required this.status,
    required this.locationGps,
    this.bedrooms = 4,
    this.bathrooms = 4,
    this.areaSqm = 460,
    this.architectNote = 'Bespoke tropical modernism crafted in local stone and iroko.',
    this.featured = false,
  });

  final String id;
  final String title;
  final String area;
  final double priceGhs;
  final String description;
  final String imagePath;
  final PropertyStatus status;
  final String locationGps;
  final int bedrooms;
  final int bathrooms;
  final int areaSqm;
  final String architectNote;
  final bool featured;

  bool get isAvailable => status == PropertyStatus.available;

  Property copyWith({
    String? id,
    String? title,
    String? area,
    double? priceGhs,
    String? description,
    String? imagePath,
    PropertyStatus? status,
    String? locationGps,
    int? bedrooms,
    int? bathrooms,
    int? areaSqm,
    String? architectNote,
    bool? featured,
  }) {
    return Property(
      id: id ?? this.id,
      title: title ?? this.title,
      area: area ?? this.area,
      priceGhs: priceGhs ?? this.priceGhs,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      status: status ?? this.status,
      locationGps: locationGps ?? this.locationGps,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      areaSqm: areaSqm ?? this.areaSqm,
      architectNote: architectNote ?? this.architectNote,
      featured: featured ?? this.featured,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'area': area,
      'priceGhs': priceGhs,
      'description': description,
      'imagePath': imagePath,
      'status': status.wireValue,
      'locationGps': locationGps,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'areaSqm': areaSqm,
      'architectNote': architectNote,
      'featured': featured,
    };
  }

  factory Property.fromMap(String id, Map<String, dynamic> data) {
    final rawPrice = data['priceGhs'];
    final price = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '') ?? 0;

    return Property(
      id: id,
      title: (data['title'] as String?)?.trim() ?? 'Untitled Residence',
      area: (data['area'] as String?)?.trim() ?? 'East Legon',
      priceGhs: price,
      description: (data['description'] as String?)?.trim() ?? '',
      imagePath: (data['imagePath'] as String?)?.trim() ??
          'assets/images/estates/east_legon_villa.jpg',
      status: PropertyStatus.fromString(data['status'] as String?),
      locationGps: (data['locationGps'] as String?)?.trim() ?? '5.6355, -0.1610',
      bedrooms: (data['bedrooms'] as num?)?.toInt() ?? 4,
      bathrooms: (data['bathrooms'] as num?)?.toInt() ?? 4,
      areaSqm: (data['areaSqm'] as num?)?.toInt() ?? 460,
      architectNote: (data['architectNote'] as String?)?.trim() ??
          'Bespoke tropical modernism crafted in local stone and iroko.',
      featured: (data['featured'] as bool?) ?? false,
    );
  }
}
