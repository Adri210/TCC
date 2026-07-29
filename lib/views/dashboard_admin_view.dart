import 'package:flutter/material.dart'; 
import 'package:palletsort/core/constants/app_colors.dart'; 
import 'package:palletsort/core/constants/app_spacing.dart'; 
import 'package:palletsort/core/router/app_router.dart'; 
import 'package:palletsort/widgets/operacao_tile.dart'; 
import 'package:palletsort/view_models/dashboard_admin_view_model.dart'; 

class DashboardAdminView extends StatelessWidget { 
  const DashboardAdminView({super.key}); 

  @override 
  Widget build(BuildContext context) { 
    final vm = DashboardAdminViewModel(); 
    
    return Scaffold( 
      backgroundColor: AppColors.background,
      
      // 1. Menu Lateral (Drawer) do Administrador
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppColors.primary, 
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.shield_outlined, color: Colors.white, size: 32),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textSecondary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  'Administrador',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  'Admin Geral',
                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 24),
              
              const Divider(color: AppColors.border),
              const SizedBox(height: 8),

              // Menu: Início (AGORA É O ITEM ATIVO)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: ListTile(
                  leading: const Icon(Icons.home_outlined, color: Colors.white),
                  title: const Text('Início', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  onTap: () => Navigator.pop(context), // Já estamos no Início, apenas fecha
                ),
              ),

              // Menu: Dashboard (Análise - AGORA REDIRECIONA PARA A TELA DE ANÁLISE)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: ListTile(
                  leading: const Icon(Icons.dashboard, color: AppColors.textSecondary),
                  title: const Text('Dashboard', style: TextStyle(color: AppColors.textSecondary)),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.dashboardAnalise); // Rota atualizada
                  },
                ),
              ),

              // Menu: Histórico
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: ListTile(
                  leading: const Icon(Icons.history, color: AppColors.textSecondary),
                  title: const Text('Histórico', style: TextStyle(color: AppColors.textSecondary)),
                  onTap: () {
                    Navigator.pop(context); 
                    Navigator.pushNamed(context, AppRoutes.historico);
                  },
                ),
              ),
              
              // Menu: CDs
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: ListTile(
                  leading: const Icon(Icons.domain, color: AppColors.textSecondary),
                  title: const Text('CDs', style: TextStyle(color: AppColors.textSecondary)),
                  onTap: () {
                    Navigator.pop(context); 
                    Navigator.pushNamed(context, AppRoutes.listaCds);
                  },
                ),
              ),

              // Menu: Operadores
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: ListTile(
                  leading: const Icon(Icons.badge_outlined, color: AppColors.textSecondary),
                  title: const Text('Operadores', style: TextStyle(color: AppColors.textSecondary)),
                  onTap: () {
                    Navigator.pop(context); 
                    Navigator.pushNamed(context, AppRoutes.listaOperadores);
                  },
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Divider(color: AppColors.border),
              ),

              // Menu: Perfil
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: ListTile(
                  leading: const Icon(Icons.person_outline, color: AppColors.textSecondary),
                  title: const Text('Perfil', style: TextStyle(color: AppColors.textSecondary)),
                  onTap: () {
                    Navigator.pop(context); 
                    Navigator.pushNamed(context, AppRoutes.perfil);
                  },
                ),
              ),
              
              const Spacer(),
              const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Text('v2.4.0', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),

      // ... O RESTANTE DO CÓDIGO PERMANECE IGUAL (AppBar, FloatingActionButton, Body) ...
      // 2. AppBar Customizada
      appBar: AppBar( 
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            children: [
              TextSpan(text: 'Pallet', style: TextStyle(color: AppColors.primaryDark)),
              TextSpan(text: 'Sort', style: TextStyle(color: AppColors.info)),
            ],
          ),
        ), 
        actions: [ 
          IconButton( 
            icon: const Icon(Icons.dark_mode_outlined, color: AppColors.textSecondary), 
            onPressed: () {}, 
          ), 
          IconButton( 
            icon: const Icon(Icons.person_outline, color: AppColors.textSecondary), 
            onPressed: () => Navigator.pushNamed(context, AppRoutes.perfil), 
          ), 
          const SizedBox(width: 8),
        ], 
      ), 

      // 3. Botão Flutuante (Scanner)
      floatingActionButton: SizedBox(
        width: 72,
        height: 72,
        child: FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.scanner),
          backgroundColor: AppColors.primaryDark, 
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.qr_code_scanner, color: Colors.white, size: 28),
              SizedBox(height: 2),
              Text('Scan', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),

      // 4. Corpo da tela
      body: SingleChildScrollView( 
        padding: const EdgeInsets.all(AppSpacing.md), 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [ 
            const SizedBox(height: 16),
            
            // Cabeçalho Visão Geral
            const Text('Visão Geral', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            const Text('Resumo operacional de hoje.', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            
            // Cards de Métricas
            ...vm.metricas.map((m) {
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: m.cor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(m.icone, color: m.cor, size: 28),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      m.titulo,
                      style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      m.valor,
                      style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: AppColors.textPrimary, height: 1.1),
                    ),
                  ],
                ),
              );
            }),
            
            const SizedBox(height: 24),
            
            // Título Últimas Verificações
            Row( 
              mainAxisAlignment: MainAxisAlignment.spaceBetween, 
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [ 
                const Text('Últimas Verificações', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)), 
                GestureDetector( 
                  onTap: () => Navigator.pushNamed(context, AppRoutes.historico), 
                  child: const Text('Ver todos', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)), 
                ), 
              ], 
            ), 
            const SizedBox(height: 16),

            // Lista de Operações Recentes
            ...vm.operacoesRecentes.map((o) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OperacaoTile(operacao: o),
            )), 
            
            // Espaço extra no final para o botão flutuante não tampar o último item
            const SizedBox(height: 80),
          ], 
        ), 
      ), 
    ); 
  } 
}