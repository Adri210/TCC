import 'package:flutter/foundation.dart';
import 'package:palletsort/core/di/service_locator.dart';
import 'package:palletsort/data/models/dashboard_snapshot.dart';
import 'package:palletsort/data/repositories/pallet_repository.dart';

enum AnalysisMetricType { totalProcessado, tempoMedioScan }

class AnalysisMetric {
  const AnalysisMetric({
    required this.type,
    required this.title,
    required this.value,
    required this.trendText,
    this.unit,
  });

  final AnalysisMetricType type;
  final String title;
  final String value;
  final String? unit;
  final String trendText;
}

class VolumePoint {
  const VolumePoint(this.label, this.height, {this.highlighted = false});

  final String label;
  final double height;
  final bool highlighted;
}

class PalletDistribution {
  const PalletDistribution({required this.label, required this.percentage});

  final String label;
  final double percentage;

  String get percentageText => '${(percentage * 100).round()}%';
}

class DashboardAnaliseViewModel extends ChangeNotifier {
  DashboardAnaliseViewModel({PalletRepository? repository})
    : _repository =
          repository ?? ServiceLocator.instance.get<PalletRepository>();

  final PalletRepository _repository;
  DashboardSnapshot? _snapshot;
  bool isLoading = false;
  String? errorMessage;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      _snapshot = await _repository.loadDashboard('analise');
    } catch (error) {
      errorMessage = error.toString().replaceFirst(
        'PalletRepositoryException: ',
        '',
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<AnalysisMetric> get metrics => [
    AnalysisMetric(
      type: AnalysisMetricType.totalProcessado,
      title: 'TOTAL PROCESSADO',
      value: '${_snapshot?.totalProcessed ?? 0}',
      trendText:
          '+${((_snapshot?.weeklyVariation ?? 0) * 100).toStringAsFixed(1)}% vs semana passada',
    ),
    AnalysisMetric(
      type: AnalysisMetricType.tempoMedioScan,
      title: 'TEMPO MÉDIO DE SCAN',
      value: (_snapshot?.averageScanSeconds ?? 0).toStringAsFixed(1),
      unit: 's',
      trendText:
          'melhoria de ${(_snapshot?.scanImprovementSeconds ?? 0).toStringAsFixed(1)}s',
    ),
  ];

  List<VolumePoint> get volume {
    const labels = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
    final values = _snapshot?.weeklyVolume ?? const <double>[];
    final maxValue = values.isEmpty
        ? 1.0
        : values.reduce((a, b) => a > b ? a : b);
    return List.generate(labels.length, (index) {
      final value = index < values.length ? values[index] : 0;
      return VolumePoint(
        labels[index],
        maxValue == 0 ? 0 : value / maxValue * 100,
        highlighted: value == maxValue,
      );
    });
  }

  List<PalletDistribution> get distribution => [
    PalletDistribution(label: 'PBR', percentage: _snapshot?.pbrPercentage ?? 0),
    PalletDistribution(
      label: 'Descartável / Customizado',
      percentage: _snapshot?.disposablePercentage ?? 0,
    ),
  ];

  String get pbrQuality =>
      '${((_snapshot?.pbrQuality ?? 0) * 100).toStringAsFixed(1)}% Classe A';
  String get detectedRejections =>
      '${_snapshot?.detectedRejections ?? 0} Unidades';
}
