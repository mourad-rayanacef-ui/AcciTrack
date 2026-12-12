import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:mobile/features/notifications/domain/repositories/notifications_repository.dart';

final class FirebaseNotificationsRepository implements NotificationsRepository {
  FirebaseNotificationsRepository({
    required String uid,
    FirebaseFirestore? firestore,
    Clock clock = const SystemClock(),
  })  : _uid = uid,
        _firestore = firestore,
        _clock = clock;

  final String _uid;
  final FirebaseFirestore? _firestore;
  final Clock _clock;

  CollectionReference<Map<String, dynamic>>? get _collection {
    final fs = _firestore;
    if (fs == null || _uid.trim().isEmpty) return null;
    return fs.collection('users').doc(_uid).collection('notifications');
  }

  @override
  Future<Result<List<AppNotification>>> getNotifications() async {
    final res = await fetchPage();
    return res.map((p) => p.items);
  }

  @override
  Stream<List<AppNotification>> watchNotifications({int limit = 25}) {
    final col = _collection;
    if (col == null) {
      return Stream.value(const <AppNotification>[]);
    }
    return col
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => _fromDoc(d.id, d.data()))
              .toList(growable: false),
        )
        .transform(
          StreamTransformer<List<AppNotification>,
              List<AppNotification>>.fromHandlers(
            handleData: (data, sink) => sink.add(data),
            handleError: (_, __, sink) => sink.add(const <AppNotification>[]),
          ),
        );
  }

  @override
  Future<Result<NotificationsPage>> fetchPage({
    Object? cursor,
    int limit = 25,
  }) async {
    final col = _collection;
    if (col == null) {
      return const Ok(NotificationsPage(items: [], hasMore: false));
    }
    try {
      var query = col.orderBy('createdAt', descending: true).limit(limit);
      if (cursor is DocumentSnapshot<Map<String, dynamic>>) {
        query = query.startAfterDocument(cursor);
      }
      final snap = await query.get();
      final items = snap.docs
          .map((d) => _fromDoc(d.id, d.data()))
          .toList(growable: false);
      return Ok(
        NotificationsPage(
          items: items,
          hasMore: snap.docs.length >= limit,
          nextCursor: snap.docs.isNotEmpty ? snap.docs.last : null,
        ),
      );
    } on FirebaseException catch (e) {
      return Err(_mapException(e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> markAsRead(String id) async {
    final col = _collection;
    if (col == null) return const Ok(null);
    try {

      await col.doc(id).update(<String, Object?>{
        'readAt': FieldValue.serverTimestamp(),
      });
      return const Ok(null);
    } on FirebaseException catch (e) {
      return Err(_mapException(e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> markAllAsRead(List<String> ids) async {
    final col = _collection;
    final fs = _firestore;
    if (col == null || fs == null || ids.isEmpty) return const Ok(null);
    try {
      const batchSize = 400;
      for (var i = 0; i < ids.length; i += batchSize) {
        final end = (i + batchSize).clamp(0, ids.length);
        final batch = fs.batch();
        for (final id in ids.sublist(i, end)) {
          batch.update(col.doc(id), <String, Object?>{
            'readAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }
      return const Ok(null);
    } on FirebaseException catch (e) {
      return Err(_mapException(e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<int>> getUnreadCount() async {
    final col = _collection;
    if (col == null) return const Ok(0);
    try {
      final snap =
          await col.orderBy('createdAt', descending: true).limit(20).get();
      var unread = 0;
      for (final doc in snap.docs) {
        if (doc.data()['readAt'] == null) {
          unread += 1;
        }
      }
      return Ok(unread);
    } on FirebaseException catch (e) {
      return Err(_mapException(e));
    } catch (e) {
      return Err(UnknownFailure(cause: e));
    }
  }

  AppNotification _fromDoc(String id, Map<String, dynamic> data) {
    final rawArgs = data['args'];
    final args = <String, String>{};
    if (rawArgs is Map) {
      for (final entry in rawArgs.entries) {
        args[entry.key.toString()] = entry.value?.toString() ?? '';
      }
    }

    final rawCreated = data['createdAt'];
    final createdAt = switch (rawCreated) {
      Timestamp() => rawCreated.toDate(),
      DateTime() => rawCreated,
      String() => DateTime.tryParse(rawCreated) ?? _clock.now(),
      _ => _clock.now(),
    };

    return AppNotification(
      id: id,
      type: data['type']?.toString() ?? 'status_changed',
      titleKey: data['titleKey']?.toString() ?? '',
      bodyKey: data['bodyKey']?.toString() ?? '',
      args: Map.unmodifiable(args),
      deepLink: data['deepLink']?.toString(),
      isRead: data['readAt'] != null,
      createdAt: createdAt,
    );
  }

  Failure _mapException(FirebaseException e) {
    return switch (e.code) {
      'permission-denied' => const PermissionFailure(),
      'unauthenticated' => const UnauthenticatedFailure(),
      'not-found' => const NotFoundFailure(),
      'unavailable' => NetworkFailure(cause: e),
      _ => UnknownFailure(message: e.message, cause: e),
    };
  }
}
