import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/widgets/pp08_offline_sheet.dart';
import 'package:mobile/features/home/application/emergency_providers.dart';

Widget _buildSheetTestApp({
  required Widget child,
  EmergencyConfig? config,
  CallLauncher? onCall,
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: [
      if (config != null) emergencyConfigProvider.overrideWithValue(config),
      if (onCall != null) callLauncherProvider.overrideWithValue(onCall),
    ],
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => child,
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('PP-08 Offline Notice Sheet', () {
    testWidgets('renders title, emergency numbers, and OK button',
        (tester) async {
      await tester.pumpWidget(
        _buildSheetTestApp(child: const Pp08OfflineSheet()),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('No connection'), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
      expect(find.text('17'), findsOneWidget);
      expect(find.text('1055'), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
      expect(find.text('115'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('tapping emergency number invokes call launcher',
        (tester) async {
      String? dialed;
      await tester.pumpWidget(
        _buildSheetTestApp(
          child: const Pp08OfflineSheet(),
          onCall: (number) => dialed = number,
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('17'));
      expect(dialed, '17');

      await tester.tap(find.text('1055'));
      expect(dialed, '1055');
    });

    testWidgets('tapping OK dismisses sheet', (tester) async {
      await tester.pumpWidget(
        _buildSheetTestApp(child: const Pp08OfflineSheet()),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('No connection'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text('No connection'), findsNothing);
    });
  });
}
