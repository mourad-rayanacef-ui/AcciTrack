import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/routing/role_controller.dart';
import 'package:mobile/features/staff/presentation/screens/ad03_photo_viewer_screen.dart';
import 'package:mobile/shared/domain/user_role.dart';

void main() {
  Widget buildTestable({
    UserRole role = UserRole.adjuster,
    bool readOnly = false,
  }) {
    return ProviderScope(
      overrides: [
        currentRoleProvider.overrideWith((ref) => RoleController(role)),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Ad03PhotoViewerScreen(
          claimId: 'stf_clm_answered',
          initialEvidenceId: 'evi_02',
          readOnly: readOnly,
        ),
      ),
    );
  }

  group('AD-03 Photo Viewer Screen (S8.1)', () {
    testWidgets(
      'shows stamp, GPS distance, registered plate, and plate buttons',
      (tester) async {
      await tester.pumpWidget(buildTestable());
      await tester.pumpAndSettle();

      expect(find.textContaining('plate · 1 of 4'), findsOneWidget);
      expect(find.text('Taken'), findsOneWidget);
      expect(find.text('Server upload'), findsOneWidget);
      expect(find.text('GPS'), findsOneWidget);
      expect(find.text('Declared place'), findsOneWidget);
      expect(find.textContaining('from the photo'), findsOneWidget);
      expect(find.text('Registered plate'), findsOneWidget);
      expect(find.text('Plate matches'), findsOneWidget);
      expect(find.text('Does not match'), findsOneWidget);
    });

    testWidgets('hides plate check buttons for admin role', (tester) async {
      await tester.pumpWidget(buildTestable(role: UserRole.admin));
      await tester.pumpAndSettle();

      expect(find.text('Plate matches'), findsNothing);
      expect(find.text('Does not match'), findsNothing);
    });
  });
}
