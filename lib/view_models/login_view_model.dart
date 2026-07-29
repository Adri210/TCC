import 'package:flutter/material.dart';
import '../data/auth_repository.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  bool isLoading = false;
  bool requires2FA = false;
  String? errorMessage;
  String? currentId; 

  Future<String?> login(String id, String password) async {
    _setLoading(true);
    try {
      requires2FA = await _repository.authenticate(id, password);
      currentId = id;
      errorMessage = null;
      notifyListeners();
      return null; 
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return errorMessage;
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> confirm2FA(String code) async {
    if (currentId == null) return null;
    
    _setLoading(true);
    try {
      final role = await _repository.verify2FA(currentId!, code);
      errorMessage = null;
      notifyListeners();
      return role; // Retorna a permissão para a View fazer o roteamento
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return 'error';
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
}