import 'dart:async';
import 'package:mobile/features/subscription/domain/entities/subscription_info.dart';
import 'package:mobile/features/subscription/domain/repositories/subscription_repository.dart';

class FakeSubscriptionRepository implements SubscriptionRepository {
  FakeSubscriptionRepository({SubscriptionInfo? initial}) {
    _current = initial ??
        SubscriptionInfo(
          id: 'sub_001',
          planName: 'AcciTrack Driver Pro',
          status: SubscriptionStatus.active,
          companyName: 'SAA Assurances Enterprise Fleet',
          validFrom: DateTime.now().subtract(const Duration(days: 30)),
          validUntil: DateTime.now().add(const Duration(days: 142)),
        );
    _controller = StreamController<SubscriptionInfo>.broadcast(
      onListen: () => _controller.add(_current),
    );
  }

  late SubscriptionInfo _current;
  late final StreamController<SubscriptionInfo> _controller;

  void emit(SubscriptionInfo info) {
    _current = info;
    _controller.add(info);
  }

  void setStatus(SubscriptionStatus status) {
    _current = SubscriptionInfo(
      id: _current.id,
      planId: _current.planId,
      planName: _current.planName,
      status: status,
      validFrom: _current.validFrom,
      validUntil: _current.validUntil,
      graceUntil: _current.graceUntil,
      source: _current.source,
      features: _current.features,
      maxVehicles: _current.maxVehicles,
      companyName: _current.companyName,
    );
    _controller.add(_current);
  }

  @override
  Stream<SubscriptionInfo> watchSubscription(String uid) => _controller.stream;

  @override
  Future<SubscriptionInfo> getSubscription(String uid) async => _current;

  void dispose() {
    _controller.close();
  }
}
