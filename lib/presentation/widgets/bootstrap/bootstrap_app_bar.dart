import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class BootstrapAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool centerTitle;
  final VoidCallback? onBack;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double elevation;

  const BootstrapAppBar({
    super.key,
    required this.title,
    this.actions,
    this.centerTitle = true,
    this.onBack,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 0,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final resolvedBackgroundColor = backgroundColor ?? AppColors.surface;
    final resolvedForegroundColor = foregroundColor ?? AppColors.textPrimary;

    return AppBar(
      backgroundColor: resolvedBackgroundColor,
      foregroundColor: resolvedForegroundColor,
      elevation: elevation,
      centerTitle: centerTitle,
      leading: onBack != null
          ? IconButton(
              onPressed: onBack,
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: resolvedForegroundColor,
                  size: 18,
                ),
              ),
            )
          : null,
      title: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: resolvedForegroundColor,
        ),
      ),
      actions: actions,
    );
  }
}
