import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import '../core/di/service_locator.dart';
import '../data/models/pallet_scan_result.dart';
import '../data/repositories/scanner_repository.dart';

class ScannerViewModel extends ChangeNotifier {
  ScannerViewModel({ScannerRepository? repository, this.operationId})
    : _repository =
          repository ?? ServiceLocator.instance.get<ScannerRepository>();

  final ScannerRepository _repository;
  final String? operationId;
  CameraController? _cameraController;
  bool _initializing = false;
  bool _scanning = false;
  String? _errorMessage;
  PalletScanResult? _result;

  CameraController? get cameraController => _cameraController;
  bool get isInitializing => _initializing;
  bool get isScanning => _scanning;
  bool get isCameraReady => _cameraController?.value.isInitialized ?? false;
  String? get errorMessage => _errorMessage;
  PalletScanResult? get result => _result;

  String get apiBaseUrl => _repository.apiBaseUrl;

  Future<void> initializeCamera() async {
    if (_initializing || isCameraReady) return;

    _initializing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw StateError('Nenhuma câmera foi encontrada neste aparelho.');
      }

      final selected = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      await _cameraController?.dispose();
      final controller = CameraController(
        selected,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      _cameraController = controller;
      await controller.initialize();
      await controller.setFlashMode(FlashMode.off);
    } on CameraException catch (error) {
      _errorMessage = _cameraErrorMessage(error);
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Bad state: ', '');
    } finally {
      _initializing = false;
      notifyListeners();
    }
  }

  Future<void> scanPallets() async {
    final controller = _cameraController;
    if (_scanning || controller == null || !controller.value.isInitialized) {
      return;
    }

    _scanning = true;
    _errorMessage = null;
    _result = null;
    notifyListeners();

    try {
      final picture = await controller.takePicture();
      final bytes = await picture.readAsBytes();
      _result = await _repository.analisar(bytes, operationId: operationId);
    } on TimeoutException {
      _errorMessage =
          'A análise demorou demais. Verifique se o backend está ligado.';
    } on ScannerConnectionException catch (error) {
      _errorMessage = 'Não foi possível acessar $apiBaseUrl: ${error.message}';
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Bad state: ', '');
    } finally {
      _scanning = false;
      notifyListeners();
    }
  }

  void closeResult() {
    _result = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _cameraErrorMessage(CameraException error) {
    switch (error.code) {
      case 'CameraAccessDenied':
      case 'CameraAccessDeniedWithoutPrompt':
        return 'Permita o acesso à câmera nas configurações do aparelho.';
      case 'CameraAccessRestricted':
        return 'O acesso à câmera está bloqueado neste aparelho.';
      default:
        return 'Não foi possível abrir a câmera: ${error.description ?? error.code}';
    }
  }

  @override
  void dispose() {
    final controller = _cameraController;
    _cameraController = null;
    if (controller != null) unawaited(controller.dispose());
    super.dispose();
  }
}
