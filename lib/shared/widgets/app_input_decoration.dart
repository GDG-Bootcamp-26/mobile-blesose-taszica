import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

InputDecoration appInputDecoration(
  ColorScheme cs, {
  required String hint,
  Widget? prefix,
  Widget? suffix,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    prefixIcon: prefix,
    suffixIcon: suffix,
    filled: true,
    fillColor: cs.surface,
    enabledBorder: border(cs.onSurface.withValues(alpha: 0.12)),
    focusedBorder: border(AppColors.coral, 1.5),
    errorBorder: border(Colors.redAccent),
    focusedErrorBorder: border(Colors.redAccent, 1.5),
  );
}
