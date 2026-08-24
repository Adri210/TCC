import 'package:flutter/material.dart';
import 'package:palletsort/core/di/service_locator.dart';

import '../data/repositories/auth_repository.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({AuthRepository? repository})
    : _repository = repository ?? ServiceLocator.instance.get<AuthRepository>();

  final AuthRepository _repository;

  bool isLoading = false;
  bool requires2FA = false;
  String? errorMessage;
  String? currentId;
  String? debug2FACode;
  String? deliveryMethod;
  String? deliveryDestination;
  int expiresInSeconds = 300;

  Future<String?> login(String id, String password) async {
    _setLoading(true);
    try {
      final challenge = await _repository.authenticate(id, password);
      requires2FA = challenge.requires2FA;
      debug2FACode = challenge.debugCode;
      deliveryMethod = challenge.deliveryMethod;
      deliveryDestination = challenge.deliveryDestination;
      expiresInSeconds = challenge.expiresInSeconds;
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
      final session = await _repository.verify2FA(currentId!, code);
      errorMessage = null;
      debug2FACode = null;
      notifyListeners();
      return session.role;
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
