import 'package:equatable/equatable.dart';
import 'package:mobile/core/prototype/prototype.dart';

final class AppNotification extends Equatable
    implements Prototype<AppNotification> {
  const AppNotification({
    required this.id,
    required this.type,
    required this.titleKey,
    required this.bodyKey,
    required this.createdAt,
    this.args = const {},
    this.deepLink,
    this.isRead = false,
  });

  final String id;
  final String type;
  final String titleKey;
  final String bodyKey;
  final Map<String, String> args;
  final String? deepLink;
  final bool isRead;
  final DateTime createdAt;

  @override
  AppNotification clone() => AppNotification(
        id: id,
        type: type,
        titleKey: titleKey,
        bodyKey: bodyKey,
        createdAt: createdAt,
        args: Map.unmodifiable(args),
        deepLink: deepLink,
        isRead: isRead,
      );

  AppNotification copyWith({
    String? id,
    String? type,
    String? titleKey,
    String? bodyKey,
    Map<String, String>? args,
    String? deepLink,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      titleKey: titleKey ?? this.titleKey,
      bodyKey: bodyKey ?? this.bodyKey,
      createdAt: createdAt ?? this.createdAt,
      args: args ?? this.args,
      deepLink: deepLink ?? this.deepLink,
      isRead: isRead ?? this.isRead,
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        titleKey,
        bodyKey,
        args,
        deepLink,
        isRead,
        createdAt,
      ];
}
