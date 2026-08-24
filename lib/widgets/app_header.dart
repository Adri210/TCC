import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_spacing.dart';
import 'package:palletsort/core/constants/app_typography.dart';

class AppHeader extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  final Widget? action;

  const AppHeader({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: AppTypography.h1),
                if (subtitulo != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitulo!, style: AppTypography.caption),
                ],
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
