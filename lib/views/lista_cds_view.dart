import 'package:flutter/material.dart'; 
import 'package:palletsort/core/constants/app_colors.dart'; 
import 'package:palletsort/core/constants/app_spacing.dart'; 
import 'package:palletsort/core/router/app_router.dart'; 
import 'package:palletsort/view_models/lista_cds_view_model.dart'; 

class ListaCdsView extends StatelessWidget { 
  const ListaCdsView({super.key}); 

  @override 
  Widget build(BuildContext context) { 
    final vm = ListaCdsViewModel(); 
    
    return Scaffold( 
      backgroundColor: AppColors.background ?? Colors.grey[50], // Fundo claro do app
      
      // 1. AppBar padronizada
      appBar: AppBar( 
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: AppColors.textPrimary),
          onPressed: () => Navigator.maybePop(context), // Ajuste caso use o Drawer
        ),
        title: RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            children: [
              TextSpan(text: 'Pallet', style: TextStyle(color: AppColors.primaryDark)),
              TextSpan(text: 'Sort', style: TextStyle(color: AppColors.info ?? Colors.blue)),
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
      
      // 2. Botão Flutuante (Novo Design)
      floatingActionButton: SizedBox(
        width: 64,
        height: 64,
        child: FloatingActionButton(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.cadastroCd),
          backgroundColor: AppColors.primary ?? const Color(0xFF005AC1),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 32),
        ),
      ),

      // 3. Corpo da Tela
      body: Column(
        children: [
          // Campo de Busca e Filtro
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border ?? Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.grey),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Buscar por nome, cidade ou código...',
                        hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.tune, color: AppColors.primary),
                    onPressed: () {
                      // Ação do filtro
                    },
                  ),
                ],
              ),
            ),
          ),

          // Lista de CDs
          Expanded(
            child: ListView.separated( 
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm), 
              itemCount: vm.cds.length, 
              separatorBuilder: (_, _) => const SizedBox(height: 16), 
              itemBuilder: (context, i) { 
                final c = vm.cds[i]; 
                
                return Container( 
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border ?? Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Cabeçalho do Card (Ícone + ID)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: (AppColors.primary ?? Colors.blue).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.location_on_outlined, color: AppColors.primary),
                          ),
                          Text(
                            'ID: ${c.id}', 
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Nome e Localização
                      Text(
                        c.nome, 
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.near_me_outlined, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Text(
                            '${c.cidade} - ${c.uf}', 
                            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),
                      
                      // Rodapé (Operadores e Ações)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'OPERADORES', 
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '42', // Substitua por c.operadoresCount ou similar caso exista no ViewModel
                                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, color: AppColors.textSecondary), 
                                onPressed: () {
                                  // Ação de editar
                                }
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.textSecondary), 
                                onPressed: () {
                                  // Ação de deletar
                                }
                              ),
                            ],
                          )
                        ],
                      )
                    ],
                  ),
                ); 
              }, 
            ),
          ),
          
          // Espaçamento final para o FAB não cobrir conteúdo
          const SizedBox(height: 80),
        ],
      ), 
    ); 
  } 
}