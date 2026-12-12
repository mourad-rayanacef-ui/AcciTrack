import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/features/notifications/data/repositories/fake_notifications_repository.dart';

void main() {
  group('FakeNotificationsRepository', () {
    late SeedData seedData;
    late FakeNotificationsRepository repo;

    setUp(() {
      seedData = SeedData();
      repo = FakeNotificationsRepository(seedData);
    });

    test('getNotifications returns seeded notifications', () async {
      final res = await repo.getNotifications();
      expect(res.isOk, isTrue);
      final notifs = res.valueOrNull!;
      expect(notifs.length, 6);
    });

    test('getUnreadCount returns correct unread count', () async {
      final res = await repo.getUnreadCount();
      expect(res.isOk, isTrue);
      expect(res.valueOrNull, 3);
    });

    test('markAsRead marks notification as read', () async {
      await repo.markAsRead('notif_01');
      final unread = (await repo.getUnreadCount()).valueOrNull!;
      expect(unread, 2);
    });
  });
}
