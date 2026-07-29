import 'package:flutter/material.dart'; 
class CadastroCdViewModel extends ChangeNotifier { 
String nome = ''; 
String cidade = ''; 
String uf = ''; 
bool ativo = true; 
String? mensagem; 
void salvar() { 
if (nome.isEmpty || cidade.isEmpty || uf.isEmpty) { 
mensagem = 'Preencha todos os campos.'; 
} else { 
mensagem = 'CD "$nome" cadastrado (mock).'; 
} 
notifyListeners(); 
} 
}