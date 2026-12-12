import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/routing/role_controller.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/domain/form_engine/schema_answer_resolver.dart';
import 'package:mobile/features/staff/presentation/screens/ad02_case_review_screen.dart';
import 'package:mobile/shared/domain/user_role.dart';

void main() {
  Widget buildTestable({
    required String claimId,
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
        home: Ad02CaseReviewScreen(claimId: claimId, readOnly: readOnly),
      ),
    );
  }

  group('AD-02 Case Review Screen (S8.1)', () {
    testWidgets('renders driver, plate check, policy, photos, answers, actions',
        (tester) async {
      await tester.pumpWidget(buildTestable(claimId: 'stf_clm_answered'));
      await tester.pumpAndSettle();

      expect(find.textContaining('AT-2026-0148'), findsOneWidget);
      expect(find.text('Amine Belkacem'), findsOneWidget);
      expect(find.text('Plate check'), findsOneWidget);
      expect(find.text('Confirm policy'), findsOneWidget);
      expect(find.text('Added later'), findsWidgets);
      expect(find.text('Request info'), findsOneWidget);
      expect(find.text('Reject'), findsOneWidget);
      expect(find.text('Approve'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Driver responses'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Driver responses'), findsOneWidget);
    });

    testWidgets('hides all action bars when role is admin or readOnly is true',
        (tester) async {
      await tester.pumpWidget(
        buildTestable(claimId: 'stf_clm_answered', role: UserRole.admin),
      );
      await tester.pumpAndSettle();

      expect(find.text('Read-only view'), findsOneWidget);
      expect(find.text('Confirm policy'), findsNothing);
      expect(find.text('Matches'), findsNothing);
      expect(find.text('Request info'), findsNothing);
      expect(find.text('Reject'), findsNothing);
      expect(find.text('Approve'), findsNothing);
    });

    testWidgets('Confirm policy updates verification status badge',
        (tester) async {
      await tester.pumpWidget(buildTestable(claimId: 'stf_clm_answered'));
      await tester.pumpAndSettle();

      expect(find.text('To be verified'), findsOneWidget);
      await tester.tap(find.text('Confirm policy'));
      await tester.pumpAndSettle();

      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('Confirm policy'), findsNothing);
    });

    test('SchemaAnswerResolver hides staffVisible=false items in staff view',
        () {
      const schema = ClaimFormSchema(
        schemaId: 's1',
        version: 1,
        status: 'published',
        sections: [
          FormSection(
            key: 'sec1',
            step: 1,
            title: LocalizedText({'en': 'Details'}),
            items: [
              FormItem(
                key: 'public_fact',
                type: FormItemType.text,
                rawType: 'text',
                label: LocalizedText({'en': 'Public fact'}),
                text: LocalizedText({}),
                hint: LocalizedText({}),
                required: false,
              ),
              FormItem(
                key: 'hidden_fact',
                type: FormItemType.text,
                rawType: 'text',
                label: LocalizedText({'en': 'Hidden fact'}),
                text: LocalizedText({}),
                hint: LocalizedText({}),
                required: false,
                staffVisible: false,
              ),
            ],
          ),
        ],
      );
      const bundle = ClaimAnswersBundle(
        answers: {'public_fact': 'Visible', 'hidden_fact': 'Secret'},
      );

      final staffSections = SchemaAnswerResolver.resolve(
        bundle: bundle,
        schema: schema,
        localeCode: 'en',
        staffOnly: true,
      );
      expect(staffSections.single.rows, hasLength(1));
      expect(staffSections.single.rows.single.label, 'Public fact');
    });
  });
}
