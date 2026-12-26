import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/seed_properties.dart';
import '../models/booking.dart';
import '../models/property.dart';
import 'firebase_bootstrap.dart';

/// Free-tier Cloud Firestore repository for `/properties` and `/bookings`
/// (zero Firebase Storage calls — stores local asset paths only).
///
/// Automatically falls back to a broadcast-stream in-memory store when
/// Firebase is not yet configured so every `StreamBuilder` stays real-time.
class EstateRepository extends ChangeNotifier {
  EstateRepository({bool? useLiveFirebase})
      : _useLive = useLiveFirebase ?? FirebaseBootstrap.isLive {
    if (_useLive) {
      _firestore = FirebaseFirestore.instance;
    } else {
      _localProperties = List<Property>.from(kSeedProperties);
      _localBookings = List<Booking>.from(kSeedBookings);
    }
  }

  final bool _useLive;
  FirebaseFirestore? _firestore;

  final StreamController<List<Property>> _propertiesController =
      StreamController<List<Property>>.broadcast();
  final StreamController<List<Booking>> _bookingsController =
      StreamController<List<Booking>>.broadcast();

  List<Property> _localProperties = [];
  List<Booking> _localBookings = [];

  bool get isLiveFirestore => _useLive;
  List<Property> get cachedLocalProperties => List.unmodifiable(_localProperties);

  /// Real-time stream of `/properties`.
  Stream<List<Property>> watchProperties() {
    if (_useLive) {
      return _firestore!
          .collection('properties')
          .snapshots()
          .map((snap) => snap.docs
              .map((d) => Property.fromMap(d.id, d.data()))
              .toList(growable: false));
    }

    return _streamWithInitial(
      _propertiesController.stream,
      () => List<Property>.unmodifiable(_localProperties),
    );
  }

  /// Real-time stream of a single property `/properties/{id}`.
  Stream<Property?> watchPropertyById(String id) {
    if (_useLive) {
      return _firestore!
          .collection('properties')
          .doc(id)
          .snapshots()
          .map((doc) => doc.exists && doc.data() != null
              ? Property.fromMap(doc.id, doc.data()!)
              : null);
    }

    return watchProperties().map((items) {
      for (final item in items) {
        if (item.id == id) return item;
      }
      return null;
    });
  }

  /// Real-time stream of `/bookings`, newest first.
  Stream<List<Booking>> watchBookings() {
    if (_useLive) {
      return _firestore!
          .collection('bookings')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snap) => snap.docs
              .map((d) => Booking.fromMap(d.id, d.data()))
              .toList(growable: false));
    }

    return _streamWithInitial(
      _bookingsController.stream,
      () => List<Booking>.unmodifiable(_localBookings),
    );
  }

  /// Create or update a listing in `/properties`.
  Future<Property> saveProperty(Property property, {bool isNew = false}) async {
    if (_useLive) {
      final col = _firestore!.collection('properties');
      if (isNew || property.id.isEmpty) {
        final ref = await col.add(property.toMap());
        return property.copyWith(id: ref.id);
      } else {
        await col.doc(property.id).set(property.toMap(), SetOptions(merge: true));
        return property;
      }
    }

    if (isNew || property.id.isEmpty) {
      final created = property.copyWith(
        id: 'prop-${DateTime.now().millisecondsSinceEpoch}',
      );
      _localProperties = [created, ..._localProperties];
      _propertiesController.add(List.unmodifiable(_localProperties));
      notifyListeners();
      return created;
    }

    _localProperties = _localProperties
        .map((p) => p.id == property.id ? property : p)
        .toList();
    _propertiesController.add(List.unmodifiable(_localProperties));
    notifyListeners();
    return property;
  }

  Future<void> togglePropertyStatus(Property property) async {
    final next = property.isAvailable
        ? PropertyStatus.reserved
        : PropertyStatus.available;
    await saveProperty(property.copyWith(status: next));
  }

  Future<void> deleteProperty(String id) async {
    if (_useLive) {
      await _firestore!.collection('properties').doc(id).delete();
      return;
    }

    _localProperties = _localProperties.where((p) => p.id != id).toList();
    _propertiesController.add(List.unmodifiable(_localProperties));
    notifyListeners();
  }

  /// One-tap portfolio seed for newly connected Firestore databases.
  Future<void> seedGhanaPortfolio() async {
    if (_useLive) {
      final batch = _firestore!.batch();
      final col = _firestore!.collection('properties');
      for (final prop in kSeedProperties) {
        batch.set(col.doc(prop.id), prop.toMap(), SetOptions(merge: true));
      }
      await batch.commit();
      return;
    }

    _localProperties = List<Property>.from(kSeedProperties);
    _propertiesController.add(List.unmodifiable(_localProperties));
    notifyListeners();
  }

  /// Submit a viewing booking into `/bookings`.
  Future<Booking> submitBooking({
    required String propertyId,
    required String propertyTitle,
    required String clientName,
    required String clientPhone,
    required String preferredDate,
    String notes = '',
  }) async {
    final now = DateTime.now();
    final draft = Booking(
      id: '',
      propertyId: propertyId,
      propertyTitle: propertyTitle,
      clientName: clientName.trim(),
      clientPhone: clientPhone.trim(),
      preferredDate: preferredDate.trim(),
      status: BookingStatus.pending,
      createdAt: now,
      notes: notes.trim(),
    );

    if (_useLive) {
      final ref = await _firestore!.collection('bookings').add({
        ...draft.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      return draft.copyWith(id: ref.id);
    }

    final created = Booking(
      id: 'bk-${now.millisecondsSinceEpoch}',
      propertyId: draft.propertyId,
      propertyTitle: draft.propertyTitle,
      clientName: draft.clientName,
      clientPhone: draft.clientPhone,
      preferredDate: draft.preferredDate,
      status: BookingStatus.pending,
      createdAt: now,
      notes: draft.notes,
    );
    _localBookings = [created, ..._localBookings];
    _bookingsController.add(List.unmodifiable(_localBookings));
    notifyListeners();
    return created;
  }

  Future<void> updateBookingStatus(String bookingId, BookingStatus status) async {
    if (_useLive) {
      await _firestore!
          .collection('bookings')
          .doc(bookingId)
          .update({'status': status.wireValue});
      return;
    }

    _localBookings = _localBookings
        .map((b) => b.id == bookingId ? b.copyWith(status: status) : b)
        .toList();
    _bookingsController.add(List.unmodifiable(_localBookings));
    notifyListeners();
  }

  Future<void> deleteBooking(String bookingId) async {
    if (_useLive) {
      await _firestore!.collection('bookings').doc(bookingId).delete();
      return;
    }

    _localBookings = _localBookings.where((b) => b.id != bookingId).toList();
    _bookingsController.add(List.unmodifiable(_localBookings));
    notifyListeners();
  }

  /// Emits current snapshot immediately to new `StreamBuilder` listeners, then
  /// forwards subsequent broadcast updates seamlessly.
  Stream<T> _streamWithInitial<T>(Stream<T> updates, T Function() readCurrent) {
    return Stream<T>.multi((controller) {
      controller.add(readCurrent());
      final sub = updates.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = sub.cancel;
    });
  }

  @override
  void dispose() {
    _propertiesController.close();
    _bookingsController.close();
    super.dispose();
  }
}
