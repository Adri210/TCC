import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/constants/app_spacing.dart';
import 'package:palletsort/core/router/app_router.dart';
import 'package:palletsort/widgets/operacao_tile.dart';
import 'package:palletsort/view_models/historico_view_model.dart';

class HistoricoView extends StatefulWidget {
  const HistoricoView({super.key});

  @override
  State<HistoricoView> createState() => _HistoricoViewState();
}

class _HistoricoViewState extends State<HistoricoView> {
  final HistoricoViewModel vm = HistoricoViewModel();
  final List<String> _filtros = [
    'Todos',
    'PBR',
    'Descartáveis',
    'Hoje',
    'Esta Semana',
  ];

  @override
  void initState() {
    super.initState();
    vm.load();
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
      builder: (context, _) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          title: const Text(
            'PalletSort',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Atualizar histórico',
              icon: const Icon(
                Icons.refresh_rounded,
                color: AppColors.textSecondary,
              ),
              onPressed: vm.isLoading ? null : vm.load,
            ),
            IconButton(
              icon: const Icon(
                Icons.person_outline,
                color: AppColors.textSecondary,
              ),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.perfil),
            ),
          ],
        ),

        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.primaryDark,
          onPressed: () =>
              Navigator.pushNamed(context, AppRoutes.configuracaoOperacao),
          child: const Icon(Icons.qr_code_scanner, color: Colors.white),
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (vm.isLoading) const LinearProgressIndicator(minHeight: 3),
              if (vm.errorMessage != null) ...[
                Material(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(12),
                  child: ListTile(
                    leading: const Icon(
                      Icons.cloud_off_outlined,
                      color: AppColors.danger,
                    ),
                    title: Text(vm.errorMessage!),
                    trailing: TextButton(
                      onPressed: vm.load,
                      child: const Text('Tentar novamente'),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              const Text(
                'Histórico de Operações',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Barra de Pesquisa
              TextField(
                onChanged: vm.setQuery,
                decoration: InputDecoration(
                  hintText: 'Buscar por ID, operador ou local...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
              const SizedBox(height: 16),

              // Chips de Filtro
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filtros
                      .map(
                        (f) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(f),
                            selected: vm.filter == f,
                            onSelected: (selected) {
                              if (selected) vm.setFilter(f);
                            },
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: vm.filter == f
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Lista de Operações em um Container
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    ...vm.operacoes.map(
                      (o) => Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: OperacaoTile(operacao: o),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: vm.isLoading ? null : vm.load,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Atualizar registros'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
