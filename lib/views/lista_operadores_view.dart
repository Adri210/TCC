import 'package:flutter/material.dart'; 
import 'package:palletsort/core/constants/app_colors.dart'; 
import 'package:palletsort/core/constants/app_spacing.dart'; 
import 'package:palletsort/core/router/app_router.dart'; 
import 'package:palletsort/view_models/lista_operadores_view_model.dart'; 

class ListaOperadoresView extends StatelessWidget { 
  const ListaOperadoresView({super.key}); 

  @override 
  Widget build(BuildContext context) { 
    final vm = ListaOperadoresViewModel(); 
    
    return Scaffold( 
      backgroundColor: const Color(0xFFF5F7FA), // Fundo azul claro/cinza
      appBar: _buildAppBar(), 
      body: Column(
        children: [
          // Barra de Pesquisa fixa no topo
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: _buildSearchBar(),
          ),
          
          // Lista de Operadores
          Expanded(
            child: ListView.separated( 
              padding: const EdgeInsets.only(
                left: AppSpacing.md, 
                right: AppSpacing.md, 
                bottom: 80, // Espaço extra para não ficar escondido atrás do FAB
              ), 
              itemCount: vm.operadores.length, 
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md), 
              itemBuilder: (context, i) { 
                final o = vm.operadores[i]; 
                return _buildOperadorCard(o);
              }, 
            ),
          ),
        ],
      ),
      // Botão Flutuante (FAB)
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.cadastroOperador),
        backgroundColor: const Color(0xFF0056b3), // Azul primário do design
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    ); 
  } 

  // --- COMPONENTES VISUAIS ---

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
          icon: const Icon(Icons.dark_mode_outlined, size: 22),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(
            Icons.account_circle_outlined,
            color: Color(0xFF0056b3),
            size: 26,
          ),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Buscar por nome, cidade ou código...',
          hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: const Icon(Icons.tune, color: Color(0xFF0056b3)), // Ícone de filtro azul
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildOperadorCard(dynamic o) {
    // Tratativa visual para a tag de status baseado na imagem
    // Como a imagem mostra "ATIVO" e "EM PAUSA", estamos adaptando a variável booleana
    final bool isAtivo = o.ativo; 
    final Color badgeBgColor = isAtivo ? Colors.green.shade50 : Colors.orange.shade50;
    final Color badgeTextColor = isAtivo ? Colors.green.shade700 : Colors.orange.shade700;
    final String badgeText = isAtivo ? 'ATIVO' : 'EM PAUSA';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabeçalho do Card (Nome, Matrícula e Badge)
          // A foto foi removida deste Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dados Principais
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o.nome,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      o.matricula, // Ex: PS-0001
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0056b3),
                      ),
                    ),
                  ],
                ),
              ),
              // Badge de Status
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBgColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: badgeTextColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),

          // Informações de Setor e CD
          _buildDetailRow('Setor:', 'Triagem Automática'), // Adicione `o.setor` aqui se existir no Model
          const SizedBox(height: 8),
          _buildDetailRow('CD:', o.cdId),

          const SizedBox(height: 16),
          Divider(color: Colors.grey.shade200, height: 1),
          const SizedBox(height: 12),

          // Botões de Ação (Editar e Excluir)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () {}, // Ação de editar
                child: Icon(Icons.edit_outlined, color: Colors.grey.shade700, size: 22),
              ),
              const SizedBox(width: 16),
              InkWell(
                onTap: () {}, // Ação de deletar
                child: Icon(Icons.delete_outline, color: Colors.grey.shade700, size: 22),
              ),
            ],
          )
        ],
      ),
    );
  }

  // Linha de detalhe formatada (Chave à esquerda, Valor à direita)
  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}