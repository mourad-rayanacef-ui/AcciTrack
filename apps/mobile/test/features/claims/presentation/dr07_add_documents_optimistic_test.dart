import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/events/app_event_bus.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/presentation/screens/dr06_claim_detail_screen.dart';
import 'package:mobile/features/claims/presentation/screens/dr07_add_documents_screen.dart';

void main() {
  group('DR-07 & DR-06 Optimistic Add Evidence + Rollback (S7.3)', () {
    testWidgets(
      'DR-07 renders unused My Storage grid and category chips',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('en'),
              home: Dr07AddDocumentsScreen(claimId: 'clm_01'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Or choose from My storage'), findsOneWidget);
        expect(find.text("Other driver's papers"), findsOneWidget);
        expect(find.text('Damage'), findsOneWidget);
        expect(find.text('Other'), findsOneWidget);

        // Tap Damage chip
        await tester.ensureVisible(find.text('Damage'));
        await tester.tap(find.text('Damage'));
        await tester.pump();
      },
    );

    testWidgets(
      'DR-06 displays optimistic sending photo and rolls back on rejection',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('en'),
              home: Dr06ClaimDetailScreen(claimId: 'clm_01'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final now = DateTime.utc(2026, 12, 6, 12);
        container.read(optimisticAddedEvidenceProvider.notifier).addPending(
          'clm_01',
          [
            ClaimEvidenceItem(
              id: 'evi_opt_1',
              slotKey: 'added_later',
              kind: 'document',
              type: 'document',
              storagePath: '',
              thumbPath: '',
              sha256: '',
              originalSha256: '',
              width: 1200,
              height: 1600,
              sizeBytes: 1024,
              capturedAt: now,
              uploadedAt: now,
              addedLater: true,
              isSendingOptimistic: true,
            ),
          ],
        );
        await tester.pump();

        expect(
          find.byKey(const ValueKey('dr06_ev_thumb_evi_opt_1')),
          findsOneWidget,
        );

        // Simulate server rejection via AppEventBus
        container.read(eventBusProvider).fire(
              const EvidenceAttachRejectedEvent(
                claimId: 'clm_01',
                evidenceIds: ['evi_opt_1'],
                failure: ClaimClosedFailure(),
              ),
            );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('dr06_ev_thumb_evi_opt_1')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('dr06_attach_rollback_banner')),
          findsOneWidget,
        );
      },
    );
  });
}
