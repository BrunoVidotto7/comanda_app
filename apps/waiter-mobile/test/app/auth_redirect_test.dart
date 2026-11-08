import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/app/auth_redirect.dart';

void main() {
  test('sem sessão, qualquer tela leva ao login', () {
    expect(authRedirect(isSignedIn: false, location: '/mesa'), '/login');
  });

  test('sem sessão, o login permanece', () {
    expect(authRedirect(isSignedIn: false, location: '/login'), isNull);
  });

  test('com sessão, o login leva à tela principal', () {
    expect(authRedirect(isSignedIn: true, location: '/login'), '/mesa');
  });

  test('com sessão, as demais telas permanecem', () {
    expect(authRedirect(isSignedIn: true, location: '/mesa/12'), isNull);
  });
}
