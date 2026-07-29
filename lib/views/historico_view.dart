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
  String _filtroSelecionado = 'Todos';
  final List<String> _filtros = ['Todos', 'PBR', 'Descartáveis', 'Hoje', 'Esta Semana'];

  @override
  Widget build(BuildContext context) {
    final vm = HistoricoViewModel();
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text('PalletSort', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.dark_mode_outlined, color: AppColors.textSecondary), onPressed: () {}),
          IconButton(icon: const Icon(Icons.person_outline, color: AppColors.textSecondary), onPressed: () => Navigator.pushNamed(context, AppRoutes.perfil)),
        ],
      ),
      
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryDark,
        onPressed: () => Navigator.pushNamed(context, AppRoutes.scanner),
        child: const Icon(Icons.qr_code_scanner, color: Colors.white),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Histórico de Operações', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            // Barra de Pesquisa
            TextField(
              decoration: InputDecoration(
                hintText: 'Buscar por ID, operador ou local...',
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 16),
            
            // Chips de Filtro
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filtros.map((f) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: _filtroSelecionado == f,
                    onSelected: (selected) => setState(() => _filtroSelecionado = f),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: _filtroSelecionado == f ? Colors.white : AppColors.textPrimary),
                  ),
                )).toList(),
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
                  ...vm.operacoes.map((o) => Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: OperacaoTile(operacao: o),
                  )),
                  TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.expand_more),
                    label: const Text('Carregar mais registros'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}