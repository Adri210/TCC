import 'package:flutter/material.dart';
import 'package:palletsort/data/models/status_operacao.dart';
import 'package:palletsort/core/constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final StatusOperacao status;
  const StatusBadge({super.key, required this.status});

  Color _cor() {
    switch (status) {
      case StatusOperacao.concluida:
        return AppColors.success;
      case StatusOperacao.emAndamento:
        return AppColors.primary;
      case StatusOperacao.pendente:
        return AppColors.warning;
      case StatusOperacao.cancelada:
        return AppColors.danger;
    }
  }

  String _texto() {
    switch (status) {
      case StatusOperacao.concluida:
        return 'Concluída';
      case StatusOperacao.emAndamento:
        return 'Em andamento';
      case StatusOperacao.pendente:
        return 'Pendente';
      case StatusOperacao.cancelada:
        return 'Cancelada';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cor = _cor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        _texto(),
        style: TextStyle(color: cor, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
