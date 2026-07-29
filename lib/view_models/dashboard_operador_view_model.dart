import 'package:flutter/material.dart'; 
import 'package:palletsort/data/mock/mock_data.dart'; 
import 'package:palletsort/core/di/service_locator.dart'; 
import 'package:palletsort/data/models/metrica.dart'; 
import 'package:palletsort/data/models/operacao.dart'; 
class DashboardOperadorViewModel extends ChangeNotifier { 
final MockData _mock = ServiceLocator.instance.get<MockData>(); 
List<Metrica> get metricas => _mock.metricasOperador; 
List<Operacao> get operacoesRecentes => _mock.operacoes.take(3).toList(); 
}