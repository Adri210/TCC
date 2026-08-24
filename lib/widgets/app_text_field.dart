import 'package:flutter/material.dart';
import 'package:palletsort/core/constants/app_typography.dart';

class AppTextField extends StatelessWidget {
  final String? label; // 1. Alterado de String para String? (opcional)
  final String? hint;
  final bool obscure;
  final TextInputType keyboardType;
  final ValueChanged<String>? onChanged;

  const AppTextField({
    super.key,
    this.label, // 2. Removido o 'required'
    this.hint,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 3. Verifica se a label existe e não está vazia antes de renderizar
        if (label != null && label!.isNotEmpty) ...[
          Text(label!, style: AppTypography.caption),
          const SizedBox(height: 4),
        ],
        TextField(
          obscureText: obscure,
          keyboardType: keyboardType,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            // Adicionei bordas arredondadas e estilização básica para
            // bater com o design, caso não esteja fazendo isso no seu tema global
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}
