import 'package:flutter/foundation.dart';
import 'package:palletsort/core/di/service_locator.dart';
import 'package:palletsort/data/models/operacao.dart';
import 'package:palletsort/data/repositories/pallet_repository.dart';

class DetalheOperacaoViewModel extends ChangeNotifier {
  DetalheOperacaoViewModel({PalletRepository? repository})
    : _repository =
          repository ?? ServiceLocator.instance.get<PalletRepository>();

  final PalletRepository _repository;
  Operacao? operacao;
  bool isLoading = false;
  String? errorMessage;

  Future<void> load(String? id) async {
    if (id == null) {
      errorMessage = 'Operação não informada.';
      notifyListeners();
      return;
    }
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      operacao = await _repository.loadOperation(id);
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
}
