import 'package:flutter/material.dart';

class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final Color? background;
  final double size;
  final double padding;

  const IconBadge({
    super.key,
    required this.icon,
    this.color,
    this.background,
    this.size = 20,
    this.padding = 10,
  });

  @override
  Widget build(BuildContext context) {
    final bg = background ?? const Color(0xFFFF6B35);
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            bg,
            bg.withValues(alpha: 0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        icon,
        size: size,
        color: color ?? Colors.white,
      ),
    );
  }
}
