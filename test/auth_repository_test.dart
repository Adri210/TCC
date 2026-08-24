import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:palletsort/data/models/auth_session.dart';
import 'package:palletsort/data/repositories/auth_repository.dart';

void main() {
  test('informa que o codigo 2FA foi enviado por email', () async {
    final repository = AuthRepository(
      sessionStore: AuthSessionStore(),
      client: MockClient((request) async {
        expect(request.url.path, '/api/login');
        return http.Response(
          jsonEncode({
            'requires_2fa': true,
            'delivery_method': 'email',
            'delivery_destination': 'ad***************@gmail.com',
            'expires_in_seconds': 300,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final challenge = await repository.authenticate('ADM-001', 'Pallet@123');

    expect(challenge.requires2FA, isTrue);
    expect(challenge.deliveryMethod, 'email');
    expect(challenge.deliveryDestination, contains('@gmail.com'));
    expect(challenge.expiresInSeconds, 300);
    expect(challenge.debugCode, isNull);
  });
}
