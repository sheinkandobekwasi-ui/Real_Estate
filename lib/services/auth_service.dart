import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import 'firebase_bootstrap.dart';

/// Handles Firebase Auth + `/users/{uid}` role persistence with INSTANT `ADMIN`
/// access on both registration and login (no approval queues or lockouts).
class AuthService extends ChangeNotifier {
  AuthService({bool? useLiveFirebase})
      : _useLive = useLiveFirebase ?? FirebaseBootstrap.isLive {
    if (_useLive) {
      _auth = FirebaseAuth.instance;
      _firestore = FirebaseFirestore.instance;
      _authSub = _auth!.authStateChanges().listen(_handleFirebaseAuthChange);
    }
  }

  final bool _useLive;
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  StreamSubscription<User?>? _authSub;

  AppUser? _currentUser;
  bool _isBusy = false;
  String? _error;

  // In-memory account store for Local Demo Store mode.
  final Map<String, ({String password, AppUser user})> _localAccounts = {
    'admin@aurelia.gh': (
      password: 'password',
      user: AppUser(
        uid: 'demo-admin-001',
        name: 'Kofi Asante',
        email: 'admin@aurelia.gh',
        role: UserRole.admin,
        status: 'ACTIVE',
        createdAt: DateTime(2026, 11, 1),
      ),
    ),
    'client@aurelia.gh': (
      password: 'password',
      user: AppUser(
        uid: 'demo-client-001',
        name: 'Ama Serwaa',
        email: 'client@aurelia.gh',
        role: UserRole.client,
        status: 'ACTIVE',
        createdAt: DateTime(2026, 11, 15),
      ),
    ),
  };

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isBusy => _isBusy;
  String? get error => _error;
  bool get isLiveFirebase => _useLive;

  Future<void> _handleFirebaseAuthChange(User? fbUser) async {
    if (fbUser == null) {
      _currentUser = null;
      notifyListeners();
      return;
    }

    try {
      final doc = await _firestore!.collection('users').doc(fbUser.uid).get();
      if (doc.exists && doc.data() != null) {
        _currentUser = AppUser.fromMap(fbUser.uid, doc.data()!);
      } else {
        _currentUser = AppUser(
          uid: fbUser.uid,
          name: fbUser.displayName ?? 'Aurelia Member',
          email: fbUser.email ?? '',
          role: UserRole.client,
          status: 'ACTIVE',
          createdAt: DateTime.now(),
        );
      }
      notifyListeners();
    } catch (_) {
      // Retain existing in-memory user profile if network hiccups.
    }
  }

  /// Registers a user and immediately persists `role` (`CLIENT` or `ADMIN`)
  /// and `status: 'ACTIVE'` to `/users/{uid}` with zero approval queue.
  Future<AppUser?> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _setBusy(true);
    _error = null;
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = name.trim();

    try {
      if (_useLive) {
        final cred = await _auth!.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        final fbUser = cred.user!;
        await fbUser.updateDisplayName(cleanName);

        final appUser = AppUser(
          uid: fbUser.uid,
          name: cleanName,
          email: cleanEmail,
          role: role,
          status: 'ACTIVE',
          createdAt: DateTime.now(),
        );

        await _firestore!.collection('users').doc(fbUser.uid).set({
          ...appUser.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        _currentUser = appUser;
        notifyListeners();
        return appUser;
      }

      // Local reactive fallback.
      await Future<void>.delayed(const Duration(milliseconds: 260));
      final uid = 'local-${DateTime.now().millisecondsSinceEpoch}';
      final appUser = AppUser(
        uid: uid,
        name: cleanName.isEmpty ? 'Aurelia Member' : cleanName,
        email: cleanEmail,
        role: role,
        status: 'ACTIVE',
        createdAt: DateTime.now(),
      );
      _localAccounts[cleanEmail] = (password: password, user: appUser);
      _currentUser = appUser;
      notifyListeners();
      return appUser;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Registration failed. Please verify your details.';
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Unable to create account right now: $e';
      notifyListeners();
      return null;
    } finally {
      _setBusy(false);
    }
  }

  /// Signs in with selected role (`CLIENT` / `ADMIN`). Selecting `ADMIN`
  /// writes `role: 'ADMIN'` and `status: 'ACTIVE'` straight to `/users/{uid}`.
  Future<AppUser?> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _setBusy(true);
    _error = null;
    final cleanEmail = email.trim().toLowerCase();

    try {
      if (_useLive) {
        final cred = await _auth!.signInWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        final fbUser = cred.user!;
        final userRef = _firestore!.collection('users').doc(fbUser.uid);
        final snap = await userRef.get();

        final resolvedName = snap.data()?['name'] as String? ??
            fbUser.displayName ??
            cleanEmail.split('@').first;

        final appUser = AppUser(
          uid: fbUser.uid,
          name: resolvedName,
          email: cleanEmail,
          role: role,
          status: 'ACTIVE',
          createdAt: DateTime.now(),
        );

        await userRef.set({
          'name': appUser.name,
          'email': appUser.email,
          'role': role.wireValue,
          'status': 'ACTIVE',
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        _currentUser = appUser;
        notifyListeners();
        return appUser;
      }

      // Local reactive fallback — accepts existing accounts or creates a fresh
      // local session with the selected role for effortless instant access.
      await Future<void>.delayed(const Duration(milliseconds: 220));
      final existing = _localAccounts[cleanEmail];
      if (existing != null) {
        final updated = existing.user.copyWith(role: role, status: 'ACTIVE');
        _localAccounts[cleanEmail] = (password: password, user: updated);
        _currentUser = updated;
        notifyListeners();
        return updated;
      }

      final fallbackName = cleanEmail
          .split('@')
          .first
          .replaceAll(RegExp(r'[._-]+'), ' ')
          .trim();
      final titledName = fallbackName.isEmpty
          ? 'Aurelia Member'
          : fallbackName
              .split(' ')
              .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
              .join(' ');
      final newUser = AppUser(
        uid: 'local-${DateTime.now().millisecondsSinceEpoch}',
        name: titledName,
        email: cleanEmail,
        role: role,
        status: 'ACTIVE',
        createdAt: DateTime.now(),
      );
      _localAccounts[cleanEmail] = (password: password, user: newUser);
      _currentUser = newUser;
      notifyListeners();
      return newUser;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Sign-in failed. Please verify your credentials.';
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Unable to sign in right now: $e';
      notifyListeners();
      return null;
    } finally {
      _setBusy(false);
    }
  }

  /// Instant role elevation / preview toggle with zero approval gates.
  Future<void> activateRole(UserRole role) async {
    if (_currentUser == null) {
      _currentUser = AppUser(
        uid: 'instant-${DateTime.now().millisecondsSinceEpoch}',
        name: role == UserRole.admin ? 'Estate Director' : 'Guest Collector',
        email: role == UserRole.admin ? 'director@aurelia.gh' : 'guest@aurelia.gh',
        role: role,
        status: 'ACTIVE',
        createdAt: DateTime.now(),
      );
      notifyListeners();
      return;
    }

    final updated = _currentUser!.copyWith(role: role, status: 'ACTIVE');
    _currentUser = updated;
    notifyListeners();

    if (_useLive && _auth?.currentUser != null) {
      await _firestore!.collection('users').doc(updated.uid).set({
        'role': role.wireValue,
        'status': 'ACTIVE',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<void> signOut() async {
    if (_useLive) {
      await _auth?.signOut();
    }
    _currentUser = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
