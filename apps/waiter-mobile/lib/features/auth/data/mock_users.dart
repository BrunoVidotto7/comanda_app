import '../domain/user_session.dart';

class MockUser {
  const MockUser({required this.password, required this.session});

  final String password;
  final UserSession session;
}

/// Contas de demonstração: garçom e caixa em um restaurante, e um garçom em
/// outro para comprovar o isolamento.
const Map<String, MockUser> mockUsers = {
  'garcom': MockUser(
    password: '1234',
    session: UserSession(
      userId: 'demo-1',
      displayName: 'Garçom de demonstração',
      restaurantId: 'chill-burger',
      restaurantName: 'Chill Burger',
      role: UserRole.waiter,
    ),
  ),
  'caixa': MockUser(
    password: '1234',
    session: UserSession(
      userId: 'demo-3',
      displayName: 'Caixa de demonstração',
      restaurantId: 'chill-burger',
      restaurantName: 'Chill Burger',
      role: UserRole.cashier,
    ),
  ),
  'garcom.praca': MockUser(
    password: '1234',
    session: UserSession(
      userId: 'demo-2',
      displayName: 'Garçom de demonstração',
      restaurantId: 'bar-da-praca',
      restaurantName: 'Bar da Praça',
      role: UserRole.waiter,
    ),
  ),
};

const String mockLoginHint =
    'Demonstração: usuário garcom ou caixa, senha 1234';
