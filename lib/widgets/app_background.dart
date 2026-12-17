import 'package:flutter/material.dart';

// Le fond de toute l'app : un dégradé doux + des "taches" de couleur floues.
// Il est placé derrière toutes les pages (voir main.dart, builder:).
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        // 1. Dégradé de fond
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [Color(0xFF0E0C1D), Color(0xFF16122B), Color(0xFF1D1130)]
                    : const [Color(0xFFF4F2FF), Color(0xFFF9F5FF), Color(0xFFFFF1F5)],
              ),
            ),
          ),
        ),
        // 2. Taches de couleur (dégradés radiaux)
        _blob(
          top: -120,
          left: -80,
          size: 340,
          color: const Color(0xFF6366F1).withValues(alpha: isDark ? 0.30 : 0.18),
        ),
        _blob(
          top: 260,
          right: -140,
          size: 380,
          color: const Color(0xFFEC4899).withValues(alpha: isDark ? 0.22 : 0.14),
        ),
        _blob(
          bottom: -160,
          left: -60,
          size: 360,
          color: const Color(0xFF22D3EE).withValues(alpha: isDark ? 0.16 : 0.12),
        ),
        // 3. Le contenu de l'app
        Positioned.fill(child: child),
      ],
    );
  }

  Widget _blob({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double size,
    required Color color,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color, color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}
