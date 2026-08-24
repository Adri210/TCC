import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/di/service_locator.dart';
import 'package:palletsort/data/models/dashboard_snapshot.dart';
import 'package:palletsort/data/models/operacao.dart';
import 'package:palletsort/data/repositories/pallet_repository.dart';

import 'models/dashboard_metric.dart';

class DashboardOperadorViewModel extends ChangeNotifier {
  DashboardOperadorViewModel({PalletRepository? repository})
    : _repository =
          repository ?? ServiceLocator.instance.get<PalletRepository>();

  final PalletRepository _repository;
  DashboardSnapshot? _snapshot;
  List<Operacao> _operations = const [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repository.loadDashboard('operador'),
        _repository.loadOperations(),
      ]);
      _snapshot = results[0] as DashboardSnapshot;
      _operations = results[1] as List<Operacao>;
    } catch (error) {
      errorMessage = _messageFrom(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<DashboardMetric> get metricas => [
    DashboardMetric(
      titulo: 'Operações Concluídas',
      valor: '${_snapshot?.completedOperations ?? 0}',
      icone: Icons.check_circle,
      cor: AppColors.success,
    ),
    DashboardMetric(
      titulo: 'Operações em Andamento',
      valor: '${_snapshot?.inProgressOperations ?? 0}',
      icone: Icons.pending_actions,
      cor: AppColors.warning,
    ),
    DashboardMetric(
      titulo: 'Tempo Médio (min)',
      valor: '${_snapshot?.averageTimeMinutes ?? 0}',
      icone: Icons.timer,
      cor: AppColors.primary,
    ),
  ];

  List<Operacao> get operacoesRecentes =>
      _operations.take(3).toList(growable: false);

  String _messageFrom(Object error) =>
      error.toString().replaceFirst('PalletRepositoryException: ', '');
}
