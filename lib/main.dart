import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/admin_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/estates_screen.dart';
import 'screens/login_screen.dart';
import 'screens/property_detail_screen.dart';
import 'screens/register_screen.dart';
import 'services/auth_service.dart';
import 'services/estate_repository.dart';
import 'services/firebase_bootstrap.dart';
import 'state/app_scope.dart';
import 'theme/editorial_theme.dart';
import 'widgets/glass_sidebar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();

  final appState = AppState(
    auth: AuthService(),
    repository: EstateRepository(),
  );

  runApp(AureliaRealEstateApp(appState: appState));
}

class AureliaRealEstateApp extends StatefulWidget {
  const AureliaRealEstateApp({super.key, required this.appState});

  final AppState appState;

  @override
  State<AureliaRealEstateApp> createState() => _AureliaRealEstateAppState();
}

class _AureliaRealEstateAppState extends State<AureliaRealEstateApp> {
  late final GoRouter _router = GoRouter(
    initialLocation: '/dashboard',
    routes: [
      ShellRoute(
        builder: (context, state, child) => GlassSidebarShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/',
            redirect: (_, __) => '/dashboard',
          ),
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardScreen(),
            ),
          ),
          GoRoute(
            path: '/estates',
            name: 'estates',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: EstatesScreen(),
            ),
          ),
          GoRoute(
            path: '/property/:id',
            name: 'property',
            pageBuilder: (context, state) => NoTransitionPage(
              child: PropertyDetailScreen(
                propertyId: state.pathParameters['id'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/admin',
            name: 'admin',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AdminScreen(),
            ),
          ),
          GoRoute(
            path: '/login',
            name: 'login',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: LoginScreen(),
            ),
          ),
          GoRoute(
            path: '/register',
            name: 'register',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: RegisterScreen(),
            ),
          ),
        ],
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.appState,
      child: MaterialApp.router(
        title: 'Aurelia Ghana — Architectural Estates',
        debugShowCheckedModeBanner: false,
        theme: EditorialTheme.dark(),
        routerConfig: _router,
      ),
    );
  }
}
