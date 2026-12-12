import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/claims/presentation/screens/dr07_add_documents_screen.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

void main() {
  Widget buildTestableWidget({
    String claimId = 'clm_01',
    List<Override> overrides = const [],
    List<String>? pushedLocations,
  }) {
    final router = GoRouter(
      initialLocation: '/claims/$claimId/documents',
      routes: [
        GoRoute(
          path: '/claims/:id/documents',
          builder: (context, state) => Dr07AddDocumentsScreen(claimId: claimId),
        ),
        GoRoute(
          path: '/camera',
          builder: (context, state) {
            pushedLocations?.add(state.uri.toString());
            return Scaffold(
              body: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(['evi_cam_doc_1']),
                child: const Text('Return Camera'),
              ),
            );
          },
        ),
        GoRoute(
          path: '/storage/pick',
          builder: (context, state) {
            pushedLocations?.add(state.uri.toString());
            return Scaffold(
              body: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(['evi_05']),
                child: const Text('Return Storage'),
              ),
            );
          },
        ),
      ],
    );

    return ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: router,
      ),
    );
  }

  group('DR-07 Add Documents Screen', () {
    testWidgets(
        'opens camera (document) and storage picker, '
        'links addedLater on submit', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final storageRepo = container.read(storageRepositoryProvider);

      // Ensure evi_05 exists in fake storage so link check works cleanly.
      final existing = await storageRepo.getEvidenceItems();
      expect(existing.valueOrNull, isNotEmpty);

      final pushed = <String>[];
      await tester.pumpWidget(
        buildTestableWidget(
          overrides: [
            storageRepositoryProvider.overrideWithValue(storageRepo),
          ],
          pushedLocations: pushed,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Add documents'), findsOneWidget);
      expect(find.text('Document notes'), findsOneWidget);
      expect(find.text('Send documents'), findsOneWidget);
      expect(find.text('Camera'), findsOneWidget);
      expect(find.text('Storage'), findsOneWidget);

      // Tap Storage button -> opens /storage/pick?type=document...
      await tester.tap(find.text('Storage'));
      await tester.pumpAndSettle();
      expect(pushed.last, startsWith('/storage/pick?type=document'));

      await tester.tap(find.text('Return Storage'));
      await tester.pumpAndSettle();
      expect(find.text('evi_05'), findsOneWidget);

      // Enter notes and submit
      final notesField = find.byType(TextField).first;
      await tester.enterText(notesField, 'Repair invoice from garage');
      await tester.pump();

      await tester.tap(find.text('Send documents'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final links = (await storageRepo.getEvidenceLinks('evi_05')).valueOrNull;
      expect(links, isNotNull);
      expect(
        links!.any(
          (l) =>
              l.claimId == 'clm_01' &&
              l.slotKey == 'added_later' &&
              l.addedLater,
        ),
        isTrue,
      );
      // Item stays in My Storage
      final itemStillThere = await storageRepo.getEvidenceItemById('evi_05');
      expect(itemStillThere.valueOrNull, isA<EvidenceItem>());
    });

    testWidgets('Camera button routes to /camera?type=document',
        (tester) async {
      final pushed = <String>[];
      await tester.pumpWidget(buildTestableWidget(pushedLocations: pushed));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Camera'));
      await tester.pumpAndSettle();
      expect(pushed, ['/camera?type=document']);

      await tester.tap(find.text('Return Camera'));
      await tester.pumpAndSettle();
      expect(find.text('...am_doc_1'), findsOneWidget);
    });
  });
}
