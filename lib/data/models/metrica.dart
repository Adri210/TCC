import 'package:flutter/material.dart'; 

class Metrica { 
  final String titulo; 
  final String valor; 
  final IconData icone; // Adicionado para receber os ícones do mock
  final String? delta; 
  final Color cor; 

  Metrica({ 
    required this.titulo, 
    required this.valor, 
    required this.icone, // Adicionado como obrigatório
    this.delta, 
    required this.cor, 
  }); 
}