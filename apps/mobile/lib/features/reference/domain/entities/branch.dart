import 'package:equatable/equatable.dart';

final class Branch extends Equatable {
  const Branch({
    required this.id,
    required this.insurerId,
    required this.name,
    this.address,
    this.wilayaCode,
    this.lat,
    this.lng,
    this.phone,
    this.hoursText,
  });

  factory Branch.fromJson(Map<String, dynamic> json) => Branch(
        id: json['id'] as String? ?? '',
        insurerId: json['insurerId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        address: json['address'] as String?,
        wilayaCode: json['wilayaCode'] as int?,
        lat: (json['lat'] as num?)?.toDouble(),
        lng: (json['lng'] as num?)?.toDouble(),
        phone: json['phone'] as String?,
        hoursText: json['hoursText'] as String?,
      );

  final String id;
  final String insurerId;
  final String name;
  final String? address;
  final int? wilayaCode;
  final double? lat;
  final double? lng;
  final String? phone;
  final String? hoursText;

  Map<String, dynamic> toJson() => {
        'id': id,
        'insurerId': insurerId,
        'name': name,
        'address': address,
        'wilayaCode': wilayaCode,
        'lat': lat,
        'lng': lng,
        'phone': phone,
        'hoursText': hoursText,
      };

  @override
  List<Object?> get props => [
        id,
        insurerId,
        name,
        address,
        wilayaCode,
        lat,
        lng,
        phone,
        hoursText,
      ];
}
