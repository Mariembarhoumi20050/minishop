import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Toutes les couleurs, polices et styles de l'app au même endroit.
// Polices : "Outfit" pour les titres, "Plus Jakarta Sans" pour le texte.
class AppTheme {
  static const Color seed = Color(0xFF4F46E5); // indigo
  static const Color accent = Color(0xFFFF5A7A); // corail (promos)
  static const Color gold = Color(0xFFFFB547); // étoiles

  // Dégradé principal (bannière, boutons spéciaux)
  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFFEC4899)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  // Couleur des cartes : blanc légèrement transparent (effet verre)
  static Color cardColor(BuildContext context) => _isDark(context)
      ? const Color(0xFF1C1A2E).withValues(alpha: 0.92)
      : Colors.white.withValues(alpha: 0.92);

  // Ombre douce et colorée sous les cartes
  static List<BoxShadow> softShadow(BuildContext context) => _isDark(context)
      ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ]
      : [
          BoxShadow(
            color: const Color(0xFF4F46E5).withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ];

  // Police des titres
  static TextStyle title({double size = 22, Color? color}) => GoogleFonts.outfit(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.3,
      );

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final cs = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      primary: isDark ? const Color(0xFF8B85FF) : seed,
    );
    final base = ThemeData(colorScheme: cs, useMaterial3: true);
    final card = isDark ? const Color(0xFF1C1A2E) : Colors.white;

    // Texte en Plus Jakarta Sans, grands titres en Outfit
    final body = GoogleFonts.plusJakartaSansTextTheme(base.textTheme);
    final text = body.copyWith(
      displayLarge: GoogleFonts.outfit(textStyle: body.displayLarge),
      displayMedium: GoogleFonts.outfit(textStyle: body.displayMedium),
      displaySmall: GoogleFonts.outfit(textStyle: body.displaySmall),
      headlineLarge: GoogleFonts.outfit(textStyle: body.headlineLarge),
      headlineMedium: GoogleFonts.outfit(textStyle: body.headlineMedium),
      headlineSmall: GoogleFonts.outfit(textStyle: body.headlineSmall),
      titleLarge: GoogleFonts.outfit(textStyle: body.titleLarge),
    );

    return base.copyWith(
      // Transparent : le fond dégradé (AppBackground) se voit derrière
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: title(size: 21, color: cs.onSurface),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: cs.primary,
        side: BorderSide(
          color: isDark ? Colors.white12 : const Color(0xFFE4E2FB),
        ),
        shape: const StadiumBorder(),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: cs.onSurface,
        ),
        secondaryLabelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: cs.onPrimary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        labelPadding: const EdgeInsets.only(left: 2, right: 6),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card.withValues(alpha: 0.96),
        elevation: 0,
        height: 70,
        indicatorColor: cs.primary.withValues(alpha: 0.14),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? cs.primary
                : cs.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? cs.primary
                : cs.onSurfaceVariant,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF2A2740) : const Color(0xFF1E1B4B),
        contentTextStyle: GoogleFonts.plusJakartaSans(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
