import 'package:flutter/material.dart'; 
import 'package:palletsort/data/mock/mock_data.dart'; 
import 'package:palletsort/core/di/service_locator.dart'; 
import 'package:palletsort/data/models/operacao.dart'; 
class HistoricoViewModel extends ChangeNotifier { 
final MockData _mock = ServiceLocator.instance.get<MockData>(); 
List<Operacao> get operacoes => _mock.operacoes; 
}