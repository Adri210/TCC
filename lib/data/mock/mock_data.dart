import '../models/operador.dart';
import '../models/centro_distribuicao.dart';
import '../models/operacao.dart';
import '../models/status_operacao.dart';

class MockData {
  List<Operador> get operadores => [
    Operador(id: '1', nome: 'João Silva', matricula: 'OP001', cdId: '1'),
    Operador(id: '2', nome: 'Maria Oliveira', matricula: 'OP002', cdId: '1'),
    Operador(id: '3', nome: 'Carlos Souza', matricula: 'OP003', cdId: '2'),
    Operador(id: '4', nome: 'Ana Pereira', matricula: 'OP004', cdId: '3'),
  ];

  List<CentroDistribuicao> get centrosDistribuicao => [
    CentroDistribuicao(
      id: '1',
      nome: 'CD São Paulo',
      cidade: 'São Paulo',
      uf: 'SP',
      ativo: true,
    ),
    CentroDistribuicao(
      id: '2',
      nome: 'CD Rio de Janeiro',
      cidade: 'Rio de Janeiro',
      uf: 'RJ',
      ativo: true,
    ),
    CentroDistribuicao(
      id: '3',
      nome: 'CD Belo Horizonte',
      cidade: 'Belo Horizonte',
      uf: 'MG',
      ativo: false,
    ),
  ];

  List<Operacao> get operacoes => [
    Operacao(
      id: '1',
      tipo: 'Recebimento',
      descricao: 'Recebimento de mercadoria - Fornecedor A',
      dataHora: DateTime(2024, 1, 15, 8, 30),
      status: StatusOperacao.concluida,
      operadorId: '1',
      cdId: '1',
    ),
    Operacao(
      id: '2',
      tipo: 'Separação',
      descricao: 'Separação de pedido - Cliente X',
      dataHora: DateTime(2024, 1, 16, 10, 0),
      status: StatusOperacao.emAndamento,
      operadorId: '2',
      cdId: '1',
    ),
    Operacao(
      id: '3',
      tipo: 'Expedição',
      descricao: 'Expedição de carga - Rota Sul',
      dataHora: DateTime(2024, 1, 17, 14, 15),
      status: StatusOperacao.pendente,
      operadorId: '3',
      cdId: '2',
    ),
    Operacao(
      id: '4',
      tipo: 'Inventário',
      descricao: 'Inventário mensal - Setor B',
      dataHora: DateTime(2024, 1, 18, 9, 0),
      status: StatusOperacao.cancelada,
      operadorId: '4',
      cdId: '3',
    ),
  ];
}
