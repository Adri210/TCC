import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_typography.dart';
import 'package:palletsort/core/router/app_router.dart';
import 'package:palletsort/data/models/operacao.dart';
import 'package:palletsort/widgets/status_badge.dart';

class OperacaoTile extends StatelessWidget {
  final Operacao operacao;

  const OperacaoTile({super.key, required this.operacao});

  @override
  Widget build(BuildContext context) {
    // Formatando a hora para ficar com dois dígitos (ex: 08:30)
    final hora = operacao.dataHora.hour.toString().padLeft(2, '0');
    final minuto = operacao.dataHora.minute.toString().padLeft(2, '0');
    final data =
        '${operacao.dataHora.day}/${operacao.dataHora.month}/${operacao.dataHora.year}';

    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 8.0,
        ),
        title: Text(
          operacao.tipo,
          style: AppTypography.body.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            '$data às $hora:$minuto\nID: ${operacao.id}',
            style: AppTypography.caption,
          ),
        ),
        trailing: StatusBadge(status: operacao.status),
        isThreeLine: true,
        onTap: () {
          // Navega para os detalhes passando o ID da operação
          Navigator.pushNamed(
            context,
            AppRoutes
                .detalheOperacao, // Certifique-se de que essa rota está definida no seu AppRouter
            arguments: operacao.id,
          );
        },
      ),
    );
  }
}
