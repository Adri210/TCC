import 'package:flutter/foundation.dart';
import 'package:palletsort/core/di/service_locator.dart';
import 'package:palletsort/data/models/operacao.dart';
import 'package:palletsort/data/repositories/pallet_repository.dart';

class HistoricoViewModel extends ChangeNotifier {
  HistoricoViewModel({PalletRepository? repository})
    : _repository =
          repository ?? ServiceLocator.instance.get<PalletRepository>();

  final PalletRepository _repository;
  List<Operacao> _operations = const [];
  bool isLoading = false;
  String? errorMessage;
  String query = '';
  String filter = 'Todos';

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      _operations = await _repository.loadOperations();
    } catch (error) {
      errorMessage = error.toString().replaceFirst(
        'PalletRepositoryException: ',
        '',
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setQuery(String value) {
    query = value.trim().toLowerCase();
    notifyListeners();
  }

  void setFilter(String value) {
    filter = value;
    notifyListeners();
  }

  List<Operacao> get operacoes {
    final now = DateTime.now();
    return _operations
        .where((operation) {
          final matchesQuery =
              query.isEmpty ||
              operation.id.toLowerCase().contains(query) ||
              operation.operadorNome.toLowerCase().contains(query) ||
              operation.cdNome.toLowerCase().contains(query);
          if (!matchesQuery) return false;
          return switch (filter) {
            'PBR' => operation.tipoPalete.toLowerCase() == 'pbr',
            'Descartáveis' => operation.tipoPalete.toLowerCase().contains(
              'descart',
            ),
            'Hoje' =>
              operation.dataHora.year == now.year &&
                  operation.dataHora.month == now.month &&
                  operation.dataHora.day == now.day,
            'Esta Semana' => now.difference(operation.dataHora).inDays <= 7,
            _ => true,
          };
        })
        .toList(growable: false);
  }
}
