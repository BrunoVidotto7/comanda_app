import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Error from an action, announced by the screen reader as soon as it appears.
class InlineErrorText extends StatelessWidget {
  const InlineErrorText(
    this.message, {
    this.textAlign = TextAlign.center,
    this.fontSize = 15,
    super.key,
  });

  final String message;
  final TextAlign textAlign;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Text(
        message,
        textAlign: textAlign,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// Notice for an empty list or missing content.
class EmptyMessage extends StatelessWidget {
  const EmptyMessage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 16, color: AppColors.muted),
    );
  }
}
