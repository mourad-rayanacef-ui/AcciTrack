import 'package:equatable/equatable.dart';

final class Plan extends Equatable {
  const Plan({
    required this.id,
    required this.name,
    required this.tier,
    required this.features,
    this.limits = const {},
    this.pricesDzd = const {},
    this.active = true,
  });

  factory Plan.fromJson(Map<String, dynamic> json) => Plan(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        tier: json['tier'] as String? ?? '',
        features: (json['features'] as List?)?.cast<String>() ?? const [],
        limits: (json['limits'] as Map?)?.cast<String, dynamic>() ?? const {},
        pricesDzd:
            (json['pricesDzd'] as Map?)?.cast<String, dynamic>() ?? const {},
        active: json['active'] as bool? ?? true,
      );

  final String id;
  final String name;
  final String tier;
  final List<String> features;
  final Map<String, dynamic> limits;
  final Map<String, dynamic> pricesDzd;
  final bool active;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'tier': tier,
        'features': features,
        'limits': limits,
        'pricesDzd': pricesDzd,
        'active': active,
      };

  @override
  List<Object?> get props => [
        id,
        name,
        tier,
        features,
        limits,
        pricesDzd,
        active,
      ];
}
