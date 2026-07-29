import 'package:flutter/material.dart'; 
import 'package:palletsort/core/constants/app_colors.dart'; 
import 'package:palletsort/core/constants/app_spacing.dart'; 
import 'package:palletsort/view_models/scanner_view_model.dart'; 

class ScannerView extends StatefulWidget { 
  const ScannerView({super.key}); 
  @override 
  State<ScannerView> createState() => _ScannerViewState(); 
} 

class _ScannerViewState extends State<ScannerView> { 
  final ScannerViewModel _vm = ScannerViewModel(); 
  String _tipoOperacao = 'Entrada'; // Estado do botão selecionado

  @override 
  void dispose() { 
    _vm.dispose(); 
    super.dispose(); 
  } 

  @override 
  Widget build(BuildContext context) { 
    return Scaffold( 
      body: Stack(
        children: [
          // 1. Fundo (Simulando a câmera/estoque)
          Container(
            color: Colors.black,
            child: Center(
              child: Image.network(
                'https://images.unsplash.com/photo-1586528116311-ad8dd3c8317d?q=80&w=2000&auto=format&fit=crop',
                fit: BoxFit.cover,
                height: double.infinity,
              ),
            ),
          ),

          // 2. Painel de Configuração (Formulário)
          SafeArea(
            child: Container(
              margin: const EdgeInsets.only(top: 80, left: 16, right: 16),
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Configurar Operação', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Selecione o tipo de movimentação e o cliente responsável para iniciar o scanner.', 
                           style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 24),

                  // Seleção de Tipo
                  Row(
                    children: [
                      _buildTipoButton('Entrada', Icons.input, true),
                      const SizedBox(width: 16),
                      _buildTipoButton('Saída', Icons.output, false),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Campos de Input
                  const Text('CLIENTE / EMPRESA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
                  const SizedBox(height: 16),

                  const Text('LOTE / REFERÊNCIA (OPCIONAL)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(decoration: InputDecoration(hintText: 'Ex: LOT-2023-004', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
                  
                  const SizedBox(height: 24),

                  // Botão Iniciar
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Iniciar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // AppBar Customizada (Sobreposta)
          Positioned(
            top: 0, left: 0, right: 0,
            child: SafeArea(
              child: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary), onPressed: () => Navigator.pop(context)),
                title: const Text('PalletSort', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    ); 
  } 

  Widget _buildTipoButton(String label, IconData icon, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tipoOperacao = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.info.withOpacity(0.1) : Colors.transparent,
            border: Border.all(color: isSelected ? AppColors.info : AppColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? AppColors.info : AppColors.textSecondary),
              const SizedBox(height: 8),
              Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? AppColors.info : AppColors.textPrimary)),
            ],
          ),
        ),
      ),
    );
  }
} 