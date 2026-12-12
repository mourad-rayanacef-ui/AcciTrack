import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:mobile/features/notifications/presentation/screens/dr15_notifications_screen.dart';

class _PaginatedNotifsRepo implements NotificationsRepository {
  _PaginatedNotifsRepo(this.all, {this.failMarkRead = false});

  final List<AppNotification> all;
  bool failMarkRead;
  final List<int> requestedCursors = [];
  final StreamController<List<AppNotification>> _ctrl =
      StreamController<List<AppNotification>>.broadcast();

  @override
  Future<Result<List<AppNotification>>> getNotifications() async => Ok(all);

  @override
  Stream<List<AppNotification>> watchNotifications({int limit = 25}) async* {
    yield all.take(limit).toList(growable: false);
    yield* _ctrl.stream;
  }

  @override
  Future<Result<NotificationsPage>> fetchPage({
    Object? cursor,
    int limit = 25,
  }) async {
    final start = cursor is int ? cursor : 0;
    requestedCursors.add(start);
    if (start >= all.length) {
      return const Ok(NotificationsPage(items: [], hasMore: false));
    }
    final end = (start + limit).clamp(0, all.length);
    return Ok(
      NotificationsPage(
        items: all.sublist(start, end),
        hasMore: end < all.length,
        nextCursor: end < all.length ? end : null,
      ),
    );
  }

  @override
  Future<Result<void>> markAsRead(String id) async {
    if (failMarkRead) {
      return const Err(NetworkFailure());
    }
    final idx = all.indexWhere((n) => n.id == id);
    if (idx >= 0) {
      all[idx] = all[idx].copyWith(isRead: true);
      _ctrl.add(all.take(25).toList(growable: false));
    }
    return const Ok(null);
  }

  @override
  Future<Result<void>> markAllAsRead(List<String> ids) async {
    if (failMarkRead) {
      return const Err(NetworkFailure());
    }
    for (var i = 0; i < all.length; i++) {
      all[i] = all[i].copyWith(isRead: true);
    }
    _ctrl.add(all.take(25).toList(growable: false));
    return const Ok(null);
  }

  @override
  Future<Result<int>> getUnreadCount() async =>
      Ok(all.where((n) => !n.isRead).length);
}

List<AppNotification> _generateNotifs(int count) {
  final base = DateTime.utc(2026, 12, 6, 12);
  return [
    for (var i = 0; i < count; i++)
      AppNotification(
        id: 'notif_$i',
        type: 'status_changed',
        titleKey: 'Claim update #$i',
        bodyKey: 'Status changed for ACC-$i',
        createdAt: base.subtract(Duration(minutes: i)),
      ),
  ];
}

void main() {
  group('DR-15 Notifications Pagination, Optimistic Read & States (S7.5)', () {
    testWidgets(
      'virtualises & paginates at 25, optimistically marks read and rolls '
      'back on failure',
      (tester) async {
        final items = _generateNotifs(40);
        final repo = _PaginatedNotifsRepo(items, failMarkRead: true);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              notificationsRepositoryProvider.overrideWithValue(repo),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('en'),
              home: Dr15NotificationsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('dr15_unread_dot_notif_0')),
          findsOneWidget,
        );

        // Tap Mark all read -> fails on server -> rolls back unread dot!
        await tester.tap(find.text('Mark all read'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('dr15_unread_dot_notif_0')),
          findsOneWidget,
        );
        expect(
          find.text('Could not update notification status'),
          findsOneWidget,
        );

        // Now allow success and scroll to trigger cursor page 25.
        repo.failMarkRead = false;
        await tester.scrollUntilVisible(
          find.text('Claim update #24'),
          300,
        );
        await tester.pumpAndSettle();
        expect(repo.requestedCursors, contains(25));
      },
    );

    testWidgets('shows empty state when no notifications exist',
        (tester) async {
      final repo = _PaginatedNotifsRepo([]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationsRepositoryProvider.overrideWithValue(repo),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('en'),
            home: Dr15NotificationsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No notifications yet'), findsOneWidget);
    });
  });
}
