import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/api_config.dart';
import '../mock/mock_data.dart';
import '../models/auth_session.dart';
import '../models/centro_distribuicao.dart';
import '../models/dashboard_snapshot.dart';
import '../models/operacao.dart';
import '../models/operador.dart';
import '../models/status_operacao.dart';

abstract interface class PalletRepository {
  List<Operador> get operadores;
  List<CentroDistribuicao> get centrosDistribuicao;
  List<Operacao> get operacoes;

  Future<List<Operador>> loadOperators();
  Future<Operador> addOperator(Operador operador);
  Future<Operador> updateOperator(Operador operador);
  Future<void> deleteOperator(String id);

  Future<List<CentroDistribuicao>> loadDistributionCenters();
  Future<CentroDistribuicao> addDistributionCenter(CentroDistribuicao centro);
  Future<CentroDistribuicao> updateDistributionCenter(
    CentroDistribuicao centro,
  );
  Future<void> deleteDistributionCenter(String id);

  Future<List<Operacao>> loadOperations();
  Future<Operacao?> loadOperation(String id);
  Future<Operacao> createOperation({
    required String distributionCenterId,
    required int priority,
    required bool notifyOperator,
  });
  Future<DashboardSnapshot> loadDashboard(String scope);
}

class ApiPalletRepository implements PalletRepository {
  ApiPalletRepository({
    required AuthSessionStore sessionStore,
    http.Client? client,
  }) : _sessionStore = sessionStore,
       _client = client ?? http.Client();

  final AuthSessionStore _sessionStore;
  final http.Client _client;
  final List<Operador> _operators = [];
  final List<CentroDistribuicao> _centers = [];
  final List<Operacao> _operations = [];

  @override
  List<Operador> get operadores => List.unmodifiable(_operators);

  @override
  List<CentroDistribuicao> get centrosDistribuicao =>
      List.unmodifiable(_centers);

  @override
  List<Operacao> get operacoes => List.unmodifiable(_operations);

  @override
  Future<List<Operador>> loadOperators() async {
    final data = await _getList('/api/operators');
    _operators
      ..clear()
      ..addAll(data.map(Operador.fromJson));
    return operadores;
  }

  @override
  Future<Operador> addOperator(Operador operador) async {
    final data = await _send('POST', '/api/operators', operador.toJson());
    final created = Operador.fromJson(data);
    _operators.add(created);
    return created;
  }

