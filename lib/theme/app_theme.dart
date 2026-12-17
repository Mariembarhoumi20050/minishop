import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Toutes les couleurs et les styles de l'app au même endroit
class AppTheme {
  static const Color seed = Color(0xFF0F766E); // vert canard
  static const Color accent = Color(0xFFF97316); // orange des promos

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  // Couleur des cartes (blanc en clair, gris-vert foncé en sombre)
  static Color cardColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF17211F)
          : Colors.white;

  // Ombre douce sous les cartes
  static List<BoxShadow> softShadow(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const []
          : [
              BoxShadow(
                color: const Color(0xFF0F766E).withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ];

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final cs = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    final base = ThemeData(colorScheme: cs, useMaterial3: true);
    final card = isDark ? const Color(0xFF17211F) : Colors.white;

    return base.copyWith(
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF0C1312) : const Color(0xFFF3F7F6),
      // Police Poppins (Google Fonts)
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: cs.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: cs.primary,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: GoogleFonts.poppins(fontSize: 13, color: cs.onSurface),
        secondaryLabelStyle:
            GoogleFonts.poppins(fontSize: 13, color: cs.onPrimary),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        labelPadding: const EdgeInsets.only(left: 2, right: 6),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        elevation: 0,
        height: 68,
        indicatorColor: cs.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
