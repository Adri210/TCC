import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/di/service_locator.dart';
import 'package:palletsort/data/models/dashboard_snapshot.dart';
import 'package:palletsort/data/models/operacao.dart';
import 'package:palletsort/data/repositories/pallet_repository.dart';

import 'models/dashboard_metric.dart';

class DashboardAdminViewModel extends ChangeNotifier {
  DashboardAdminViewModel({PalletRepository? repository})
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
        _repository.loadDashboard('admin'),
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
      titulo: 'Total de Operadores',
      valor: '${_snapshot?.totalOperators ?? 0}',
      icone: Icons.people,
      cor: AppColors.primary,
    ),
    DashboardMetric(
      titulo: 'Centros Ativos',
      valor: '${_snapshot?.activeCenters ?? 0}',
      icone: Icons.warehouse,
      cor: AppColors.success,
    ),
    DashboardMetric(
      titulo: 'Operações do Dia',
      valor: '${_snapshot?.operationsToday ?? 0}',
      icone: Icons.assignment,
      cor: AppColors.warning,
    ),
    DashboardMetric(
      titulo: 'Eficiência Geral',
      valor:
          '${((_snapshot?.generalEfficiency ?? 0) * 100).toStringAsFixed(0)}%',
      icone: Icons.trending_up,
      cor: AppColors.info,
    ),
  ];

  List<Operacao> get operacoesRecentes =>
      _operations.take(4).toList(growable: false);

  String _messageFrom(Object error) =>
      error.toString().replaceFirst('PalletRepositoryException: ', '');
}
