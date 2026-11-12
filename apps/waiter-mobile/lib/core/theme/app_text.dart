import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Text styles repeated across screens. The others belong to each component.
abstract final class AppText {
  /// Footers and auxiliary information, such as times and short notices.
  static const caption = TextStyle(fontSize: 13, color: AppColors.muted);

  /// Second line of list items, such as prices and counts.
  static const secondary = TextStyle(fontSize: 14, color: AppColors.muted);

  /// Text typed into the large fields.
  static const input = TextStyle(fontSize: 18, fontWeight: FontWeight.w500);
}
