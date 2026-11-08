import '../domain/user_session.dart';

class MockUser {
  const MockUser({required this.password, required this.session});

  final String password;
  final UserSession session;
}

/// Contas de demonstração, uma por restaurante, para comprovar o isolamento.
const Map<String, MockUser> mockUsers = {
  'garcom': MockUser(
    password: '1234',
    session: UserSession(
      userId: 'demo-1',
      displayName: 'Garçom de demonstração',
      restaurantId: 'chill-burger',
      restaurantName: 'Chill Burger',
    ),
  ),
  'garcom.praca': MockUser(
    password: '1234',
    session: UserSession(
      userId: 'demo-2',
      displayName: 'Garçom de demonstração',
      restaurantId: 'bar-da-praca',
      restaurantName: 'Bar da Praça',
    ),
  ),
};

const String mockLoginHint = 'Demonstração: usuário garcom, senha 1234';
