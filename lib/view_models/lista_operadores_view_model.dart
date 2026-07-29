import 'package:flutter/material.dart'; 
import 'package:palletsort/data/mock/mock_data.dart'; 
import 'package:palletsort/core/di/service_locator.dart'; 
import 'package:palletsort/data/models/operador.dart'; 
class ListaOperadoresViewModel extends ChangeNotifier { 
final MockData _mock = ServiceLocator.instance.get<MockData>(); 
List<Operador> get operadores => _mock.operadores; 
}