import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/constants/app_spacing.dart';
import 'package:palletsort/core/router/app_router.dart';
import 'package:palletsort/data/models/operador.dart';
import 'package:palletsort/view_models/lista_operadores_view_model.dart';
import 'package:palletsort/widgets/lista_vazia.dart';

class ListaOperadoresView extends StatefulWidget {
  const ListaOperadoresView({super.key});

  @override
  State<ListaOperadoresView> createState() => _ListaOperadoresViewState();
}

class _ListaOperadoresViewState extends State<ListaOperadoresView> {
  final ListaOperadoresViewModel vm = ListaOperadoresViewModel();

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
          title: const Text('Operadores'),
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
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('Novo operador'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TextField(
                onChanged: vm.setQuery,
                decoration: const InputDecoration(
                  hintText: 'Buscar por nome, matrícula ou CD',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            if (vm.errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: _ErrorBanner(
                  message: vm.errorMessage!,
                  onRetry: vm.load,
                ),
              ),
            Expanded(
              child: vm.operadores.isEmpty && !vm.isLoading
                  ? const ListaVazia(mensagem: 'Nenhum operador encontrado.')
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
                                  childAspectRatio: columns == 1 ? 1.75 : 1.45,
                                ),
                            itemCount: vm.operadores.length,
                            itemBuilder: (context, index) => _OperatorCard(
                              operator: vm.operadores[index],
                              onToggle: () => _toggle(vm.operadores[index]),
                              onDelete: () => _delete(vm.operadores[index]),
                            ),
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
    await Navigator.pushNamed(context, AppRoutes.cadastroOperador);
    if (mounted) vm.load();
  }

  Future<void> _toggle(Operador operator) async {
    final success = await vm.toggleActive(operator);
    if (mounted) _showResult(success, 'Status do operador atualizado.');
  }

  Future<void> _delete(Operador operator) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir operador?'),
        content: Text('O cadastro de ${operator.nome} será removido.'),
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
    final success = await vm.delete(operator.id);
    if (mounted) _showResult(success, 'Operador excluído.');
  }

  void _showResult(bool success, String successMessage) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success ? successMessage : vm.errorMessage ?? 'Falha na operação.',
          ),
          backgroundColor: success ? AppColors.success : AppColors.danger,
        ),
      );
  }
}

class _OperatorCard extends StatelessWidget {
  const _OperatorCard({
    required this.operator,
    required this.onToggle,
    required this.onDelete,
  });

  final Operador operator;
  final VoidCallback onToggle;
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
                CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  foregroundColor: AppColors.primaryDark,
                  child: Text(
                    operator.nome.isEmpty
                        ? 'OP'
                        : operator.nome[0].toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        operator.nome,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        operator.matricula,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'toggle') onToggle();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'toggle',
                      child: Text(
                        operator.ativo ? 'Pausar acesso' : 'Ativar acesso',
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Excluir'),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            _Detail(label: 'Setor', value: operator.setor),
            const SizedBox(height: AppSpacing.sm),
            _Detail(
              label: 'Centro',
              value: operator.cdNome.isEmpty ? operator.cdId : operator.cdNome,
            ),
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: Icon(
                  Icons.circle,
                  size: 9,
                  color: operator.ativo ? AppColors.success : AppColors.warning,
                ),
                label: Text(operator.ativo ? 'Ativo' : 'Em pausa'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 54,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? 'Não informado' : value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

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
