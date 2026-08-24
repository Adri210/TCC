import 'package:flutter/foundation.dart';
import 'package:palletsort/core/di/service_locator.dart';
import 'package:palletsort/data/models/centro_distribuicao.dart';
import 'package:palletsort/data/models/operacao.dart';
import 'package:palletsort/data/repositories/pallet_repository.dart';

class ConfiguracaoOperacaoViewModel extends ChangeNotifier {
  ConfiguracaoOperacaoViewModel({PalletRepository? repository})
    : _repository =
          repository ?? ServiceLocator.instance.get<PalletRepository>();

  final PalletRepository _repository;

  List<CentroDistribuicao> centros = const [];
  String? cdSelecionado;
  int prioridade = 1;
  bool notificarOperador = true;
  bool isLoading = false;
  bool isStarting = false;
  String? errorMessage;

  List<String> get centrosDistribuicao =>
      centros.map((centro) => centro.nome).toList(growable: false);

  Future<void> loadDistributionCenters() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      centros = await _repository.loadDistributionCenters();
      if (centros.isNotEmpty) cdSelecionado = centros.first.nome;
    } catch (error) {
      errorMessage = _messageFrom(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setCd(String value) {
    cdSelecionado = value;
    notifyListeners();
  }

  void setPrioridade(int value) {
    prioridade = value;
    notifyListeners();
  }

  void toggleNotificar(bool value) {
    notificarOperador = value;
    notifyListeners();
  }

  Future<Operacao?> startOperation() async {
    final centerName = cdSelecionado;
    if (centerName == null) {
      errorMessage = 'Selecione um centro de distribuição.';
      notifyListeners();
      return null;
    }
    final center = centros.firstWhere((item) => item.nome == centerName);
    isStarting = true;
    errorMessage = null;
    notifyListeners();
    try {
      return await _repository.createOperation(
        distributionCenterId: center.id,
        priority: prioridade,
        notifyOperator: notificarOperador,
      );
    } catch (error) {
      errorMessage = _messageFrom(error);
      return null;
    } finally {
      isStarting = false;
      notifyListeners();
    }
  }

  String _messageFrom(Object error) =>
      error.toString().replaceFirst('PalletRepositoryException: ', '');
}
