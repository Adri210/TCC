import 'package:flutter/material.dart'; 
import 'package:palletsort/core/constants/app_spacing.dart'; 
import 'package:palletsort/core/constants/app_typography.dart'; 
import 'package:palletsort/data/models/metrica.dart'; 
 
class MetricCard extends StatelessWidget { 
  final Metrica metrica; 
  const MetricCard({super.key, required this.metrica}); 
 
  @override 
  Widget build(BuildContext context) { 
    return Card( 
      child: Padding( 
        padding: const EdgeInsets.all(AppSpacing.md), 
        child: Column( 
          crossAxisAlignment: CrossAxisAlignment.start, 
          children: [ 
            Text(metrica.titulo, style: AppTypography.caption), 
            const SizedBox(height: AppSpacing.sm), 
            Row( 
              crossAxisAlignment: CrossAxisAlignment.end, 
              children: [ 
                Text(metrica.valor, style: AppTypography.h2), 
                const SizedBox(width: AppSpacing.sm), 
                if (metrica.delta != null) 
                  Text(metrica.delta!, style: TextStyle(color: metrica.cor, fontSize: 12, 
fontWeight: FontWeight.w600)), 
              ], 
            ), 
          ], 
        ), 
      ), 
    ); 
  } 
}