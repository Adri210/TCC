import 'package:flutter/material.dart'; 

// Import da nova tela de boas-vindas
import '../../../views/Welcome_view.dart'; 

import '../../../views/login_view.dart'; 
import '../../../views/dashboard_operador_view.dart'; 
import '../../../views/dashboard_admin_view.dart'; 
import '../../../views/dashboard_analise_view.dart'; // <-- IMPORT ADICIONADO
import '../../../views/historico_view.dart'; 
import '../../../views/detalhe_operacao_view.dart'; 
import '../../../views/configuracao_operacao_view.dart'; 
import '../../../views/scanner_view.dart'; 
import '../../../views/cadastro_operador_view.dart'; 
import '../../../views/cadastro_cd_view.dart'; 
import '../../../views/lista_operadores_view.dart'; 
import '../../../views/lista_cds_view.dart'; 
import '../../../views/perfil_view.dart'; 

class AppRoutes { 
  // Rota inicial adicionada
  static const String boasVindas = '/'; 
  
  static const String login = '/login'; 
  static const String dashboardOperador = '/dashboard-operador'; 
  static const String dashboardAdmin = '/dashboard-admin'; 
  static const String dashboardAnalise = '/dashboard-analise'; // <-- ROTA ADICIONADA
  static const String historico = '/historico'; 
  static const String detalheOperacao = '/detalhe-operacao'; 
  static const String configuracaoOperacao = '/configuracao-operacao'; 
  static const String scanner = '/scanner'; 
  static const String cadastroOperador = '/cadastro-operador'; 
  static const String cadastroCd = '/cadastro-cd'; 
  static const String listaOperadores = '/lista-operadores'; 
  static const String listaCds = '/lista-cds'; 
  static const String perfil = '/perfil'; 
} 
 
class AppRouter { 
  static Route<dynamic> onGenerateRoute(RouteSettings settings) { 
    switch (settings.name) { 
      // Roteamento para a tela de Boas-vindas
      case AppRoutes.boasVindas:
        return MaterialPageRoute(builder: (_) => const BoasVindasView());
        
      case AppRoutes.login: 
        return MaterialPageRoute(builder: (_) => const LoginView()); 
        
      case AppRoutes.dashboardOperador: 
        return MaterialPageRoute(builder: (_) => const DashboardOperadorView()); 
        
      case AppRoutes.dashboardAdmin: 
        return MaterialPageRoute(builder: (_) => const DashboardAdminView()); 

      case AppRoutes.dashboardAnalise: // <-- ROTEAMENTO ADICIONADO
        return MaterialPageRoute(builder: (_) => const DashboardAnaliseView()); 
        
      case AppRoutes.historico: 
        return MaterialPageRoute(builder: (_) => const HistoricoView()); 
        
      case AppRoutes.detalheOperacao: 
        final id = settings.arguments as String?; 
        return MaterialPageRoute(
          builder: (_) => DetalheOperacaoView(operacaoId: id)
        ); 
        
      case AppRoutes.configuracaoOperacao: 
        return MaterialPageRoute(builder: (_) => const ConfiguracaoOperacaoView()); 
        
      case AppRoutes.scanner: 
        return MaterialPageRoute(builder: (_) => const ScannerView()); 
        
      case AppRoutes.cadastroOperador: 
        return MaterialPageRoute(builder: (_) => const CadastroOperadorView()); 
        
      case AppRoutes.cadastroCd: 
        return MaterialPageRoute(builder: (_) => const CadastroCdView()); 
        
      case AppRoutes.listaOperadores: 
        return MaterialPageRoute(builder: (_) => const ListaOperadoresView()); 
        
      case AppRoutes.listaCds: 
        return MaterialPageRoute(builder: (_) => const ListaCdsView()); 
        
      case AppRoutes.perfil: 
        return MaterialPageRoute(builder: (_) => const PerfilView()); 
        
      default: 
        // Em caso de erro ou rota não encontrada, mandamos para o ínicio
        return MaterialPageRoute(builder: (_) => const BoasVindasView()); 
    } 
  } 
}