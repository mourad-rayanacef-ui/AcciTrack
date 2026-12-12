import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/locale_controller.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';

void main() {
  group('Localisation & RTL', () {
    test('LocaleController handles locale switching and RTL detection', () {
      final controller = LocaleController();

      expect(controller.state, const Locale('fr'));
      expect(controller.isRtl, isFalse);

      controller.switchToArabic();
      expect(controller.state, const Locale('ar'));
      expect(controller.isRtl, isTrue);

      controller.switchToEnglish();
      expect(controller.state, const Locale('en'));
      expect(controller.isRtl, isFalse);
    });

    test('toLtrIsolate wraps strings in Unicode bidirectional markers', () {
      const plate = '12345 116 16';
      final isolated = plate.toLtrIsolate();

      expect(isolated.startsWith('\u202A'), isTrue);
      expect(isolated.endsWith('\u202C'), isTrue);
      expect(isolated, '\u202A12345 116 16\u202C');
    });

    testWidgets('AppLocalizations loads translations for all 3 locales',
        (tester) async {
      for (final locale in [
        const Locale('en'),
        const Locale('fr'),
        const Locale('ar'),
      ]) {
        late AppLocalizations l10n;

        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Builder(
              builder: (context) {
                l10n = AppLocalizations.of(context)!;
                return Text(l10n.appTitle);
              },
            ),
          ),
        );

        expect(l10n.appTitle, 'AcciTrack');
        expect(l10n.commonSave.isNotEmpty, isTrue);
        expect(l10n.commonCancel.isNotEmpty, isTrue);
        expect(l10n.roleDriver.isNotEmpty, isTrue);
        expect(l10n.errorNetwork.isNotEmpty, isTrue);
      }
    });

    testWidgets('AcciTrackApp reacts to locale changes and updates layout',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          localeControllerProvider.overrideWith(
            (ref) => LocaleController(const Locale('ar')),
          ),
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
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const AcciTrackApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Banner), findsOneWidget);
      expect(find.text('السائق'), findsOneWidget);
    });
  });
}
