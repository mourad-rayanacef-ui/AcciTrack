import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/storage/application/storage_providers.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/presentation/widgets/pp03_pick_storage_sheet.dart';

Widget _buildPickSheetApp({
  required void Function(List<String>? ids) onResult,
  EvidenceType initialType = EvidenceType.scene,
  ProviderContainer? container,
}) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: ElevatedButton(
            onPressed: () async {
              final result = await Pp03PickStorageSheet.show(
                context,
                initialType: initialType,
              );
              onResult(result);
            },
            child: const Text('Open Picker'),
          ),
        ),
      ),
      GoRoute(
        path: '/camera',
        builder: (context, state) =>
            const Scaffold(body: Text('Camera Screen')),
      ),
    ],
  );

  return UncontrolledProviderScope(
    container: container ?? ProviderContainer(),
    child: MaterialApp.router(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    ),
  );
}

void main() {
  group('PP-03 Pick from My Storage Sheet', () {
    testWidgets('renders title, requested type pill, and matching photo tiles',
        (tester) async {
      await tester.pumpWidget(_buildPickSheetApp(onResult: (_) {}));
      await tester.tap(find.text('Open Picker'));
      await tester.pumpAndSettle();

      expect(find.text('Choose from My storage'), findsOneWidget);
      expect(find.text('For: Scene photos'), findsOneWidget);
      expect(find.text('Take a new photo'), findsOneWidget);
      // Only scene items (evi_01 and evi_08) should be listed.
      expect(find.byKey(const ValueKey('pick_tile_evi_01')), findsOneWidget);
      expect(find.byKey(const ValueKey('pick_tile_evi_08')), findsOneWidget);
      expect(find.byKey(const ValueKey('pick_tile_evi_02')), findsNothing);
    });

    testWidgets('renders skeleton while loading', (tester) async {
      final completer = Completer<List<EvidenceItemWithUsage>>();
      final container = ProviderContainer(
        overrides: [
          storageItemsByTypeProvider(EvidenceType.scene).overrideWith(
            (ref) => Stream.fromFuture(completer.future),
          ),
        ],
      );

      await tester.pumpWidget(
        _buildPickSheetApp(onResult: (_) {}, container: container),
      );
      await tester.tap(find.text('Open Picker'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(SkeletonBox), findsWidgets);

      completer.complete(const []);
      await tester.pumpAndSettle();
    });

    testWidgets('renders empty state when no items of requested type exist',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          storageItemsByTypeProvider(EvidenceType.plate).overrideWith(
            (ref) => Stream.value(const []),
          ),
        ],
      );

      await tester.pumpWidget(
        _buildPickSheetApp(
          onResult: (_) {},
          initialType: EvidenceType.plate,
          container: container,
        ),
      );
      await tester.tap(find.text('Open Picker'));
      await tester.pumpAndSettle();

      expect(
        find.text('No matching photos found in My Storage.'),
        findsOneWidget,
      );
    });

    testWidgets('allows multi-selection and returns selected photo ids',
        (tester) async {
      List<String>? selectedResult;
      await tester.pumpWidget(
        _buildPickSheetApp(onResult: (ids) => selectedResult = ids),
      );
      await tester.tap(find.text('Open Picker'));
      await tester.pumpAndSettle();

      final gridTile = find.byKey(const ValueKey('pick_tile_evi_01'));
      await tester.tap(gridTile);
      await tester.pumpAndSettle();

      expect(find.text('Attach 1 photos'), findsOneWidget);

      await tester.tap(find.text('Attach 1 photos'));
      await tester.pumpAndSettle();

      expect(selectedResult, isNotNull);
      expect(selectedResult, ['evi_01']);
    });
  });
}
