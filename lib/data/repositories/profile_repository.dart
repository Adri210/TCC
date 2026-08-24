import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/api_config.dart';
import '../models/auth_session.dart';
import '../models/user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> loadProfile();
  Future<UserProfile> updateProfile(UserProfile profile);
  Future<void> logout();
}

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository({
    required AuthSessionStore sessionStore,
    http.Client? client,
  }) : _sessionStore = sessionStore,
       _client = client ?? http.Client();

  final AuthSessionStore _sessionStore;
  final http.Client _client;

  @override
  Future<UserProfile> loadProfile() async {
    final response = await _client.get(
      ApiConfig.endpoint('/api/profile'),
      headers: _authenticatedHeaders,
    );
    return UserProfile.fromJson(_decodeResponse(response));
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final response = await _client.put(
      ApiConfig.endpoint('/api/profile'),
      headers: _authenticatedHeaders,
      body: jsonEncode(profile.toUpdateJson()),
    );
    return UserProfile.fromJson(_decodeResponse(response));
  }

  @override
  Future<void> logout() async {
    final response = await _client.post(
      ApiConfig.endpoint('/api/logout'),
      headers: _authenticatedHeaders,
    );
    _decodeResponse(response);
    _sessionStore.clear();
  }

  Map<String, String> get _authenticatedHeaders {
    final token = _sessionStore.current?.accessToken;
    if (token == null || token.isEmpty) {
      throw const ProfileRepositoryException(
        'Sua sessão expirou. Entre novamente para acessar o perfil.',
      );
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    Map<String, dynamic>? data;
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) data = decoded;
    } on FormatException {
      data = null;
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data != null) {
      return data;
    }
    throw ProfileRepositoryException(
      data?['detail']?.toString() ?? 'Não foi possível acessar o perfil.',
    );
  }
}

class ProfileRepositoryException implements Exception {
  const ProfileRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
