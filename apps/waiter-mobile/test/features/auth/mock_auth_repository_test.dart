import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/auth/data/mock_auth_repository.dart';
import 'package:waiter_mobile/features/auth/domain/auth_repository.dart';

void main() {
  final repository = MockAuthRepository(delay: Duration.zero);

  test('signs in with the demo user and brings the restaurant', () async {
    final session = await repository.signIn(
      username: 'garcom',
      password: '1234',
    );

    expect(session.restaurantId, 'chill-burger');
    expect(session.restaurantName, 'Chill Burger');
  });

  test('each user belongs to their own restaurant', () async {
    final session = await repository.signIn(
      username: 'garcom.praca',
      password: '1234',
    );

    expect(session.restaurantId, 'bar-da-praca');
  });

  test('ignores spaces typed around the username', () async {
    final session = await repository.signIn(
      username: ' garcom ',
      password: '1234',
    );

    expect(session.restaurantId, 'chill-burger');
  });

  test('rejects a wrong password', () {
    expect(
      repository.signIn(username: 'garcom', password: 'errada'),
      throwsA(isA<InvalidCredentialsException>()),
    );
  });

  test('rejects a nonexistent user', () {
    expect(
      repository.signIn(username: 'ninguem', password: '1234'),
      throwsA(isA<InvalidCredentialsException>()),
    );
  });
}
