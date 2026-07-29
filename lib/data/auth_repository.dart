import 'dart:convert';
import 'dart:io';

class AuthRepository {
  // Troque pelo IP do seu servidor Python ou localhost (10.0.2.2 para emulador Android)
  final String baseUrl = 'http://10.0.2.2:8000/api'; 

  Future<bool> authenticate(String idOperador, String password) async {
    final uri = Uri.parse('$baseUrl/login');
    final client = HttpClient();
    try {
      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.add(utf8.encode(jsonEncode({'id_operador': idOperador, 'senha': password})));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode == 200) {
        final data = jsonDecode(body);
        return data['requires_2fa'] ?? false;
      } else {
        throw Exception('Credenciais inválidas');
      }
    } finally {
      client.close();
    }
  }

  Future<String> verify2FA(String idOperador, String code) async {
    final uri = Uri.parse('$baseUrl/verify-2fa');
    final client = HttpClient();
    try {
      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.add(utf8.encode(jsonEncode({'id_operador': idOperador, 'codigo_2fa': code})));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode == 200) {
        final data = jsonDecode(body);
        return data['role']; // Retorna "admin" ou "operador"
      } else {
        throw Exception('Código 2FA inválido');
      }
    } finally {
      client.close();
    }
  }
}