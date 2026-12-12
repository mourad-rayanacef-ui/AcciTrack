class UserProfile {
  const UserProfile({
    required this.name,
    required this.phone,
    required this.wilaya,
    required this.licenceNumber,
  });

  final String name;
  final String phone;
  final String wilaya;
  final String licenceNumber;

  UserProfile copyWith({
    String? name,
    String? phone,
    String? wilaya,
    String? licenceNumber,
  }) {
    return UserProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      wilaya: wilaya ?? this.wilaya,
      licenceNumber: licenceNumber ?? this.licenceNumber,
    );
  }
}
