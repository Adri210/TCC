import 'package:flutter/foundation.dart';
import 'package:palletsort/core/di/service_locator.dart';
import 'package:palletsort/data/models/centro_distribuicao.dart';
import 'package:palletsort/data/repositories/pallet_repository.dart';

class ListaCdsViewModel extends ChangeNotifier {
  ListaCdsViewModel({PalletRepository? repository})
    : _repository =
          repository ?? ServiceLocator.instance.get<PalletRepository>();

  final PalletRepository _repository;
  List<CentroDistribuicao> _centers = const [];
  bool isLoading = false;
  String? errorMessage;
  String query = '';

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      _centers = await _repository.loadDistributionCenters();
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

  List<CentroDistribuicao> get cds => _centers
      .where((center) {
        return query.isEmpty ||
            center.nome.toLowerCase().contains(query) ||
            center.cidade.toLowerCase().contains(query) ||
            center.codigo.toLowerCase().contains(query);
      })
      .toList(growable: false);

  Future<bool> delete(String id) async {
    try {
      await _repository.deleteDistributionCenter(id);
      _centers = _centers.where((item) => item.id != id).toList();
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
