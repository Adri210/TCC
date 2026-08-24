import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/constants/app_spacing.dart';
import 'package:palletsort/core/constants/app_typography.dart';
import 'package:palletsort/core/router/app_router.dart';
import 'package:palletsort/widgets/app_header.dart';
import 'package:palletsort/widgets/primary_button.dart';
import 'package:palletsort/view_models/configuracao_operacao_view_model.dart';

class ConfiguracaoOperacaoView extends StatefulWidget {
  const ConfiguracaoOperacaoView({super.key});

  @override
  State<ConfiguracaoOperacaoView> createState() =>
      _ConfiguracaoOperacaoViewState();
}

class _ConfiguracaoOperacaoViewState extends State<ConfiguracaoOperacaoView> {
  final ConfiguracaoOperacaoViewModel _vm = ConfiguracaoOperacaoViewModel();

  @override
  void initState() {
    super.initState();
    _vm.loadDistributionCenters();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurar operação')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              // Quebra de linha no texto arrumada aqui:
              const AppHeader(
                titulo: 'Nova operação',
                subtitulo: 'Defina os parâmetros antes de iniciar',
              ),
              if (_vm.isLoading) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: AppSpacing.md),
              ],
              if (_vm.errorMessage != null) ...[
                Material(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(12),
                  child: ListTile(
                    leading: const Icon(
                      Icons.cloud_off_outlined,
                      color: AppColors.danger,
                    ),
                    title: Text(_vm.errorMessage!),
                    trailing: TextButton(
                      onPressed: _vm.loadDistributionCenters,
                      child: const Text('Tentar novamente'),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              const Text(
                'Centro de distribuição',
                style: AppTypography.caption,
              ),
              const SizedBox(height: 4),
              DropdownButtonFormField<String>(
                key: ValueKey(_vm.cdSelecionado),
                initialValue: _vm.cdSelecionado,
                items: _vm.centrosDistribuicao
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: _vm.isLoading || _vm.centrosDistribuicao.isEmpty
                    ? null
                    : (value) {
                        if (value != null) _vm.setCd(value);
                      },
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('Prioridade', style: AppTypography.caption),
              Slider(
                min: 1,
                max: 5,
                divisions: 4,
                value: _vm.prioridade.toDouble(),
                activeColor: AppColors.primary,
                onChanged: (v) => _vm.setPrioridade(v.toInt()),
              ),
              Text('Nível ${_vm.prioridade}', style: AppTypography.caption),
              SwitchListTile(
                title: const Text('Notificar operador'),
                value: _vm.notificarOperador,
                activeThumbColor: AppColors.primary,
                onChanged: _vm.toggleNotificar,
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: _vm.isStarting
                    ? 'Criando operação...'
                    : 'Iniciar operação',
                icon: Icons.play_arrow,
                onPressed: _vm.isStarting || _vm.centros.isEmpty
                    ? null
                    : _startOperation,
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _startOperation() async {
    final operation = await _vm.startOperation();
    if (!mounted) return;
    if (operation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _vm.errorMessage ?? 'Não foi possível criar a operação.',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    Navigator.pushNamed(context, AppRoutes.scanner, arguments: operation.id);
  }
}
