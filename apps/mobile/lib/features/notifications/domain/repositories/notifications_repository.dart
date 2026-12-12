import 'package:equatable/equatable.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/notifications/domain/entities/app_notification.dart';

final class NotificationsPage extends Equatable {
  const NotificationsPage({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  final List<AppNotification> items;
  final bool hasMore;
  final Object? nextCursor;

  @override
  List<Object?> get props => [items, hasMore, nextCursor];
}

abstract interface class NotificationsRepository {
  Future<Result<List<AppNotification>>> getNotifications();

  Stream<List<AppNotification>> watchNotifications({int limit = 25});

  Future<Result<NotificationsPage>> fetchPage({
    Object? cursor,
    int limit = 25,
  });

  Future<Result<void>> markAsRead(String id);

  Future<Result<void>> markAllAsRead(List<String> ids);

  Future<Result<int>> getUnreadCount();
}
