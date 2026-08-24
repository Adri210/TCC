import 'package:flutter/foundation.dart';
import 'package:palletsort/core/di/service_locator.dart';
import 'package:palletsort/data/models/operador.dart';
import 'package:palletsort/data/repositories/pallet_repository.dart';

class ListaOperadoresViewModel extends ChangeNotifier {
  ListaOperadoresViewModel({PalletRepository? repository})
    : _repository =
          repository ?? ServiceLocator.instance.get<PalletRepository>();

  final PalletRepository _repository;
  List<Operador> _operators = const [];
  bool isLoading = false;
  String? errorMessage;
  String query = '';

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      _operators = await _repository.loadOperators();
    } catch (error) {
      errorMessage = _messageFrom(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setQuery(String value) {
    query = value.trim().toLowerCase();
    notifyListeners();
  }

  List<Operador> get operadores => _operators
      .where((operator) {
        return query.isEmpty ||
            operator.nome.toLowerCase().contains(query) ||
            operator.matricula.toLowerCase().contains(query) ||
            operator.cdNome.toLowerCase().contains(query);
      })
      .toList(growable: false);

  Future<bool> toggleActive(Operador operator) async {
    try {
      final updated = await _repository.updateOperator(
        operator.copyWith(ativo: !operator.ativo),
      );
      final index = _operators.indexWhere((item) => item.id == updated.id);
      if (index >= 0) _operators[index] = updated;
      notifyListeners();
      return true;
    } catch (error) {
      errorMessage = _messageFrom(error);
      notifyListeners();
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await _repository.deleteOperator(id);
      _operators = _operators.where((item) => item.id != id).toList();
      notifyListeners();
      return true;
    } catch (error) {
      errorMessage = _messageFrom(error);
      notifyListeners();
      return false;
    }
  }

  String _messageFrom(Object error) =>
      error.toString().replaceFirst('PalletRepositoryException: ', '');
}
