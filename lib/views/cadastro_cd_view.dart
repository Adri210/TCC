import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_spacing.dart';
import 'package:palletsort/core/router/app_router.dart';

import 'package:palletsort/widgets/app_text_field.dart';
import 'package:palletsort/widgets/primary_button.dart';
import 'package:palletsort/view_models/cadastro_cd_view_model.dart';

class CadastroCdView extends StatefulWidget {
  const CadastroCdView({super.key});

  @override
  State<CadastroCdView> createState() => _CadastroCdViewState();
}

class _CadastroCdViewState extends State<CadastroCdView> {
  final CadastroCdViewModel _vm = CadastroCdViewModel();

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  // Estilo padrão para as labels do formulário
  final TextStyle _labelStyle = const TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: Color(0xFF4A4A4A),
    letterSpacing: 0.5,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF5F7FA,
      ), // Cor de fundo levemente azulada/cinza
      appBar: _buildAppBar(),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Títulos da página
                const Text(
                  'Novo Centro de Distribuição',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Insira os dados técnicos para o registro da nova\nunidade operacional.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B6B6B),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Card do Formulário
                _buildFormCard(),

                const SizedBox(height: AppSpacing.lg),

                // Card do Mapa
                _buildMapCard(),

                const SizedBox(height: AppSpacing.lg),

                if (_vm.mensagem != null) ...[
                  Center(
                    child: Text(
                      _vm.mensagem!,
                      style: const TextStyle(
                        color: Color(0xFF0056B3),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],

                // Botões de Ação
                Center(
                  child: TextButton(
                    onPressed: () {
                      // Ação de cancelar
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(
                        color: Color(0xFF4A4A4A),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: PrimaryButton(
                    label: _vm.isSaving ? 'Cadastrando...' : 'Cadastrar Centro',
                    onPressed: _vm.isSaving ? null : _submit,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- COMPONENTES DA TELA ---

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: const IconThemeData(color: Color(0xFF4A4A4A)),
      title: RichText(
        text: const TextSpan(
          style: TextStyle(fontSize: 20, letterSpacing: -0.5),
          children: [
            TextSpan(
              text: 'Pallet',
              style: TextStyle(
                color: Color(0xFF003366), // Azul escuro
                fontWeight: FontWeight.w900,
              ),
            ),
            TextSpan(
              text: 'Sort',
              style: TextStyle(
                color: Color(0xFF0056b3), // Azul claro
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.account_circle_outlined,
            color: Color(0xFF0056b3),
            size: 26,
          ),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.perfil),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel('NOME DO CENTRO DE DISTRIBUIÇÃO'),
          AppTextField(
            hint: 'Ex: CD São Paulo Sul',
            onChanged: (v) => _vm.nome = v,
          ),
          const SizedBox(height: AppSpacing.md),

          _buildFieldLabel('CÓDIGO INTERNO'),
          AppTextField(
            hint: 'Ex: SP-S-001',
            onChanged: (v) => _vm.codigoInterno = v,
          ),
          const SizedBox(height: AppSpacing.md),

          _buildFieldLabel('CAPACIDADE DE PALETES'),
          AppTextField(
            hint: 'Qtd. Máxima',
            keyboardType: TextInputType.number,
            onChanged: (v) => _vm.capacidade = v,
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: Divider(color: Colors.grey.shade200, height: 1),
          ),

          _buildFieldLabel('ENDEREÇO COMPLETO'),
          AppTextField(
            hint: 'Rua, Número, Bairro',
            onChanged: (v) => _vm.endereco = v,
          ),
          const SizedBox(height: AppSpacing.md),

          _buildFieldLabel('CIDADE'),
          AppTextField(hint: 'Cidade', onChanged: (v) => _vm.cidade = v),
          const SizedBox(height: AppSpacing.md),

          _buildFieldLabel('ESTADO (UF)'),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              hintText: 'Selecione',
              hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
            items: const [
              DropdownMenuItem(value: 'SP', child: Text('SP')),
              DropdownMenuItem(value: 'PR', child: Text('PR')),
              // Adicione outros estados
            ],
            onChanged: (v) {
              if (v != null) _vm.uf = v;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMapCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FC), // Fundo leve para o header do mapa
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          // Header do Mapa
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const Icon(Icons.map_outlined, color: Color(0xFF0056b3)),
                const SizedBox(width: 8),
                Text(
                  'Visualização de Localização',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey.shade900,
                  ),
                ),
              ],
            ),
          ),
          // Área da Imagem do Mapa
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(11),
              bottomRight: Radius.circular(11),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF12305F), Color(0xFF2563EB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(
                    Icons.warehouse_outlined,
                    color: Colors.white54,
                    size: 88,
                  ),
                ),
                // Botão sobreposto
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'Insira o endereço para localizar',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper para criar as labels com o mesmo estilo da imagem
  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: _labelStyle),
    );
  }

  Future<void> _submit() async {
    final saved = await _vm.salvar();
    if (!mounted || !saved) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_vm.mensagem ?? 'Centro cadastrado.'),
        backgroundColor: const Color(0xFF059669),
      ),
    );
    Navigator.pop(context, true);
  }
}
