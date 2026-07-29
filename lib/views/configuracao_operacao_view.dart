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
  State<ConfiguracaoOperacaoView> createState() => _ConfiguracaoOperacaoViewState(); 
} 

class _ConfiguracaoOperacaoViewState extends State<ConfiguracaoOperacaoView> { 
  final ConfiguracaoOperacaoViewModel _vm = ConfiguracaoOperacaoViewModel(); 
  final List<String> _cds = ['CD-SP', 'CD-RJ', 'CD-BH']; 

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
              const Text('Centro de distribuição', style: AppTypography.caption), 
              const SizedBox(height: 4), 
              DropdownButtonFormField<String>( 
                initialValue: _vm.cdSelecionado, 
                items: _cds.map((c) => DropdownMenuItem(
                  value: c, 
                  child: Text(c),
                )).toList(), 
                onChanged: (v) => _vm.setCd(v ?? _cds.first), 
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
                label: 'Iniciar operação', 
                icon: Icons.play_arrow, 
                onPressed: () => Navigator.pushNamed(context, AppRoutes.scanner), 
              ), 
            ], 
          ); 
        }, 
      ), 
    ); 
  } 
}