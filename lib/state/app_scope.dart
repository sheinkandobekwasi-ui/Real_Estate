import 'package:flutter/widgets.dart';

import '../services/auth_service.dart';
import '../services/estate_repository.dart';

/// Holds app-wide reactive services without external state-management overhead.
class AppState extends ChangeNotifier {
  AppState({
    required this.auth,
    required this.repository,
  }) {
    auth.addListener(notifyListeners);
    repository.addListener(notifyListeners);
  }

  final AuthService auth;
  final EstateRepository repository;

  @override
  void dispose() {
    auth.removeListener(notifyListeners);
    repository.removeListener(notifyListeners);
    auth.dispose();
    repository.dispose();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree.');
    return scope!.notifier!;
  }

  static AuthService authOf(BuildContext context) => of(context).auth;
  static EstateRepository repoOf(BuildContext context) => of(context).repository;
}
