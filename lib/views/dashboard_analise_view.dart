import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/constants/app_spacing.dart';
import 'package:palletsort/core/router/app_router.dart';
import 'package:palletsort/view_models/dashboard_analise_view_model.dart';

class DashboardAnaliseView extends StatefulWidget {
  const DashboardAnaliseView({super.key, this.viewModel});

  final DashboardAnaliseViewModel? viewModel;

  @override
  State<DashboardAnaliseView> createState() => _DashboardAnaliseViewState();
}

class _DashboardAnaliseViewState extends State<DashboardAnaliseView> {
  late final DashboardAnaliseViewModel viewModel =
      widget.viewModel ?? DashboardAnaliseViewModel();

  @override
  void initState() {
    super.initState();
    viewModel.load();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => Scaffold(
        backgroundColor: AppColors.background,
        // AppBar idêntica ao padrão
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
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
              tooltip: 'Atualizar dados',
              icon: const Icon(
                Icons.refresh_rounded,
                color: AppColors.textSecondary,
              ),
              onPressed: viewModel.isLoading ? null : viewModel.load,
            ),
            IconButton(
              icon: const Icon(
                Icons.person_outline,
                color: AppColors.textSecondary,
              ),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.perfil),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (viewModel.isLoading)
                const LinearProgressIndicator(minHeight: 3),
              if (viewModel.errorMessage != null) ...[
                Material(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(12),
                  child: ListTile(
                    leading: const Icon(
                      Icons.cloud_off_outlined,
                      color: AppColors.danger,
                    ),
                    title: Text(viewModel.errorMessage!),
                    trailing: TextButton(
                      onPressed: viewModel.load,
                      child: const Text('Tentar novamente'),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              ...viewModel.metrics.expand(
                (metric) => [
                  _buildMetricCard(metric),
                  const SizedBox(height: 16),
                ],
              ),

              // 3. Card: Volume ao Longo do Tempo (Gráfico de Barras)
              _buildChartCard(),

              const SizedBox(height: 16),

              // 4. Card: Distribuição por Tipo de Palete
              _buildDistributionCard(),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widgets Auxiliares para a Construção da Tela ---

  Widget _buildMetricCard(AnalysisMetric metric) {
    final isTotal = metric.type == AnalysisMetricType.totalProcessado;
    final icon = isTotal ? Icons.inventory_2_outlined : Icons.timer_outlined;
    final trendIcon = isTotal ? Icons.trending_up : Icons.trending_down;
    final trendColor = isTotal
        ? const Color(0xFFB06020)
        : AppColors.textSecondary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                metric.title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                metric.value,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.0,
                ),
              ),
              if (metric.unit != null)
                Text(
                  metric.unit!,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(trendIcon, size: 16, color: trendColor),
              const SizedBox(width: 6),
              Text(
                metric.trendText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: trendColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Volume ao Longo do Tempo',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Icon(Icons.more_horiz, color: AppColors.textSecondary, size: 20),
            ],
          ),
          const SizedBox(height: 32),

          // Gráfico simulado com containers
          SizedBox(
            height: 120, // Altura total da área do gráfico
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: viewModel.volume
                  .map(
                    (point) =>
                        _buildBar(point.label, point.height, point.highlighted),
                  )
                  .toList(growable: false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(String label, double heightPercentage, bool isHighlighted) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 32,
          height:
              heightPercentage, // Usa a porcentagem como altura em pixels relativos
          decoration: BoxDecoration(
            color: isHighlighted ? const Color(0xFF005AC1) : AppColors.primary,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
            color: isHighlighted ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildDistributionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Distribuição por Tipo de Palete',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Detalhamento de unidades padronizadas vs\ndescartáveis processadas.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),

          // Barras de Progresso
          ...viewModel.distribution.indexed.expand((entry) {
            final (index, item) = entry;
            return [
              _buildProgressBar(
                item.label,
                item.percentageText,
                item.percentage,
                index == 0 ? const Color(0xFF005AC1) : Colors.grey[600]!,
              ),
              if (index < viewModel.distribution.length - 1)
                const SizedBox(height: 16),
            ];
          }),

          const SizedBox(height: 24),

          // Callout Azul (Taxa de Qualidade)
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF2FA), // Azul muito claro
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFD6E2F5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TAXA DE QUALIDADE PBR',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  viewModel.pbrQuality,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Callout Vermelho (Rejeições)
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFFDECEA), // Vermelho muito claro
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFF9D6D4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'REJEIÇÕES DETECTADAS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB3261E),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      viewModel.detectedRejections,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB3261E),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.change_history,
                      size: 14,
                      color: Color(0xFFB3261E),
                    ), // Ícone de triângulo
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(
    String label,
    String percentText,
    double value,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              percentText,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 6,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
