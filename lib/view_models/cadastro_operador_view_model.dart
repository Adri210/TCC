import 'package:flutter/foundation.dart';
import 'package:palletsort/core/di/service_locator.dart';
import 'package:palletsort/data/models/centro_distribuicao.dart';
import 'package:palletsort/data/models/operador.dart';
import 'package:palletsort/data/repositories/pallet_repository.dart';

class CadastroOperadorViewModel extends ChangeNotifier {
  CadastroOperadorViewModel({PalletRepository? repository})
    : _repository =
          repository ?? ServiceLocator.instance.get<PalletRepository>();

  final PalletRepository _repository;

  static const List<String> setores = [
    'Triagem automática',
    'Expedição express',
    'Carga pesada',
  ];

  String nome = '';
  String matricula = '';
  String email = '';
  String? setor;
  String? cdId;
  String nivelAcesso = 'piso';
  bool ativo = true;
  bool isLoading = false;
  bool isSaving = false;
  String? mensagem;
  List<CentroDistribuicao> centros = const [];

  List<String> get centrosDistribuicao =>
      centros.map((centro) => centro.nome).toList(growable: false);

  Future<void> loadDistributionCenters() async {
    isLoading = true;
    mensagem = null;
    notifyListeners();
    try {
      centros = await _repository.loadDistributionCenters();
    } catch (error) {
      mensagem = _messageFrom(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setSetor(String? value) {
    setor = value;
    notifyListeners();
  }

  void setCentroDistribuicao(String? nomeCentro) {
    if (nomeCentro == null) return;
    cdId = centros.firstWhere((centro) => centro.nome == nomeCentro).id;
    notifyListeners();
  }

  void setNivelAcesso(String value) {
    nivelAcesso = value;
    notifyListeners();
  }

  Future<bool> salvar() async {
    if (nome.trim().isEmpty ||
        matricula.trim().isEmpty ||
        cdId == null ||
        setor == null) {
      mensagem = 'Preencha todos os campos obrigatórios.';
      notifyListeners();
      return false;
    }

    isSaving = true;
    mensagem = null;
    notifyListeners();
    try {
      await _repository.addOperator(
        Operador(
          id: '',
          nome: nome.trim(),
          matricula: matricula.trim().toUpperCase(),
          cdId: cdId!,
          setor: setor!,
          nivelAcesso: nivelAcesso,
          email: email.trim(),
          ativo: ativo,
        ),
      );
      mensagem = 'Operador "$nome" cadastrado com sucesso.';
      return true;
    } catch (error) {
      mensagem = _messageFrom(error);
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  String _messageFrom(Object error) =>
      error.toString().replaceFirst('PalletRepositoryException: ', '');
}
