import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/constants/app_spacing.dart';
import 'package:palletsort/core/router/app_router.dart';
import 'package:palletsort/view_models/login_view_model.dart'; // Importe o ViewModel

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _twoFaController =
      TextEditingController(); // Novo controlador para o 2FA

  // Instância do ViewModel
  final LoginViewModel _viewModel = LoginViewModel();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    // Ouve as mudanças de estado para exibir mensagens de erro
    _viewModel.addListener(() {
      if (_viewModel.errorMessage != null && !_viewModel.isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_viewModel.errorMessage!),
            backgroundColor: Colors.redAccent,
          ),
        );
        _viewModel.errorMessage = null; // Limpa após exibir
      }
    });
  }

  void _handleAction() async {
    // Se está na etapa do 2FA
    if (_viewModel.requires2FA) {
      final role = await _viewModel.confirm2FA(_twoFaController.text.trim());
      if (role != null && role != 'error' && mounted) {
        if (role == 'admin') {
          Navigator.pushReplacementNamed(context, AppRoutes.dashboardAdmin);
        } else {
          Navigator.pushReplacementNamed(context, AppRoutes.dashboardOperador);
        }
      }
    }
    // Se está na etapa inicial de Login
    else {
      final String id = _idController.text.trim().toUpperCase();
      if (id.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor, insira um ID de acesso válido.'),
          ),
        );
        return;
      }
      await _viewModel.login(id, _passwordController.text);
    }
  }

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    _twoFaController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Usamos ListenableBuilder para reconstruir a tela quando o ViewModel mudar (ex: Loading ou troca de etapa)
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF7F9FC),
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(flex: 1),

                        // 1. Logo
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF33C0FF), Color(0xFF007AFF)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF007AFF,
                                ).withValues(alpha: 0.3),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.view_in_ar_outlined,
                            color: Colors.white,
                            size: 54,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // 2. Título
                        RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                            children: [
                              TextSpan(
                                text: 'Pallet',
                                style: TextStyle(color: Color(0xFF0047B3)),
                              ),
                              TextSpan(
                                text: 'Sort',
                                style: TextStyle(color: Color(0xFF0099FF)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),

                        // 3. Subtítulo
                        const Text(
                          'Identifique e gerencie pallets com\nprecisão e eficiência',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),

                        const Spacer(flex: 1),

                        // 4. Card do Formulário
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.border.withValues(alpha: 0.5),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _viewModel.requires2FA
                                    ? 'Verificação de Segurança'
                                    : 'Entrar no PalletSort',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _viewModel.requires2FA
                                    ? _twoFactorInstructions
                                    : 'Insira suas credenciais logísticas',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // Exibe campos de Login SE NÃO precisar de 2FA
                              if (!_viewModel.requires2FA) ...[
                                const Text(
                                  'Identificação do operador',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _idController,
                                  enabled: !_viewModel.isLoading,
                                  decoration: _inputDecoration(
                                    'Ex: OP-0024',
                                    Icons.person_outline,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),

                                const Text(
                                  'Senha',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  enabled: !_viewModel.isLoading,
                                  decoration:
                                      _inputDecoration(
                                        '••••••••',
                                        Icons.lock_outline,
                                      ).copyWith(
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                          ),
                                          onPressed: () => setState(
                                            () => _obscurePassword =
                                                !_obscurePassword,
                                          ),
                                        ),
                                      ),
                                ),
                              ]
                              // Exibe apenas o campo 2FA SE precisar validar
                              else ...[
                                const Text(
                                  'Código 2FA',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _twoFaController,
                                  enabled: !_viewModel.isLoading,
                                  keyboardType: TextInputType.number,
                                  decoration: _inputDecoration(
                                    '000000',
                                    Icons.security,
                                  ),
                                ),
                                if (_viewModel.debug2FACode
                                    case final code?) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(
                                      AppSpacing.sm,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'Código temporário de demonstração: $code',
                                      style: const TextStyle(
                                        color: AppColors.primaryDark,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ],

                              const SizedBox(height: AppSpacing.lg),

                              // Botão Entrar / Validar
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                  onPressed: _viewModel.isLoading
                                      ? null
                                      : _handleAction,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF007AFF),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: _viewModel.isLoading
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(
                                          _viewModel.requires2FA
                                              ? 'Verificar e Entrar'
                                              : 'Entrar',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(flex: 2),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) =>
      InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF007AFF), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
      );

  String get _twoFactorInstructions {
    final destination = _viewModel.deliveryDestination;
    if (_viewModel.deliveryMethod == 'email' && destination != null) {
      return 'Digite o código enviado para $destination. Ele expira em 5 minutos.';
    }
    return 'Digite o código temporário para concluir o acesso.';
  }
}
