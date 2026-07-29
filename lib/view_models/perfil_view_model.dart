import 'package:flutter/material.dart'; 
class PerfilViewModel extends ChangeNotifier { 
String nome = 'Operador PalletSort'; 
String matricula = '10245'; 
String cd = 'CD-SP'; 
bool notificacoes = true; 
bool modoEscuro = false; 
void toggleNotificacoes(bool v) { notificacoes = v; notifyListeners(); } 
void toggleModoEscuro(bool v) { modoEscuro = v; notifyListeners(); } 
}