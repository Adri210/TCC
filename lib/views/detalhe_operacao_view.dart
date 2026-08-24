import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/constants/app_spacing.dart';
import 'package:palletsort/widgets/status_badge.dart';
import 'package:palletsort/widgets/lista_vazia.dart';
import 'package:palletsort/view_models/detalhe_operacao_view_model.dart';

class DetalheOperacaoView extends StatefulWidget {
  final String? operacaoId;

  const DetalheOperacaoView({super.key, this.operacaoId});

  @override
  State<DetalheOperacaoView> createState() => _DetalheOperacaoViewState();
}

class _DetalheOperacaoViewState extends State<DetalheOperacaoView> {
  final DetalheOperacaoViewModel vm = DetalheOperacaoViewModel();

  @override
  void initState() {
    super.initState();
    vm.load(widget.operacaoId);
  }

  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final op = vm.operacao;
        return Scaffold(
          backgroundColor: Colors.white,

          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            title: RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                children: [
                  TextSpan(
                    text: 'Pallet',
                    style: TextStyle(color: AppColors.primaryDark),
                  ),
                  TextSpan(
                    text: 'Sort',
                    style: TextStyle(color: AppColors.info),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Atualizar',
                icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
                onPressed: vm.isLoading
                    ? null
                    : () => vm.load(widget.operacaoId),
              ),
            ],
          ),

          body: vm.isLoading && op == null
              ? const Center(child: CircularProgressIndicator())
              : op == null
              ? ListaVazia(
                  mensagem: vm.errorMessage ?? 'Operação não encontrada.',
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Detalhes da Operação',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      _buildOutlineCard(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '#PL-${op.id}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  op.tipo,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            StatusBadge(status: op.status),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      _buildOutlineCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Detalhes Técnicos',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _linha(
                              'Operador',
                              op.operadorNome.isEmpty
                                  ? op.operadorId
                                  : op.operadorNome,
                            ),
                            _linha(
                              'Centro de Distribuição',
                              op.cdNome.isEmpty ? op.cdId : op.cdNome,
                            ),
                            _linha('Doca', op.doca),
                            _linha(
                              'Data e Hora',
                              '${op.dataHora.day.toString().padLeft(2, '0')}/${op.dataHora.month.toString().padLeft(2, '0')}/${op.dataHora.year} - ${op.dataHora.hour.toString().padLeft(2, '0')}:${op.dataHora.minute.toString().padLeft(2, '0')}',
                              hideDivider: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      _buildOutlineCard(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  _buildPhotoPlaceholder(height: 120),
                                  const SizedBox(height: 8),
                                  _buildPhotoPlaceholder(height: 140),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildPhotoPlaceholder(height: 268),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      _buildOutlineCard(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.memory,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Confiança da IA: ${(op.confiancaIa * 100).toStringAsFixed(1)}%',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Identificado: ${op.tipoPalete}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: vm.isLoading
                              ? null
                              : () => vm.load(widget.operacaoId),
                          icon: const Icon(Icons.refresh, size: 20),
                          label: const Text(
                            'Atualizar dados',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryDark,
                            side: const BorderSide(
                              color: AppColors.primaryDark,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildOutlineCard({
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _buildPhotoPlaceholder({required double height}) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          color: AppColors.textSecondary,
          size: 32,
        ),
      ),
    );
  }

  Widget _linha(String titulo, String valor, {bool hideDivider = false}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                valor,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (!hideDivider)
          const Divider(height: 1, thickness: 1, color: AppColors.border),
      ],
    );
  }
}
