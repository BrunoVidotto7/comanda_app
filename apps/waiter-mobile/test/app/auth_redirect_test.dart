import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/app/auth_redirect.dart';

void main() {
  test('without a session, any screen leads to login', () {
    expect(authRedirect(isSignedIn: false, location: '/mesa'), '/login');
  });

  test('without a session, login stays', () {
    expect(authRedirect(isSignedIn: false, location: '/login'), isNull);
  });

  test('with a session, login leads to the home screen', () {
    expect(authRedirect(isSignedIn: true, location: '/login'), '/mesa');
  });

  test('with a session, the other screens stay', () {
    expect(authRedirect(isSignedIn: true, location: '/mesa/12'), isNull);
  });
}
