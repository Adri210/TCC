import 'package:flutter/material.dart';

class DashboardMetric {
  const DashboardMetric({
    required this.titulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  final String titulo;
  final String valor;
  final IconData icone;
  final Color cor;
}
