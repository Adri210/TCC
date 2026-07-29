import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/constants/app_spacing.dart';
import 'package:palletsort/core/router/app_router.dart';

class DashboardAnaliseView extends StatelessWidget {
  const DashboardAnaliseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background ?? Colors.grey[50], // Cor de fundo leve
      
      // AppBar idêntica ao padrão
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            children: [
              TextSpan(text: 'Pallet', style: TextStyle(color: AppColors.primaryDark)),
              TextSpan(text: 'Sort', style: TextStyle(color: AppColors.info ?? Colors.blue)),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.dark_mode_outlined, color: AppColors.textSecondary),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: AppColors.textSecondary),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.perfil),
          ),
          const SizedBox(width: 8),
        ],
      ),

      // Adicione seu Drawer aqui se necessário
      // drawer: const AdminNavDrawer(),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            // 1. Card: Total Processado
            _buildMetricCard(
              icon: Icons.inventory_2_outlined,
              title: 'TOTAL PROCESSADO',
              value: '14,289',
              trendText: '+12.4% vs semana passada',
              trendIcon: Icons.trending_up,
              trendColor: const Color(0xFFB06020), // Laranja/Marrom da imagem
            ),
            
            const SizedBox(height: 16),

            // 2. Card: Tempo Médio de Scan
            _buildMetricCard(
              icon: Icons.timer_outlined,
              title: 'TEMPO MÉDIO DE SCAN',
              value: '1.2',
              unit: 's',
              trendText: 'melhoria de -0.3s',
              trendIcon: Icons.trending_down,
              trendColor: AppColors.textSecondary,
            ),
            
            const SizedBox(height: 16),

            // 3. Card: Volume ao Longo do Tempo (Gráfico de Barras)
            _buildChartCard(),

            const SizedBox(height: 16),

            // 4. Card: Distribuição por Tipo de Palete
            _buildDistributionCard(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // --- Widgets Auxiliares para a Construção da Tela ---

  Widget _buildMetricCard({
    required IconData icon,
    required String title,
    required String value,
    String? unit,
    required String trendText,
    required IconData trendIcon,
    required Color trendColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border ?? Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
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
                value,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  height: 1.0,
                ),
              ),
              if (unit != null)
                Text(
                  unit,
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
                trendText,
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
        border: Border.all(color: AppColors.border ?? Colors.grey[200]!),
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
              children: [
                _buildBar('S', 45, false),
                _buildBar('T', 65, false),
                _buildBar('Q', 85, false),
                _buildBar('Q', 55, false),
                _buildBar('S', 100, true), // Dia destacado (Sexta)
                _buildBar('S', 35, false),
                _buildBar('D', 25, false),
              ],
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
          height: heightPercentage, // Usa a porcentagem como altura em pixels relativos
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
        border: Border.all(color: AppColors.border ?? Colors.grey[200]!),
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
          _buildProgressBar('PBR', '78%', 0.78, const Color(0xFF005AC1)),
          const SizedBox(height: 16),
          _buildProgressBar('Descartável / Customizado', '22%', 0.22, Colors.grey[600]!),
          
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
              children: const [
                Text(
                  'TAXA DE QUALIDADE PBR',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                ),
                SizedBox(height: 4),
                Text(
                  '94.2% Classe A',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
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
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFB3261E)),
                ),
                const SizedBox(height: 4),
                Row(
                  children: const [
                    Text(
                      '312 Unidades',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFB3261E)),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.change_history, size: 14, color: Color(0xFFB3261E)), // Ícone de triângulo
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(String label, String percentText, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            Text(
              percentText,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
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