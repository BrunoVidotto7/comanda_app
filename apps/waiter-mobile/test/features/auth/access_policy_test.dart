import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/auth/domain/access_policy.dart';
import 'package:waiter_mobile/features/auth/domain/user_session.dart';

UserSession _session(UserRole role) => UserSession(
  userId: '1',
  displayName: 'Pessoa',
  restaurantId: 'r',
  restaurantName: 'R',
  role: role,
);

void main() {
  for (final role in UserRole.values) {
    test('na V1, $role pode fechar comanda', () {
      expect(canPerform(_session(role), AppAction.closeCheck), isTrue);
    });
  }
}
