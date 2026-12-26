enum BookingStatus {
  pending('PENDING', 'Pending'),
  confirmed('CONFIRMED', 'Confirmed'),
  completed('COMPLETED', 'Completed');

  const BookingStatus(this.wireValue, this.label);
  final String wireValue;
  final String label;

  static BookingStatus fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'CONFIRMED':
        return BookingStatus.confirmed;
      case 'COMPLETED':
        return BookingStatus.completed;
      default:
        return BookingStatus.pending;
    }
  }
}

/// Firestore document model for `/bookings/{id}`.
class Booking {
  const Booking({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.clientName,
    required this.clientPhone,
    required this.preferredDate,
    required this.status,
    required this.createdAt,
    this.notes = '',
  });

  final String id;
  final String propertyId;
  final String propertyTitle;
  final String clientName;
  final String clientPhone;
  final String preferredDate;
  final BookingStatus status;
  final DateTime createdAt;
  final String notes;

  Booking copyWith({
    String? id,
    BookingStatus? status,
  }) {
    return Booking(
      id: id ?? this.id,
      propertyId: propertyId,
      propertyTitle: propertyTitle,
      clientName: clientName,
      clientPhone: clientPhone,
      preferredDate: preferredDate,
      status: status ?? this.status,
      createdAt: createdAt,
      notes: notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'propertyId': propertyId,
      'propertyTitle': propertyTitle,
      'clientName': clientName,
      'clientPhone': clientPhone,
      'preferredDate': preferredDate,
      'status': status.wireValue,
      'createdAt': createdAt.toIso8601String(),
      if (notes.isNotEmpty) 'notes': notes,
    };
  }

  factory Booking.fromMap(String id, Map<String, dynamic> data) {
    DateTime parsedDate = DateTime.now();
    final rawCreated = data['createdAt'];
    if (rawCreated is String) {
      parsedDate = DateTime.tryParse(rawCreated) ?? DateTime.now();
    } else if (rawCreated != null) {
      // Handle Firestore Timestamp without importing cloud_firestore in model.
      try {
        final dynamic ts = rawCreated;
        final dt = ts.toDate();
        if (dt is DateTime) parsedDate = dt;
      } catch (_) {}
    }

    return Booking(
      id: id,
      propertyId: (data['propertyId'] as String?) ?? '',
      propertyTitle: (data['propertyTitle'] as String?) ?? 'Selected Estate',
      clientName: (data['clientName'] as String?) ?? 'Prospective Buyer',
      clientPhone: (data['clientPhone'] as String?) ?? '',
      preferredDate: (data['preferredDate'] as String?) ?? '',
      status: BookingStatus.fromString(data['status'] as String?),
      createdAt: parsedDate,
      notes: (data['notes'] as String?) ?? '',
    );
  }
}
