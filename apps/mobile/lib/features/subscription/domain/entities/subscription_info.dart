enum SubscriptionStatus {
  none,
  active,
  grace,
  expired,
  suspended;

  static SubscriptionStatus fromString(String? val) {
    return switch (val?.toLowerCase().trim()) {
      'active' => SubscriptionStatus.active,
      'grace' => SubscriptionStatus.grace,
      'expired' => SubscriptionStatus.expired,
      'suspended' => SubscriptionStatus.suspended,
      _ => SubscriptionStatus.none,
    };
  }

  String toDbString() => name;
}

class SubscriptionInfo {
  SubscriptionInfo({
    required this.id,
    required this.planName,
    required this.status,
    this.planId = 'driver_pro',
    DateTime? validFrom,
    this.validUntil,
    this.graceUntil,
    this.source = 'script',
    this.features = const [
      'claims',
      'tow',
      'chat',
      'scene_capture',
    ],
    this.maxVehicles,
    this.companyName = 'AcciTrack Fleet & Insurance',
    DateTime? renewalDate,
  })  : validFrom = validFrom ?? renewalDate ?? DateTime.now(),
        _renewalDate = renewalDate;

  factory SubscriptionInfo.none() {
    return SubscriptionInfo(
      id: 'sub_none',
      planId: 'free',
      planName: 'No Subscription',
      status: SubscriptionStatus.none,
      validFrom: DateTime.now(),
      features: const [],
      companyName: 'Not enrolled',
    );
  }

  factory SubscriptionInfo.fromMap(
    String id,
    Map<String, dynamic>? data,
  ) {
    if (data == null || data.isEmpty) {
      return SubscriptionInfo.none();
    }

    final rawStatus = data['status'] as String?;
    final status = SubscriptionStatus.fromString(rawStatus);

    DateTime parseTimestamp(Object? val) {
      if (val == null) return DateTime.now();
      if (val is DateTime) return val;
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      final str = val.toString();
      final parsed = DateTime.tryParse(str);
      if (parsed != null) return parsed;
      return DateTime.now();
    }

    DateTime? parseOptionalTimestamp(Object? val) {
      if (val == null) return null;
      if (val is DateTime) return val;
      if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
      final str = val.toString();
      return DateTime.tryParse(str);
    }

    final entitlements = data['entitlements'] as Map<String, dynamic>?;
    final rawFeatures = entitlements?['features'] as List<dynamic>?;
    final featuresList = rawFeatures != null
        ? rawFeatures.map((e) => e.toString()).toList()
        : const ['claims', 'tow', 'chat', 'scene_capture'];

    final limits = entitlements?['limits'] as Map<String, dynamic>?;
    final maxVehicles = limits?['maxVehicles'] as int?;

    final planId = data['planId'] as String? ?? 'free';
    final planName = switch (planId) {
      'driver_pro' => 'AcciTrack Driver Pro',
      'fleet_premium' => 'AcciTrack Fleet Premium',
      'free' => 'Free Tier',
      _ => data['planName'] as String? ?? 'AcciTrack Driver Pro',
    };

    return SubscriptionInfo(
      id: id,
      planId: planId,
      planName: planName,
      status: status,
      validFrom: parseTimestamp(data['validFrom']),
      validUntil: parseOptionalTimestamp(data['validUntil']),
      graceUntil: parseOptionalTimestamp(data['graceUntil']),
      source: data['source'] as String? ?? 'script',
      features: featuresList,
      maxVehicles: maxVehicles,
      companyName: data['companyName'] as String? ??
          'AcciTrack Fleet & Insurance',
    );
  }

  final String id;
  final String planId;
  final String planName;
  final SubscriptionStatus status;
  final DateTime validFrom;
  final DateTime? validUntil;
  final DateTime? graceUntil;
  final String source;
  final List<String> features;
  final int? maxVehicles;
  final String companyName;
  final DateTime? _renewalDate;

  DateTime get renewalDate => _renewalDate ?? validUntil ?? DateTime.now();

  bool get isActiveOrGrace =>
      status == SubscriptionStatus.active || status == SubscriptionStatus.grace;

  bool hasFeature(String feature) {

    if (feature == 'emergency') return true;
    return features.contains(feature);
  }
}
