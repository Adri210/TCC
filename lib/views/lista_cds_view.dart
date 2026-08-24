import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/constants/app_spacing.dart';
import 'package:palletsort/core/router/app_router.dart';
import 'package:palletsort/data/models/centro_distribuicao.dart';
import 'package:palletsort/view_models/lista_cds_view_model.dart';
import 'package:palletsort/widgets/lista_vazia.dart';

class ListaCdsView extends StatefulWidget {
  const ListaCdsView({super.key});

  @override
  State<ListaCdsView> createState() => _ListaCdsViewState();
}

class _ListaCdsViewState extends State<ListaCdsView> {
  final ListaCdsViewModel vm = ListaCdsViewModel();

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
          title: const Text('Centros de distribuição'),
          actions: [
            IconButton(
              tooltip: 'Atualizar',
              onPressed: vm.isLoading ? null : vm.load,
              icon: const Icon(Icons.refresh_rounded),
            ),
            IconButton(
              tooltip: 'Perfil',
              onPressed: () => Navigator.pushNamed(context, AppRoutes.perfil),
              icon: const Icon(Icons.person_outline_rounded),
            ),
          ],
          bottom: vm.isLoading
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(3),
                  child: LinearProgressIndicator(minHeight: 3),
                )
              : null,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openRegistration,
          icon: const Icon(Icons.add_business_rounded),
          label: const Text('Novo CD'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TextField(
                onChanged: vm.setQuery,
                decoration: const InputDecoration(
                  hintText: 'Buscar por nome, cidade ou código',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            if (vm.errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: _CenterErrorBanner(
                  message: vm.errorMessage!,
                  onRetry: vm.load,
                ),
              ),
            Expanded(
              child: vm.cds.isEmpty && !vm.isLoading
                  ? const ListaVazia(mensagem: 'Nenhum centro encontrado.')
                  : RefreshIndicator(
                      onRefresh: vm.load,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 1000
                              ? 3
                              : constraints.maxWidth >= 680
                              ? 2
                              : 1;
                          return GridView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              AppSpacing.sm,
                              AppSpacing.md,
                              100,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: AppSpacing.md,
                                  mainAxisSpacing: AppSpacing.md,
                                  childAspectRatio: columns == 1 ? 1.65 : 1.35,
                                ),
                            itemCount: vm.cds.length,
                            itemBuilder: (context, index) {
                              final center = vm.cds[index];
                              return _CenterCard(
                                center: center,
                                onDelete: () => _delete(center),
                              );
                            },
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openRegistration() async {
    await Navigator.pushNamed(context, AppRoutes.cadastroCd);
    if (mounted) vm.load();
  }

  Future<void> _delete(CentroDistribuicao center) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir centro?'),
        content: Text('O centro ${center.nome} será removido.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final success = await vm.delete(center.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Centro excluído.' : vm.errorMessage ?? 'Falha ao excluir.',
        ),
        backgroundColor: success ? AppColors.success : AppColors.danger,
      ),
    );
  }
}

class _CenterCard extends StatelessWidget {
  const _CenterCard({required this.center, required this.onDelete});

  final CentroDistribuicao center;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const _CenterIcon(),
                const Spacer(),
                Chip(label: Text(center.ativo ? 'Ativo' : 'Inativo')),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'delete', child: Text('Excluir')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              center.nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${center.codigo} · ${center.cidade}/${center.uf}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const Spacer(),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: _CenterMetric(
                    label: 'Operadores',
                    value: '${center.operadoresCount}',
                  ),
                ),
                Expanded(
                  child: _CenterMetric(
                    label: 'Capacidade',
                    value: '${center.capacidadePaletes}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterIcon extends StatelessWidget {
  const _CenterIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.warehouse_outlined, color: AppColors.primary),
    );
  }
}

class _CenterMetric extends StatelessWidget {
  const _CenterMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _CenterErrorBanner extends StatelessWidget {
  const _CenterErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFF1F2),
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        leading: const Icon(Icons.cloud_off_outlined, color: AppColors.danger),
        title: Text(message),
        trailing: TextButton(onPressed: onRetry, child: const Text('Tentar')),
      ),
    );
  }
}
