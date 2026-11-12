import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Estilos de texto que se repetem entre as telas. Os demais são próprios
/// de cada componente.
abstract final class AppText {
  /// Rodapés e informações auxiliares, como horários e avisos curtos.
  static const caption = TextStyle(fontSize: 13, color: AppColors.muted);

  /// Segunda linha de itens de lista, como preços e contagens.
  static const secondary = TextStyle(fontSize: 14, color: AppColors.muted);

  /// Texto digitado nos campos grandes.
  static const input = TextStyle(fontSize: 18, fontWeight: FontWeight.w500);
}
