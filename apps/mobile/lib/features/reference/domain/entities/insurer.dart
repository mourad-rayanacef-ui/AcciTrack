import 'package:equatable/equatable.dart';

final class Insurer extends Equatable {
  const Insurer({
    required this.id,
    required this.name,
    this.supportPhone,
    this.declarationDeadlineDays = 7,
  });

  factory Insurer.fromJson(Map<String, dynamic> json) => Insurer(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        supportPhone: json['supportPhone'] as String?,
        declarationDeadlineDays:
            json['declarationDeadlineDays'] as int? ?? 7,
      );

  final String id;
  final String name;
  final String? supportPhone;
  final int declarationDeadlineDays;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'supportPhone': supportPhone,
        'declarationDeadlineDays': declarationDeadlineDays,
      };

  @override
  List<Object?> get props => [
        id,
        name,
        supportPhone,
        declarationDeadlineDays,
      ];
}
