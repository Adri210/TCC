import 'package:flutter/foundation.dart';
import 'package:palletsort/core/di/service_locator.dart';
import 'package:palletsort/data/models/centro_distribuicao.dart';
import 'package:palletsort/data/repositories/pallet_repository.dart';

class CadastroCdViewModel extends ChangeNotifier {
  CadastroCdViewModel({PalletRepository? repository})
    : _repository =
          repository ?? ServiceLocator.instance.get<PalletRepository>();

  final PalletRepository _repository;

  String nome = '';
  String codigoInterno = '';
  String capacidade = '';
  String endereco = '';
  String cidade = '';
  String uf = '';
  bool ativo = true;
  bool isSaving = false;
  String? mensagem;
  bool lastSaveSucceeded = false;

  Future<bool> salvar() async {
    if (nome.trim().isEmpty ||
        codigoInterno.trim().isEmpty ||
        cidade.trim().isEmpty ||
        uf.trim().isEmpty) {
      mensagem = 'Preencha nome, código, cidade e estado.';
      lastSaveSucceeded = false;
      notifyListeners();
      return false;
    }

    isSaving = true;
    mensagem = null;
    notifyListeners();
    try {
      await _repository.addDistributionCenter(
        CentroDistribuicao(
          id: '',
          nome: nome.trim(),
          codigo: codigoInterno.trim().toUpperCase(),
          cidade: cidade.trim(),
          uf: uf.trim().toUpperCase(),
          endereco: endereco.trim(),
          capacidadePaletes: int.tryParse(capacidade) ?? 0,
          ativo: ativo,
        ),
      );
      mensagem = 'CD "$nome" cadastrado com sucesso.';
      lastSaveSucceeded = true;
      return true;
    } catch (error) {
      mensagem = _messageFrom(error);
      lastSaveSucceeded = false;
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  String _messageFrom(Object error) =>
      error.toString().replaceFirst('PalletRepositoryException: ', '');
}
