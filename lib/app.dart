import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_theme.dart';
import 'package:palletsort/core/router/app_router.dart';

class PalletSortApp extends StatelessWidget {
  const PalletSortApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PalletSort',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.boasVindas,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
