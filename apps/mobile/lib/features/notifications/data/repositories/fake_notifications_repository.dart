import 'dart:async';

import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:mobile/features/notifications/domain/repositories/notifications_repository.dart';

final class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository(this._seedData) {
    for (final key in _seedData.notificationRegistry.keys) {
      _items.add(_seedData.notificationRegistry.spawn(key));
    }
    _items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  final SeedData _seedData;
  final List<AppNotification> _items = [];
  final StreamController<List<AppNotification>> _ctrl =
      StreamController<List<AppNotification>>.broadcast();

  void _emit() {
    if (!_ctrl.isClosed) {
      _ctrl.add(List.unmodifiable(_items));
    }
  }

  @override
  Future<Result<List<AppNotification>>> getNotifications() async {
    return Ok(List.unmodifiable(_items));
  }

  @override
  Stream<List<AppNotification>> watchNotifications({int limit = 25}) async* {
    yield List.unmodifiable(_items.take(limit));
    yield* _ctrl.stream.map((list) => List.unmodifiable(list.take(limit)));
  }

  @override
  Future<Result<NotificationsPage>> fetchPage({
    Object? cursor,
    int limit = 25,
  }) async {
    final start = cursor is int ? cursor : 0;
    if (start >= _items.length) {
      return const Ok(NotificationsPage(items: [], hasMore: false));
    }
    final end = (start + limit).clamp(0, _items.length);
    return Ok(
      NotificationsPage(
        items: List.unmodifiable(_items.sublist(start, end)),
        hasMore: end < _items.length,
        nextCursor: end < _items.length ? end : null,
      ),
    );
  }

  @override
  Future<Result<void>> markAsRead(String id) async {
    final index = _items.indexWhere((n) => n.id == id);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(isRead: true);
      _emit();
      return const Ok(null);
    }
    return const Err(NotFoundFailure());
  }

  @override
  Future<Result<void>> markAllAsRead(List<String> ids) async {
    final set = ids.toSet();
    for (var i = 0; i < _items.length; i++) {
      if (set.isEmpty || set.contains(_items[i].id)) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    }
    _emit();
    return const Ok(null);
  }

  @override
  Future<Result<int>> getUnreadCount() async {
    final count = _items.where((n) => !n.isRead).length;
    return Ok(count);
  }
}
