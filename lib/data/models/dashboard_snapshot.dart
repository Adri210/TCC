class DashboardSnapshot {
  const DashboardSnapshot({
    required this.totalOperators,
    required this.activeCenters,
    required this.operationsToday,
    required this.generalEfficiency,
    required this.completedOperations,
    required this.inProgressOperations,
    required this.averageTimeMinutes,
    required this.totalProcessed,
    required this.averageScanSeconds,
    required this.weeklyVariation,
    required this.scanImprovementSeconds,
    required this.weeklyVolume,
    required this.pbrPercentage,
    required this.disposablePercentage,
    required this.pbrQuality,
    required this.detectedRejections,
  });

  final int totalOperators;
  final int activeCenters;
  final int operationsToday;
  final double generalEfficiency;
  final int completedOperations;
  final int inProgressOperations;
  final int averageTimeMinutes;
  final int totalProcessed;
  final double averageScanSeconds;
  final double weeklyVariation;
  final double scanImprovementSeconds;
  final List<double> weeklyVolume;
  final double pbrPercentage;
  final double disposablePercentage;
  final double pbrQuality;
  final int detectedRejections;

  factory DashboardSnapshot.fromJson(Map<String, dynamic> json) {
    final volume = json['volume_semanal'] as List<dynamic>? ?? const [];
    return DashboardSnapshot(
      totalOperators: (json['total_operadores'] as num?)?.toInt() ?? 0,
      activeCenters: (json['centros_ativos'] as num?)?.toInt() ?? 0,
      operationsToday: (json['operacoes_hoje'] as num?)?.toInt() ?? 0,
      generalEfficiency: (json['eficiencia_geral'] as num?)?.toDouble() ?? 0,
      completedOperations: (json['operacoes_concluidas'] as num?)?.toInt() ?? 0,
      inProgressOperations:
          (json['operacoes_em_andamento'] as num?)?.toInt() ?? 0,
      averageTimeMinutes: (json['tempo_medio_minutos'] as num?)?.toInt() ?? 0,
      totalProcessed: (json['total_processado'] as num?)?.toInt() ?? 0,
      averageScanSeconds:
          (json['tempo_medio_scan_segundos'] as num?)?.toDouble() ?? 0,
      weeklyVariation: (json['variacao_semanal'] as num?)?.toDouble() ?? 0,
      scanImprovementSeconds:
          (json['melhoria_scan_segundos'] as num?)?.toDouble() ?? 0,
      weeklyVolume: volume
          .whereType<num>()
          .map((value) => value.toDouble())
          .toList(growable: false),
      pbrPercentage: (json['pbr_percentual'] as num?)?.toDouble() ?? 0,
      disposablePercentage:
          (json['descartavel_percentual'] as num?)?.toDouble() ?? 0,
      pbrQuality: (json['qualidade_pbr'] as num?)?.toDouble() ?? 0,
      detectedRejections: (json['rejeicoes_detectadas'] as num?)?.toInt() ?? 0,
    );
  }
}
