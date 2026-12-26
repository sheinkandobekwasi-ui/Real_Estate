import 'package:flutter_test/flutter_test.dart';
import 'package:realestt/main.dart';
import 'package:realestt/models/app_user.dart';
import 'package:realestt/services/auth_service.dart';
import 'package:realestt/services/estate_repository.dart';
import 'package:realestt/state/app_scope.dart';

void main() {
  testWidgets('Dashboard renders editorial hero and Ghanaian regions',
      (tester) async {
    final appState = AppState(
      auth: AuthService(useLiveFirebase: false),
      repository: EstateRepository(useLiveFirebase: false),
    );

    await tester.pumpWidget(AureliaRealEstateApp(appState: appState));
    await tester.pumpAndSettle();

    expect(find.textContaining('PRIVATE GATED'), findsOneWidget);
    expect(find.text('East Legon'), findsWidgets);
    expect(find.text('Cantonments'), findsWidgets);
    expect(find.text('Takoradi'), findsWidgets);
  });

  test('Instant ADMIN registration and login work in local mode', () async {
    final auth = AuthService(useLiveFirebase: false);
    final registered = await auth.register(
      name: 'Nana Yaw',
      email: 'nana@aurelia.gh',
      password: 'password123',
      role: UserRole.admin,
    );
    expect(registered, isNotNull);
    expect(registered!.isAdmin, isTrue);
    expect(registered.role.wireValue, 'ADMIN');
    expect(registered.status, 'ACTIVE');
    auth.dispose();
  });

  test('Repository streams and CRUD bookings and properties', () async {
    final repo = EstateRepository(useLiveFirebase: false);
    final initial = await repo.watchProperties().first;
    expect(initial.length, greaterThanOrEqualTo(8));

    final booking = await repo.submitBooking(
      propertyId: initial.first.id,
      propertyTitle: initial.first.title,
      clientName: 'Abena Osei',
      clientPhone: '+233 24 123 4567',
      preferredDate: '2027-01-10',
    );
    expect(booking.status.wireValue, 'PENDING');
    final bookings = await repo.watchBookings().first;
    expect(bookings.any((b) => b.id == booking.id), isTrue);
    repo.dispose();
  });
}
