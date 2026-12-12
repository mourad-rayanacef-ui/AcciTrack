import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/shared/domain/user_role.dart';

final currentRoleProvider =
    StateNotifierProvider<RoleController, UserRole>((ref) {
  return RoleController();
});

class RoleController extends StateNotifier<UserRole> {

  RoleController([super.initialRole = UserRole.driver]);

  void switchRole(UserRole newRole) {
    if (state == newRole) return;
    state = newRole;
  }
}
