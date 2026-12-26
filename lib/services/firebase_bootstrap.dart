import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Free-tier Firebase bootstrap (Firestore + Auth ONLY — zero Storage bucket).
///
/// When `google-services.json` (Android) or `DefaultFirebaseOptions` (Web) are
/// present, Firebase activates automatically. Otherwise, the app gracefully
/// runs on an identical reactive local store so all screens, streams, instant
/// ADMIN privileges, and CRUD flows remain fully interactive out of the box.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _initialized = false;
  static bool _isLive = false;
  static String? _statusNote;

  static bool get isLive => _isLive;
  static String get modeLabel => _isLive ? 'Cloud Firestore Live' : 'Local Demo Store';
  static String? get statusNote => _statusNote;

  static Future<bool> initialize() async {
    if (_initialized) return _isLive;
    _initialized = true;

    try {
      if (Firebase.apps.isNotEmpty) {
        _isLive = true;
        return true;
      }

      // On Web, calling initializeApp() without options throws unless Firebase
      // config scripts are injected in index.html. We guard it cleanly.
      await Firebase.initializeApp();
      _isLive = true;
      _statusNote = 'Connected to Cloud Firestore (Free Tier, no Storage).';
      return true;
    } catch (e) {
      _isLive = false;
      _statusNote =
          'Running in reactive Local Demo Store. Run `flutterfire configure` '
          'to bind your live Firebase Auth & Firestore project.';
      if (kDebugMode) {
        debugPrint('[FirebaseBootstrap] Fallback to local store: $e');
      }
      return false;
    }
  }
}
