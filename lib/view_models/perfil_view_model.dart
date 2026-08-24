import 'package:flutter/foundation.dart';
import 'package:palletsort/core/di/service_locator.dart';
import 'package:palletsort/data/models/user_profile.dart';
import 'package:palletsort/data/repositories/profile_repository.dart';

class PerfilViewModel extends ChangeNotifier {
  PerfilViewModel({ProfileRepository? repository})
    : _repository =
          repository ?? ServiceLocator.instance.get<ProfileRepository>();

  final ProfileRepository _repository;

  UserProfile? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _successMessage;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _repository.loadProfile();
    } catch (error) {
      _errorMessage = _messageFrom(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updatePersonalData({
    required String name,
    required String email,
    required String phone,
    required String department,
  }) async {
    final current = _profile;
    if (current == null) return false;
    if (name.trim().isEmpty || email.trim().isEmpty) {
      _errorMessage = 'Nome e e-mail são obrigatórios.';
      notifyListeners();
      return false;
    }

    return _save(
      current.copyWith(
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        department: department.trim(),
      ),
      successMessage: 'Dados pessoais atualizados.',
    );
  }

  Future<bool> setNotificationsEnabled(bool enabled) async {
    final current = _profile;
    if (current == null) return false;
    return _save(
      current.copyWith(notificationsEnabled: enabled),
      successMessage: 'Preferências atualizadas.',
    );
  }

  Future<bool> setLanguage(String language) async {
    final current = _profile;
    if (current == null) return false;
    return _save(
      current.copyWith(language: language),
      successMessage: 'Idioma atualizado.',
    );
  }

  Future<bool> _save(
    UserProfile updated, {
    required String successMessage,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      _profile = await _repository.updateProfile(updated);
      _successMessage = successMessage;
      return true;
    } catch (error) {
      _errorMessage = _messageFrom(error);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.logout();
      return true;
    } catch (error) {
      _errorMessage = _messageFrom(error);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void clearFeedback() {
    _errorMessage = null;
    _successMessage = null;
  }

  String _messageFrom(Object error) => error
      .toString()
      .replaceFirst('Exception: ', '')
      .replaceFirst('ProfileRepositoryException: ', '');
}
