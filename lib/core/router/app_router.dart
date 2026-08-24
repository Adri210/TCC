import 'package:flutter/material.dart';
import 'package:palletsort/views/cadastro_cd_view.dart';
import 'package:palletsort/views/cadastro_operador_view.dart';
import 'package:palletsort/views/configuracao_operacao_view.dart';
import 'package:palletsort/views/dashboard_admin_view.dart';
import 'package:palletsort/views/dashboard_analise_view.dart';
import 'package:palletsort/views/dashboard_operador_view.dart';
import 'package:palletsort/views/detalhe_operacao_view.dart';
import 'package:palletsort/views/historico_view.dart';
import 'package:palletsort/views/lista_cds_view.dart';
import 'package:palletsort/views/lista_operadores_view.dart';
import 'package:palletsort/views/login_view.dart';
import 'package:palletsort/views/perfil_view.dart';
import 'package:palletsort/views/scanner_view.dart';
import 'package:palletsort/views/welcome_view.dart';

class AppRoutes {
  static const String boasVindas = '/';

  static const String login = '/login';
  static const String dashboardOperador = '/dashboard-operador';
  static const String dashboardAdmin = '/dashboard-admin';
  static const String dashboardAnalise = '/dashboard-analise';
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
      case AppRoutes.boasVindas:
        return MaterialPageRoute(builder: (_) => const BoasVindasView());

      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginView());

      case AppRoutes.dashboardOperador:
        return MaterialPageRoute(builder: (_) => const DashboardOperadorView());

      case AppRoutes.dashboardAdmin:
        return MaterialPageRoute(builder: (_) => const DashboardAdminView());

      case AppRoutes.dashboardAnalise:
        return MaterialPageRoute(builder: (_) => const DashboardAnaliseView());

      case AppRoutes.historico:
        return MaterialPageRoute(builder: (_) => const HistoricoView());

      case AppRoutes.detalheOperacao:
        final id = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => DetalheOperacaoView(operacaoId: id),
        );

      case AppRoutes.configuracaoOperacao:
        return MaterialPageRoute(
          builder: (_) => const ConfiguracaoOperacaoView(),
        );

      case AppRoutes.scanner:
        final operationId = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => ScannerView(operationId: operationId),
        );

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
        return MaterialPageRoute(builder: (_) => const BoasVindasView());
    }
  }
}
