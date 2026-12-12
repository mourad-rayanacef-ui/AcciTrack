import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';

final class Wilaya extends Equatable {
  const Wilaya({
    required this.code,
    required this.name,
    required this.nameAr,
  });

  factory Wilaya.fromJson(Map<String, dynamic> json) {
    return Wilaya(
      code: json['code'] as String,
      name: json['name'] as String,
      nameAr: json['name_ar'] as String,
    );
  }

  final String code;
  final String name;
  final String nameAr;

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'name_ar': nameAr,
      };

  @override
  List<Object?> get props => [code, name, nameAr];

  static Future<List<Wilaya>> loadFromAsset([AssetBundle? bundle]) async {
    final assetBundle = bundle ?? rootBundle;
    final jsonString =
        await assetBundle.loadString('assets/data/wilayas.json');
    final decoded = jsonDecode(jsonString) as List<dynamic>;
    return decoded
        .map((e) => Wilaya.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
