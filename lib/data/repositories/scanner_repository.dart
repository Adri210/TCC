import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../core/config/api_config.dart';
import '../models/auth_session.dart';
import '../models/pallet_scan_result.dart';

class ScannerConnectionException implements Exception {
  const ScannerConnectionException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class ScannerRepository {
  String get apiBaseUrl;

  Future<PalletScanResult> analisar(
    Uint8List imageBytes, {
    String? operationId,
  });
}

class ApiScannerRepository implements ScannerRepository {
  ApiScannerRepository({required AuthSessionStore sessionStore})
    : _sessionStore = sessionStore;

  final AuthSessionStore _sessionStore;

  @override
  String get apiBaseUrl => ApiConfig.baseUrl;

  @override
  Future<PalletScanResult> analisar(
    Uint8List imageBytes, {
    String? operationId,
  }) async {
    try {
      final request =
          http.MultipartRequest('POST', ApiConfig.endpoint('/api/scan'))
            ..files.add(
              http.MultipartFile.fromBytes(
                'file',
                imageBytes,
                filename: 'scan_${DateTime.now().millisecondsSinceEpoch}.jpg',
              ),
            );
      final token = _sessionStore.current?.accessToken;
      if (token == null || token.isEmpty) {
        throw const ScannerConnectionException(
          'Sua sessão expirou. Entre novamente.',
        );
      }
      request.headers['Authorization'] = 'Bearer $token';
      if (operationId != null && operationId.isNotEmpty) {
        request.fields['operation_id'] = operationId;
      }

      final streamed = await request.send().timeout(
        const Duration(seconds: 90),
      );
      final response = await http.Response.fromStream(streamed);
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode != 200) {
        final detail = decoded is Map<String, dynamic>
            ? decoded['detail']
            : 'Falha ao analisar a imagem.';
        throw StateError(detail?.toString() ?? 'Falha ao analisar a imagem.');
      }
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Resposta inválida do servidor.');
      }

      return PalletScanResult.fromJson(decoded);
    } on http.ClientException catch (error) {
      throw ScannerConnectionException(error.message);
    }
  }
}
