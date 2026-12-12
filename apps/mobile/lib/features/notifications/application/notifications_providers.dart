import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:mobile/features/notifications/domain/repositories/notifications_repository.dart';

final class NotificationsState extends Equatable {
  const NotificationsState({
    required this.items,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.nextCursor,
    this.lastFailure,
  });

  final List<AppNotification> items;
  final bool hasMore;
  final bool isLoadingMore;
  final Object? nextCursor;
  final Failure? lastFailure;

  NotificationsState copyWith({
    List<AppNotification>? items,
    bool? hasMore,
    bool? isLoadingMore,
    Object? nextCursor,
    Failure? lastFailure,
    bool clearFailure = false,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      nextCursor: nextCursor ?? this.nextCursor,
      lastFailure: clearFailure ? null : (lastFailure ?? this.lastFailure),
    );
  }

  @override
  List<Object?> get props => [
        items,
        hasMore,
        isLoadingMore,
        nextCursor,
        lastFailure,
      ];
}

final notificationsStreamProvider =
    StreamProvider<List<AppNotification>>((ref) {
  final repo = ref.watch(notificationsRepositoryProvider);
  return repo.watchNotifications().distinct(_listEquals);
});

bool _listEquals(List<AppNotification> a, List<AppNotification> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

class NotificationsNotifier extends AsyncNotifier<NotificationsState> {
  final List<AppNotification> _extraPages = <AppNotification>[];
  Object? _extraCursor;
  bool _extraHasMore = false;
  bool _initialCursorPrimed = false;

  @override
  FutureOr<NotificationsState> build() async {
    final live = await ref.watch(notificationsStreamProvider.future);
    if (!_initialCursorPrimed && live.length >= 25) {
      unawaited(_primeCursor());
    }
    return NotificationsState(
      items: _merge(live, _extraPages),
      hasMore: _extraHasMore || live.length >= 25,
      nextCursor: _extraCursor,
    );
  }

  Future<void> _primeCursor() async {
    if (_initialCursorPrimed) return;
    _initialCursorPrimed = true;
    final repo = ref.read(notificationsRepositoryProvider);
    final res = await ref.read(inFlightDeduperProvider).run(
          'notifs:page:0',
          repo.fetchPage,
        );
    if (res is Ok<NotificationsPage>) {
      _extraCursor = res.value.nextCursor;
      _extraHasMore = res.value.hasMore;
      final cur = state.valueOrNull;
      if (cur != null) {
        state = AsyncData(
          cur.copyWith(hasMore: _extraHasMore, nextCursor: _extraCursor),
        );
      }
    }
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.isLoadingMore || !current.hasMore) return;

    if (!_initialCursorPrimed) {
      await _primeCursor();
    }
    if (_extraCursor == null && !_extraHasMore) {
      state = AsyncData(current.copyWith(hasMore: false));
      return;
    }

    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearFailure: true),
    );
    final repo = ref.read(notificationsRepositoryProvider);
    final cursor = _extraCursor;
    final res = await ref.read(inFlightDeduperProvider).run(
          'notifs:page:${cursor.hashCode}',
          () => repo.fetchPage(cursor: cursor),
        );

    final latest = state.valueOrNull ?? current;
    switch (res) {
      case Ok(:final value):
        for (final item in value.items) {
          final idx = _extraPages.indexWhere((e) => e.id == item.id);
          if (idx >= 0) {
            _extraPages[idx] = item;
          } else {
            _extraPages.add(item);
          }
        }
        _extraCursor = value.nextCursor;
        _extraHasMore = value.hasMore;
        final live =
            ref.read(notificationsStreamProvider).valueOrNull ?? latest.items;
        state = AsyncData(
          latest.copyWith(
            items: _merge(live, _extraPages),
            hasMore: _extraHasMore,
            isLoadingMore: false,
            nextCursor: _extraCursor,
          ),
        );
      case Err(:final failure):
        state = AsyncData(
          latest.copyWith(isLoadingMore: false, lastFailure: failure),
        );
    }
  }

  Future<void> markAsRead(String id) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final target = current.items.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead) return;

    final previousItems = current.items;
    state = AsyncData(
      current.copyWith(
        clearFailure: true,
        items: [
          for (final n in current.items)
            if (n.id == id) n.copyWith(isRead: true) else n,
        ],
      ),
    );

    final res = await ref.read(notificationsRepositoryProvider).markAsRead(id);
    if (res is Err<void>) {
      final latest = state.valueOrNull;
      if (latest != null) {
        state = AsyncData(
          latest.copyWith(items: previousItems, lastFailure: res.failure),
        );
      }
    }
  }

  Future<void> markAllAsRead() async {
    final current = state.valueOrNull;
    if (current == null) return;
    final unreadIds = current.items
        .where((n) => !n.isRead)
        .map((n) => n.id)
        .toList(growable: false);
    if (unreadIds.isEmpty) return;

    final previousItems = current.items;
    state = AsyncData(
      current.copyWith(
        clearFailure: true,
        items: [
          for (final n in current.items) n.copyWith(isRead: true),
        ],
      ),
    );

    final res = await ref
        .read(notificationsRepositoryProvider)
        .markAllAsRead(unreadIds);
    if (res is Err<void>) {
      final latest = state.valueOrNull;
      if (latest != null) {
        state = AsyncData(
          latest.copyWith(items: previousItems, lastFailure: res.failure),
        );
      }
    }
  }

  Future<void> refresh() async {
    _extraPages.clear();
    _extraCursor = null;
    _extraHasMore = false;
    _initialCursorPrimed = false;
    ref.invalidate(notificationsStreamProvider);
  }

  static List<AppNotification> _merge(
    List<AppNotification> live,
    List<AppNotification> extra,
  ) {
    final byId = <String, AppNotification>{};
    for (final n in extra) {
      byId[n.id] = n;
    }
    for (final n in live) {
      byId[n.id] = n;
    }
    final merged = byId.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<AppNotification>.unmodifiable(merged);
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, NotificationsState>(
  NotificationsNotifier.new,
);

final unreadNotificationsCountProvider = Provider<int>((ref) {
  return ref.watch(
    notificationsProvider.select(
      (async) =>
          async.valueOrNull?.items.where((n) => !n.isRead).length ?? 0,
    ),
  );
});
