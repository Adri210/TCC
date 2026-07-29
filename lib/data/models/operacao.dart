import 'status_operacao.dart'; 

class Operacao { 
  final String id; 
  final String tipo;         // Alterado de 'titulo' para 'tipo'
  final String descricao;    // Adicionado para bater com o mock
  final DateTime dataHora;   // Alterado de 'data' para 'dataHora'
  final StatusOperacao status; 
  final String operadorId;   // Alterado de 'operador' para 'operadorId'
  final String cdId;         // Alterado de 'cd' para 'cdId'
  
  // Como paletes e caixas não estão no MockData, 
  // deixei eles com valor padrão 0 para não quebrar a tela.
  final int paletes; 
  final int caixas; 

  Operacao({ 
    required this.id, 
    required this.tipo,
    required this.descricao,
    required this.dataHora, 
    required this.status, 
    required this.operadorId, 
    required this.cdId, 
    this.paletes = 0, // Tiramos o required e adicionamos default 0
    this.caixas = 0,  // Tiramos o required e adicionamos default 0
  }); 
}