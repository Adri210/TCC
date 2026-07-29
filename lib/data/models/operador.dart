class Operador { 
  final String id; 
  final String nome; 
  final String matricula; 
  final String cdId; // Renomeado de 'cd' para 'cdId'
  
  // Se você não for usar o 'ativo', pode removê-lo. 
  // Caso precise dele no futuro, coloquei um valor padrão (default) como true:
  final bool ativo; 

  Operador({ 
    required this.id, 
    required this.nome, 
    required this.matricula, 
    required this.cdId, // Renomeado de 'cd' para 'cdId'
    this.ativo = true,  // Removido o 'required' e adicionado um valor padrão
  }); 
}