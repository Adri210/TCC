class Operador {
  const Operador({
    required this.id,
    required this.nome,
    required this.matricula,
    required this.cdId,
    this.cdNome = '',
    this.setor = '',
    this.nivelAcesso = 'piso',
    this.email = '',
    this.ativo = true,
  });

  final String id;
  final String nome;
  final String matricula;
  final String cdId;
  final String cdNome;
  final String setor;
  final String nivelAcesso;
  final String email;
  final bool ativo;

  factory Operador.fromJson(Map<String, dynamic> json) {
    return Operador(
      id: json['id']?.toString() ?? '',
      nome: json['nome'] as String? ?? '',
      matricula: json['matricula'] as String? ?? '',
      cdId: json['cd_id']?.toString() ?? '',
      cdNome: json['cd_nome'] as String? ?? '',
      setor: json['setor'] as String? ?? '',
      nivelAcesso: json['nivel_acesso'] as String? ?? 'piso',
      email: json['email'] as String? ?? '',
      ativo: json['ativo'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'matricula': matricula,
    'cd_id': cdId,
    'setor': setor,
    'nivel_acesso': nivelAcesso,
    'email': email,
    'ativo': ativo,
  };

  Operador copyWith({
    String? nome,
    String? matricula,
    String? cdId,
    String? cdNome,
    String? setor,
    String? nivelAcesso,
    String? email,
    bool? ativo,
  }) {
    return Operador(
      id: id,
      nome: nome ?? this.nome,
      matricula: matricula ?? this.matricula,
      cdId: cdId ?? this.cdId,
      cdNome: cdNome ?? this.cdNome,
      setor: setor ?? this.setor,
      nivelAcesso: nivelAcesso ?? this.nivelAcesso,
      email: email ?? this.email,
      ativo: ativo ?? this.ativo,
    );
  }
}
