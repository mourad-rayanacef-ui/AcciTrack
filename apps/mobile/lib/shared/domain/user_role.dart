enum UserRole {
  driver('driver'),
  adjuster('adjuster'),
  towDriver('tow_driver'),
  admin('admin'),
  platformAdmin('platform_admin');

  const UserRole(this.serialized);
  final String serialized;

  static UserRole fromString(String value) {
    return switch (value) {
      'driver' => UserRole.driver,
      'adjuster' => UserRole.adjuster,
      'tow_driver' => UserRole.towDriver,
      'admin' => UserRole.admin,
      'platform_admin' => UserRole.platformAdmin,
      _ => UserRole.driver,
    };
  }
}
