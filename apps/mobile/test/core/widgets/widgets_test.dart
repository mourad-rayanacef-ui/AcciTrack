import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/locale_controller.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/core/widgets/design_gallery_screen.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/evidence_tile.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/plate_badge.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/core/widgets/stepper_timeline.dart';

Widget _wrap(Widget child, [Locale locale = const Locale('en')]) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('Design System Widgets', () {
    testWidgets('PlateBadge renders isolated plate number', (tester) async {
      await tester.pumpWidget(
        _wrap(const PlateBadge(plateNumber: '12345 116 16')),
      );
      expect(find.text('\u202A12345 116 16\u202C'), findsOneWidget);
    });

    testWidgets('StatusChip renders label and icon', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const StatusChip(
            label: 'Approved',
            type: StatusChipType.success,
            icon: Icons.check,
          ),
        ),
      );
      expect(find.text('Approved'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('AppButton handles tap and loading state', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          AppButton(
            label: 'Submit',
            onPressed: () => tapped = true,
          ),
        ),
      );

      await tester.tap(find.text('Submit'));
      expect(tapped, isTrue);

      await tester.pumpWidget(
        _wrap(
          const AppButton(
            label: 'Submit',
            isLoading: true,
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('AppTextField handles input and error', (tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        _wrap(
          AppTextField(
            label: 'Plate',
            hint: 'Enter plate',
            controller: controller,
            errorText: 'Invalid plate',
          ),
        ),
      );

      expect(find.text('Plate'), findsOneWidget);
      expect(find.text('Invalid plate'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '00123 116 16');
      expect(controller.text, '00123 116 16');
    });

    testWidgets('Skeletons render correctly', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: [
              SkeletonBox(width: 100, height: 20),
              SkeletonLine(width: 80),
              SkeletonCircle(radius: 16),
              SkeletonListTile(),
            ],
          ),
        ),
      );

      expect(find.byType(SkeletonBox), findsWidgets);
      expect(find.byType(SkeletonListTile), findsOneWidget);
    });

    testWidgets('OfflineBanner renders message', (tester) async {
      await tester.pumpWidget(
        _wrap(const OfflineBanner(message: 'No internet')),
      );
      expect(find.text('No internet'), findsOneWidget);
    });

    testWidgets(
      'StepperTimeline renders step count and progress',
      (tester) async {
        await tester.pumpWidget(
          _wrap(const StepperTimeline(totalSteps: 5, currentStep: 2)),
        );
        expect(find.text('3'), findsOneWidget);
        expect(find.byIcon(Icons.check), findsNWidgets(2));
      },
    );

    testWidgets(
      'EvidenceTile renders metadata and triggers tap',
      (tester) async {
        var tapped = false;
        await tester.pumpWidget(
          _wrap(
            EvidenceTile(
              title: 'Front Photo',
              subtitle: 'Slot 1',
              timestamp: '12:00:00',
              hasGps: true,
              isCaptured: true,
              onTap: () => tapped = true,
            ),
          ),
        );

        expect(find.text('Front Photo'), findsOneWidget);
        expect(find.text('GPS'), findsOneWidget);
        expect(find.text('12:00:00'), findsOneWidget);

        await tester.tap(find.text('Front Photo'));
        expect(tapped, isTrue);
      },
    );

    testWidgets('EmptyState and ErrorView render correctly', (tester) async {
      var retried = false;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              const EmptyState(title: 'Empty List'),
              ErrorView(
                message: 'Error message',
                onRetry: () => retried = true,
              ),
            ],
          ),
        ),
      );

      expect(find.text('Empty List'), findsOneWidget);
      expect(find.text('Error message'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);
    });

    testWidgets('DesignGalleryScreen renders in LTR and RTL', (tester) async {
      final container = ProviderContainer(
        overrides: [
          localeControllerProvider.overrideWith(
            (ref) => LocaleController(const Locale('ar')),
          ),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: DesignGalleryScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(DesignGalleryScreen), findsOneWidget);
      expect(find.text('معرض عناصر التصميم'), findsOneWidget);
    });
  });
}
