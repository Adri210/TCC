import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/constants/app_spacing.dart';
import 'package:palletsort/core/router/app_router.dart';
import 'package:palletsort/widgets/app_text_field.dart';
import 'package:palletsort/widgets/primary_button.dart';
import 'package:palletsort/view_models/cadastro_operador_view_model.dart';

class CadastroOperadorView extends StatefulWidget {
  const CadastroOperadorView({super.key});

  @override
  State<CadastroOperadorView> createState() => _CadastroOperadorViewState();
}

class _CadastroOperadorViewState extends State<CadastroOperadorView> {
  final CadastroOperadorViewModel _vm = CadastroOperadorViewModel();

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

  // Estilo padrão para os títulos/labels dos campos
  final TextStyle _labelStyle = const TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: Color(0xFF4A4A4A),
    letterSpacing: 0.5,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Fundo levemente cinza
      appBar: _buildAppBar(),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Título e Subtítulo da Tela
                const Text(
                  'Cadastro de\nOperadores',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Insira as informações básicas para registrar\num novo colaborador no sistema PalletSort.',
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

                // Mensagem de feedback do ViewModel (se houver)
                if (_vm.mensagem != null) ...[
                  Center(
                    child: Text(
                      _vm.mensagem!,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],

                // Botões de Ação
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(
                        color: Color(0xFF4A4A4A),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: PrimaryButton(
                    label: _vm.isSaving
                        ? 'Cadastrando...'
                        : 'Cadastrar Operador',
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
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF4A4A4A)),
        onPressed: () => Navigator.maybePop(context),
      ),
      title: RichText(
        text: const TextSpan(
          style: TextStyle(fontSize: 20, letterSpacing: -0.5),
          children: [
            TextSpan(
              text: 'Pallet',
              style: TextStyle(
                color: Color(0xFF003366),
                fontWeight: FontWeight.w900,
              ),
            ),
            TextSpan(
              text: 'Sort',
              style: TextStyle(
                color: Color(0xFF0056b3),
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
          _buildFieldLabel('NOME COMPLETO'),
          AppTextField(
            hint: 'Ex: Carlos Roberto Santos',
            onChanged: (v) => _vm.nome = v,
          ),
          const SizedBox(height: AppSpacing.md),

          _buildFieldLabel('ID DO FUNCIONÁRIO'),
          AppTextField(hint: 'PS-00000', onChanged: (v) => _vm.matricula = v),
          const SizedBox(height: AppSpacing.md),

          _buildFieldLabel('E-MAIL CORPORATIVO'),
          AppTextField(
            hint: 'nome@palletsort.com.br',
            keyboardType: TextInputType.emailAddress,
            onChanged: (v) => _vm.email = v,
          ),
          const SizedBox(height: AppSpacing.md),

          _buildFieldLabel('SETOR DESIGNADO'),
          _buildDropdown(
            hint: 'Selecione um setor',
            items: CadastroOperadorViewModel.setores,
            onChanged: _vm.setSetor,
          ),
          const SizedBox(height: AppSpacing.md),

          _buildFieldLabel('CENTRO DE DISTRIBUIÇÃO'),
          _buildDropdown(
            hint: 'Selecione o CD',
            items: _vm.centrosDistribuicao,
            onChanged: _vm.setCentroDistribuicao,
          ),
          const SizedBox(height: AppSpacing.md),

          _buildFieldLabel('NÍVEL DE ACESSO'),
          const SizedBox(height: 4),

          // Radio Option 1: Operador de Piso
          _buildAccessCard(
            title: 'Operador de Piso',
            subtitle: 'Acesso a tarefas de separação, carga e descarga.',
            value: 'piso',
            groupValue: _vm.nivelAcesso,
            onChanged: (val) {
              if (val != null) _vm.setNivelAcesso(val);
            },
          ),
          const SizedBox(height: AppSpacing.sm),

          // Radio Option 2: Administrador
          _buildAccessCard(
            title: 'Administrador',
            subtitle: 'Gestão completa de estoque, operadores e relatórios.',
            value: 'admin',
            groupValue: _vm.nivelAcesso,
            onChanged: (val) {
              if (val != null) _vm.setNivelAcesso(val);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        hintText: hint,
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
      items: items
          .map(
            (c) => DropdownMenuItem(
              value: c,
              child: Text(c, style: const TextStyle(fontSize: 14)),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildAccessCard({
    required String title,
    required String subtitle,
    required String value,
    required String groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    final bool isSelected = value == groupValue;

    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF0056b3) : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Radio<String>(
              value: value,
              // TODO: Migrar para RadioGroup quando o Flutter minimo do
              // projeto for atualizado.
              // ignore: deprecated_member_use
              groupValue: groupValue,
              // ignore: deprecated_member_use
              onChanged: onChanged,
              activeColor: const Color(0xFF0056b3),
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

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
        content: Text(_vm.mensagem ?? 'Operador cadastrado.'),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.pop(context, true);
  }
}
