import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/auth/data/mock_auth_repository.dart';
import 'package:waiter_mobile/features/auth/domain/auth_repository.dart';

void main() {
  final repository = MockAuthRepository(delay: Duration.zero);

  test('entra com o usuário de demonstração e traz o restaurante', () async {
    final session = await repository.signIn(
      username: 'garcom',
      password: '1234',
    );

    expect(session.restaurantId, 'chill-burger');
    expect(session.restaurantName, 'Chill Burger');
  });

  test('cada usuário pertence ao próprio restaurante', () async {
    final session = await repository.signIn(
      username: 'garcom.praca',
      password: '1234',
    );

    expect(session.restaurantId, 'bar-da-praca');
  });

  test('ignora espaços digitados em volta do usuário', () async {
    final session = await repository.signIn(
      username: ' garcom ',
      password: '1234',
    );

    expect(session.restaurantId, 'chill-burger');
  });

  test('recusa senha incorreta', () {
    expect(
      repository.signIn(username: 'garcom', password: 'errada'),
      throwsA(isA<InvalidCredentialsException>()),
    );
  });

  test('recusa usuário inexistente', () {
    expect(
      repository.signIn(username: 'ninguem', password: '1234'),
      throwsA(isA<InvalidCredentialsException>()),
    );
  });
}
