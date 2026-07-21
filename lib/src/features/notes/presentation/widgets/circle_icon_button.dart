import 'package:flutter/material.dart';

import 'package:notes/src/theme/app_colors.dart';

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.background = AppColors.surface,
    this.borderColor = AppColors.borderStrong,
    this.iconColor = AppColors.textPrimary,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color background;
  final Color borderColor;
  final Color iconColor;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          border: filled ? null : Border.all(color: borderColor),
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }
}
