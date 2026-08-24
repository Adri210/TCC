import 'package:flutter_test/flutter_test.dart';
import 'package:palletsort/data/mock/mock_data.dart';
import 'package:palletsort/data/models/centro_distribuicao.dart';
import 'package:palletsort/data/models/operador.dart';
import 'package:palletsort/data/repositories/pallet_repository.dart';
import 'package:palletsort/view_models/dashboard_admin_view_model.dart';

void main() {
  group('MockPalletRepository', () {
    test('mantem cadastros compartilhados entre view models', () async {
      final repository = MockPalletRepository(MockData());

      await repository.addOperator(
        Operador(
          id: 'novo-operador',
          nome: 'Novo Operador',
          matricula: 'OP999',
          cdId: '1',
        ),
      );
      await repository.addDistributionCenter(
        CentroDistribuicao(
          id: 'novo-cd',
          nome: 'CD Teste',
          cidade: 'Curitiba',
          uf: 'PR',
          ativo: true,
        ),
      );

      expect(repository.operadores.last.nome, 'Novo Operador');
      expect(repository.centrosDistribuicao.last.nome, 'CD Teste');

      final dashboard = DashboardAdminViewModel(repository: repository);
      await dashboard.load();
      expect(dashboard.metricas.first.valor, '5');
      expect(dashboard.metricas[1].valor, '3');
    });
  });
}
