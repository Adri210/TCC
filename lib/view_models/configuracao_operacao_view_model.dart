import 'package:flutter/material.dart'; 
class ConfiguracaoOperacaoViewModel extends ChangeNotifier { 
String cdSelecionado = 'CD-SP'; 
int prioridade = 1; 
bool notificarOperador = true; 
void setCd(String v) { cdSelecionado = v; notifyListeners(); } 
void setPrioridade(int v) { prioridade = v; notifyListeners(); } 
void toggleNotificar(bool v) { notificarOperador = v; notifyListeners(); } 
}