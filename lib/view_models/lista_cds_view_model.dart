import 'package:flutter/material.dart'; 
import 'package:palletsort/data/mock/mock_data.dart'; 
import 'package:palletsort/core/di/service_locator.dart'; 


import 'package:palletsort/data/models/centro_distribuicao.dart'; 

class ListaCdsViewModel extends ChangeNotifier { 
  final MockData _mock = ServiceLocator.instance.get<MockData>(); 
  
  List<CentroDistribuicao> get cds => _mock.cds; 
}