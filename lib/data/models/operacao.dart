import 'status_operacao.dart';

class Operacao {
  const Operacao({
    required this.id,
    required this.tipo,
    required this.descricao,
    required this.dataHora,
    required this.status,
    required this.operadorId,
    required this.cdId,
    this.operadorNome = '',
    this.cdNome = '',
    this.paletes = 0,
    this.caixas = 0,
    this.prioridade = 1,
    this.notificarOperador = true,
    this.doca = '',
    this.tipoPalete = '',
    this.avarias = 0,
    this.confiancaIa = 0,
    this.revisaoNecessaria = false,
  });

  final String id;
  final String tipo;
  final String descricao;
  final DateTime dataHora;
  final StatusOperacao status;
  final String operadorId;
  final String operadorNome;
  final String cdId;
  final String cdNome;
  final int paletes;
  final int caixas;
  final int prioridade;
  final bool notificarOperador;
  final String doca;
  final String tipoPalete;
  final int avarias;
  final double confiancaIa;
  final bool revisaoNecessaria;

  factory Operacao.fromJson(Map<String, dynamic> json) {
    final parsedDate = DateTime.tryParse(json['data_hora'] as String? ?? '');
    return Operacao(
      id: json['id']?.toString() ?? '',
      tipo: json['tipo'] as String? ?? '',
      descricao: json['descricao'] as String? ?? '',
      dataHora: parsedDate?.toLocal() ?? DateTime.now(),
      status: StatusOperacaoApi.fromValue(json['status'] as String?),
      operadorId: json['operador_id']?.toString() ?? '',
      operadorNome: json['operador_nome'] as String? ?? '',
      cdId: json['cd_id']?.toString() ?? '',
      cdNome: json['cd_nome'] as String? ?? '',
      paletes: (json['paletes'] as num?)?.toInt() ?? 0,
      caixas: (json['caixas'] as num?)?.toInt() ?? 0,
      prioridade: (json['prioridade'] as num?)?.toInt() ?? 1,
      notificarOperador: json['notificar_operador'] as bool? ?? true,
      doca: json['doca'] as String? ?? '',
      tipoPalete: json['tipo_palete'] as String? ?? '',
      avarias: (json['avarias'] as num?)?.toInt() ?? 0,
      confiancaIa: (json['confianca_ia'] as num?)?.toDouble() ?? 0,
      revisaoNecessaria: json['revisao_necessaria'] as bool? ?? false,
    );
  }
}
