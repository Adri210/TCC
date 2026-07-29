import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_colors.dart';
import 'package:palletsort/core/router/app_router.dart';

class AdminNavDrawer extends StatelessWidget {
  const AdminNavDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppColors.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: const [
                Icon(Icons.admin_panel_settings, color: Colors.white, size: 48),
                SizedBox(height: 8),
                Text(
                  'PalletSort Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pop(context); // Apenas fecha o menu, pois já estamos no Dashboard
            },
          ),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Operadores'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.listaOperadores);
            },
          ),
          ListTile(
            leading: const Icon(Icons.warehouse_outlined),
            title: const Text('Centros de Distribuição'),
            onTap: () {
              Navigator.pop(context);
              // Certifique-se de que essa rota de listar CDs existe no seu app_router.dart
              Navigator.pushNamed(context, AppRoutes.listaCds); 
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Histórico'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.historico);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.danger),
            title: const Text('Sair', style: TextStyle(color: AppColors.danger)),
            onTap: () {
              // Limpa a pilha de navegação e volta para a tela de Login
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}