  @override
  Future<Operador> updateOperator(Operador operador) async {
    final data = await _send(
      'PUT',
      '/api/operators/${operador.id}',
      operador.toJson(),
    );
    final updated = Operador.fromJson(data);
    final index = _operators.indexWhere((item) => item.id == updated.id);
    if (index >= 0) _operators[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteOperator(String id) async {
    await _delete('/api/operators/$id');
    _operators.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<CentroDistribuicao>> loadDistributionCenters() async {
    final data = await _getList('/api/distribution-centers');
    _centers
      ..clear()
      ..addAll(data.map(CentroDistribuicao.fromJson));
    return centrosDistribuicao;
  }

  @override
  Future<CentroDistribuicao> addDistributionCenter(
    CentroDistribuicao centro,
  ) async {
    final data = await _send(
      'POST',
      '/api/distribution-centers',
      centro.toJson(),
    );
    final created = CentroDistribuicao.fromJson(data);
    _centers.add(created);
    return created;
  }

  @override
  Future<CentroDistribuicao> updateDistributionCenter(
    CentroDistribuicao centro,
  ) async {
    final data = await _send(
      'PUT',
      '/api/distribution-centers/${centro.id}',
      centro.toJson(),
    );
    final updated = CentroDistribuicao.fromJson(data);
    final index = _centers.indexWhere((item) => item.id == updated.id);
    if (index >= 0) _centers[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteDistributionCenter(String id) async {
    await _delete('/api/distribution-centers/$id');
    _centers.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<Operacao>> loadOperations() async {
    final data = await _getList('/api/operations');
    _operations
      ..clear()
      ..addAll(data.map(Operacao.fromJson));
    return operacoes;
  }

  @override
  Future<Operacao?> loadOperation(String id) async {
    final data = await _get('/api/operations/$id');
    final operation = Operacao.fromJson(data);
    final index = _operations.indexWhere((item) => item.id == id);
    if (index >= 0) {
      _operations[index] = operation;
    } else {
      _operations.add(operation);
    }
    return operation;
  }

  @override
  Future<Operacao> createOperation({
    required String distributionCenterId,
    required int priority,
    required bool notifyOperator,
  }) async {
    final data = await _send('POST', '/api/operations', {
      'cd_id': distributionCenterId,
      'prioridade': priority,
      'notificar_operador': notifyOperator,
    });
    final operation = Operacao.fromJson(data);
    _operations.insert(0, operation);
    return operation;
  }

  @override
  Future<DashboardSnapshot> loadDashboard(String scope) async {
    final data = await _get('/api/dashboard?scope=$scope');
    return DashboardSnapshot.fromJson(data);
  }

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    final response = await _client.get(
      ApiConfig.endpoint(path),
      headers: _headers,
    );
    final decoded = _decode(response);
    if (decoded is! List<dynamic>) {
      throw const PalletRepositoryException('Resposta inválida do servidor.');
    }
    return decoded.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final response = await _client.get(
      ApiConfig.endpoint(path),
      headers: _headers,
    );
    final decoded = _decode(response);
    if (decoded is! Map<String, dynamic>) {
      throw const PalletRepositoryException('Resposta inválida do servidor.');
    }
    return decoded;
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path,
    Map<String, dynamic> body,
  ) async {
    final uri = ApiConfig.endpoint(path);
    final encoded = jsonEncode(body);
    final response = method == 'POST'
        ? await _client.post(uri, headers: _headers, body: encoded)
        : await _client.put(uri, headers: _headers, body: encoded);
    final decoded = _decode(response);
    if (decoded is! Map<String, dynamic>) {
      throw const PalletRepositoryException('Resposta inválida do servidor.');
    }
    return decoded;
  }

  Future<void> _delete(String path) async {
    final response = await _client.delete(
      ApiConfig.endpoint(path),
      headers: _headers,
    );
    _decode(response);
  }

  Map<String, String> get _headers {
    final token = _sessionStore.current?.accessToken;
    if (token == null || token.isEmpty) {
      throw const PalletRepositoryException(
        'Sua sessão expirou. Entre novamente.',
      );
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  dynamic _decode(http.Response response) {
    dynamic data;
    try {
      data = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      data = null;
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return data;
    final detail = data is Map<String, dynamic> ? data['detail'] : null;
    throw PalletRepositoryException(
      detail?.toString() ?? 'Não foi possível acessar os dados operacionais.',
    );
  }
}

class MockPalletRepository implements PalletRepository {
  MockPalletRepository(MockData data)
    : _operators = [...data.operadores],
      _centers = [...data.centrosDistribuicao],
      _operations = [...data.operacoes];

  final List<Operador> _operators;
  final List<CentroDistribuicao> _centers;
  final List<Operacao> _operations;

  @override
  List<Operador> get operadores => List.unmodifiable(_operators);
  @override
  List<CentroDistribuicao> get centrosDistribuicao =>
      List.unmodifiable(_centers);
  @override
  List<Operacao> get operacoes => List.unmodifiable(_operations);

  @override
  Future<List<Operador>> loadOperators() async => operadores;
  @override
  Future<List<CentroDistribuicao>> loadDistributionCenters() async =>
      centrosDistribuicao;
  @override
  Future<List<Operacao>> loadOperations() async => operacoes;
  @override
  Future<Operacao?> loadOperation(String id) async =>
      _operations.where((item) => item.id == id).firstOrNull;

  @override
  Future<Operador> addOperator(Operador operador) async {
    _operators.add(operador);
    return operador;
  }

  @override
  Future<CentroDistribuicao> addDistributionCenter(
    CentroDistribuicao centro,
  ) async {
    _centers.add(centro);
    return centro;
  }

  @override
  Future<Operador> updateOperator(Operador operador) async {
    final index = _operators.indexWhere((item) => item.id == operador.id);
    if (index >= 0) _operators[index] = operador;
    return operador;
  }

  @override
  Future<CentroDistribuicao> updateDistributionCenter(
    CentroDistribuicao centro,
  ) async {
    final index = _centers.indexWhere((item) => item.id == centro.id);
    if (index >= 0) _centers[index] = centro;
    return centro;
  }

  @override
  Future<void> deleteOperator(String id) async {
    _operators.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> deleteDistributionCenter(String id) async {
    _centers.removeWhere((item) => item.id == id);
  }

  @override
  Future<Operacao> createOperation({
    required String distributionCenterId,
    required int priority,
    required bool notifyOperator,
  }) async {
    final operation = Operacao(
      id: '${_operations.length + 1}',
      tipo: 'Triagem de paletes',
      descricao: 'Operação criada pelo aplicativo',
      dataHora: DateTime.now(),
      status: StatusOperacao.emAndamento,
      operadorId: _operators.isEmpty ? '' : _operators.first.id,
      cdId: distributionCenterId,
      prioridade: priority,
      notificarOperador: notifyOperator,
    );
    _operations.insert(0, operation);
    return operation;
  }

  @override
  Future<DashboardSnapshot> loadDashboard(String scope) async {
    final now = DateTime.now();
    return DashboardSnapshot(
      totalOperators: _operators.length,
      activeCenters: _centers.where((item) => item.ativo).length,
      operationsToday: _operations
          .where(
            (item) =>
                item.dataHora.year == now.year &&
                item.dataHora.month == now.month &&
                item.dataHora.day == now.day,
          )
          .length,
      generalEfficiency: 0.92,
      completedOperations: _operations
          .where((item) => item.status == StatusOperacao.concluida)
          .length,
      inProgressOperations: _operations
          .where((item) => item.status == StatusOperacao.emAndamento)
          .length,
      averageTimeMinutes: 24,
      totalProcessed: _operations.fold(0, (sum, item) => sum + item.paletes),
      averageScanSeconds: 1.2,
      weeklyVariation: 0.124,
      scanImprovementSeconds: -0.3,
      weeklyVolume: const [45, 65, 85, 55, 100, 35, 25],
      pbrPercentage: 0.68,
      disposablePercentage: 0.32,
      pbrQuality: 0.942,
      detectedRejections: _operations.fold(
        0,
        (sum, item) => sum + item.avarias,
      ),
    );
  }
}

class PalletRepositoryException implements Exception {
  const PalletRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
