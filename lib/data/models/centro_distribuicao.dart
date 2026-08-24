class CentroDistribuicao {
  const CentroDistribuicao({
    required this.id,
    required this.nome,
    required this.cidade,
    required this.uf,
    required this.ativo,
    this.codigo = '',
    this.endereco = '',
    this.capacidadePaletes = 0,
    this.operadoresCount = 0,
  });

  final String id;
  final String nome;
  final String codigo;
  final String cidade;
  final String uf;
  final String endereco;
  final int capacidadePaletes;
  final int operadoresCount;
  final bool ativo;

  factory CentroDistribuicao.fromJson(Map<String, dynamic> json) {
    return CentroDistribuicao(
      id: json['id']?.toString() ?? '',
      nome: json['nome'] as String? ?? '',
      codigo: json['codigo'] as String? ?? '',
      cidade: json['cidade'] as String? ?? '',
      uf: json['uf'] as String? ?? '',
      endereco: json['endereco'] as String? ?? '',
      capacidadePaletes: (json['capacidade_paletes'] as num?)?.toInt() ?? 0,
      operadoresCount: (json['operadores_count'] as num?)?.toInt() ?? 0,
      ativo: json['ativo'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'codigo': codigo,
    'cidade': cidade,
    'uf': uf,
    'endereco': endereco,
    'capacidade_paletes': capacidadePaletes,
    'ativo': ativo,
  };
}
