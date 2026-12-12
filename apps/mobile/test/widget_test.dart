import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/home/presentation/screens/dr01_home_screen.dart';

void main() {
  testWidgets(
    'AcciTrackApp displays proto ribbon and role shell in proto flavor',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionProvider.overrideWith(
              (ref) => SessionNotifier(
                ref,
                const AuthSession(
                  isAuthenticated: true,
                  hasCompletedOnboarding: true,
                ),
              ),
            ),
          ],
          child: const AcciTrackApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Banner), findsOneWidget);
      expect(find.byType(Dr01HomeScreen), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    },
  );

  testWidgets(
    'AcciTrackApp boots to Splash and moves to Onboarding on new session',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: AcciTrackApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('العربية'), findsOneWidget);
      expect(find.text('Français'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
    },
  );
}
