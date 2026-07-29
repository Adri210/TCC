import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/constants/app_spacing.dart';

class PerfilView extends StatefulWidget {
  const PerfilView({super.key});

  @override
  State<PerfilView> createState() => _PerfilViewState();
}

class _PerfilViewState extends State<PerfilView> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            children: [
              TextSpan(text: 'Pallet', style: TextStyle(color: AppColors.primaryDark)),
              TextSpan(text: 'Sort', style: TextStyle(color: AppColors.info)),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            // 1. Card do Usuário
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      const CircleAvatar(radius: 50, backgroundImage: NetworkImage('https://i.pravatar.cc/150')),
                      Positioned(
                        bottom: 0, right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                          child: const Icon(Icons.edit, color: Colors.white, size: 16),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Operador Logístico', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _badge(Icons.badge_outlined, 'ID: #4492'),
                      const SizedBox(width: 8),
                      _badge(Icons.location_on_outlined, 'Setor A-12'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFD97706), borderRadius: BorderRadius.circular(20)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [Icon(Icons.check_circle_outline, color: Colors.white, size: 16), SizedBox(width: 4), Text('Status: Ativo', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // 2. Card Conta e Segurança
            _buildSection(
              title: 'Conta e Segurança',
              icon: Icons.shield_outlined,
              children: [
                _buildListTile(Icons.person_outline, 'Dados Pessoais', 'Atualizar informações de contato'),
                _buildListTile(Icons.lock_outline, 'Segurança', 'Senhas e autenticação'),
                _buildListTile(Icons.history, 'Histórico de Acessos', 'Últimos logins e dispositivos'),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // 3. Card Preferências
            _buildSection(
              title: 'Preferências',
              icon: Icons.tune,
              children: [
                ListTile(
                  leading: const Icon(Icons.language, color: AppColors.textSecondary),
                  title: const Text('Idioma'),
                  trailing: const Text('Português (BR)', style: TextStyle(color: AppColors.textSecondary)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined, color: AppColors.textSecondary),
                  title: const Text('Tema Escuro'),
                  value: isDarkMode,
                  onChanged: (val) => setState(() => isDarkMode = val),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // 4. Botão Sair
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.logout, color: Color(0xFFDC2626)),
              label: const Text('Sair do Sistema', style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                side: const BorderSide(color: Color(0xFFFECACA)),
                backgroundColor: const Color(0xFFFEE2E2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
    child: Row(children: [Icon(icon, size: 14, color: AppColors.textSecondary), const SizedBox(width: 4), Text(text, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))]),
  );

  Widget _buildSection({required String title, required IconData icon, required List<Widget> children}) => Container(
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
    child: Column(
      children: [
        Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Row(children: [Icon(icon, color: AppColors.primary), const SizedBox(width: 8), Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))])),
        const Divider(height: 1),
        ...children
      ],
    ),
  );

  Widget _buildListTile(IconData icon, String title, String subtitle) => ListTile(
    leading: Icon(icon, color: AppColors.textSecondary),
    title: Text(title),
    subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
    trailing: const Icon(Icons.chevron_right),
  );
}