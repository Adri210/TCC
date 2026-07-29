import 'package:flutter/material.dart'; 
import 'package:palletsort/data/mock/mock_data.dart'; 
import 'package:palletsort/core/di/service_locator.dart'; 
import 'package:palletsort/data/models/operacao.dart'; 
class DetalheOperacaoViewModel extends ChangeNotifier { 
final MockData _mock = ServiceLocator.instance.get<MockData>(); 
Operacao? carregar(String? id) { 
if (id == null) return null; 
return _mock.operacoes.firstWhere((o) => o.id == id, orElse: () => 
_mock.operacoes.first); 
} 
}