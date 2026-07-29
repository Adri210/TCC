import 'package:flutter/material.dart'; 
class ScannerViewModel extends ChangeNotifier { 
String? _ultimoCodigo; 
String? get ultimoCodigo => _ultimoCodigo; 
final List<String> _capturados = []; 
List<String> get capturados => List.unmodifiable(_capturados); 
void simularLeitura() { 
_ultimoCodigo = 'PAL-${DateTime.now().millisecondsSinceEpoch % 100000}'; 
_capturados.add(_ultimoCodigo!); 
notifyListeners(); 
} 
void limpar() { 
_capturados.clear(); 
_ultimoCodigo = null; 
notifyListeners(); 
} 
}