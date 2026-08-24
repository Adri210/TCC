import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/api_config.dart';
import '../models/auth_session.dart';

class AuthChallenge {
  const AuthChallenge({
    required this.requires2FA,
    this.debugCode,
    this.deliveryMethod,
    this.deliveryDestination,
    this.expiresInSeconds = 300,
  });

  final bool requires2FA;
  final String? debugCode;
  final String? deliveryMethod;
  final String? deliveryDestination;
  final int expiresInSeconds;
}

class AuthRepository {
  AuthRepository({AuthSessionStore? sessionStore, http.Client? client})
    : sessionStore = sessionStore ?? AuthSessionStore(),
      _client = client ?? http.Client();

  final AuthSessionStore sessionStore;
  final http.Client _client;

  Future<AuthChallenge> authenticate(String idOperador, String password) async {
    final response = await _client.post(
      ApiConfig.endpoint('/api/login'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'id_operador': idOperador, 'senha': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return AuthChallenge(
        requires2FA: data['requires_2fa'] as bool? ?? false,
        debugCode: data['debug_code'] as String?,
        deliveryMethod: data['delivery_method'] as String?,
        deliveryDestination: data['delivery_destination'] as String?,
        expiresInSeconds: (data['expires_in_seconds'] as num?)?.toInt() ?? 300,
      );
    }
    throw Exception(_errorMessage(response, 'Credenciais inválidas'));
  }

  Future<AuthSession> verify2FA(String idOperador, String code) async {
    final response = await _client.post(
      ApiConfig.endpoint('/api/verify-2fa'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'id_operador': idOperador, 'codigo_2fa': code}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final session = AuthSession(
        operatorId: idOperador,
        role: data['role'] as String,
        accessToken: data['token'] as String,
      );
      sessionStore.save(session);
      return session;
    }
    throw Exception(_errorMessage(response, 'Código 2FA inválido'));
  }

  String _errorMessage(http.Response response, String fallback) {
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is Map<String, dynamic> && data['detail'] != null) {
        return data['detail'].toString();
      }
    } on FormatException {
      // Mantém a mensagem amigável quando a API não retorna JSON.
    }
    return fallback;
  }
}
