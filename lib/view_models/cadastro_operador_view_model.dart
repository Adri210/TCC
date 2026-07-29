import 'package:flutter/material.dart'; 
class CadastroOperadorViewModel extends ChangeNotifier { 
String nome = ''; 
String matricula = ''; 
String cd = 'CD-SP'; 
bool ativo = true; 
String? mensagem; 
void salvar() { 
if (nome.isEmpty || matricula.isEmpty) { 
mensagem = 'Preencha nome e matrícula.'; 
} else { 
mensagem = 'Operador "$nome" cadastrado (mock).'; 
} 
notifyListeners(); 
} 
}