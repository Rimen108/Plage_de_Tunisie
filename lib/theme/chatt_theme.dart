import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

/// IdentitÃ© visuelle de CHATT : palette mÃ©diterranÃ©enne, typographie et thÃ¨me.
class Chatt {
  Chatt._();

  // --- Palette ---------------------------------------------------------------
  static const Color ocean = Color(0xFF073B4C); // Deep Ocean Blue
  static const Color turquoise = Color(0xFF06B6B0); // Mediterranean Turquoise
  static const Color aqua = Color(0xFF45D6C5); // Aqua
  static const Color sable = Color(0xFFF4EBDD); // Soft Sand
  static const Color blancChaud = Color(0xFFFAFAF7); // Warm White
  static const Color corail = Color(0xFFFF7965); // Coral Accent
  static const Color marine = Color(0xFF102A43); // Dark Navy

  /// Texte secondaire (bleu-gris doux, lisible sur fond clair).
  static const Color texteDoux = Color(0xFF5B7083);

  /// Ambre : uniquement pour le niveau Â« moyen Â» des signalements.
  static const Color ambre = Color(0xFFE9A23B);

  // --- DÃ©gradÃ©s --------------------------------------------------------------
  static const LinearGradient degradeOcean = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [ocean, Color(0xFF0B6477)],
  );

  static const LinearGradient degradeTurquoise = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [turquoise, aqua],
  );

  static const LinearGradient degradeCorail = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [corail, Color(0xFFFF9A7B)],
  );

  // --- Rayons et espacements ---------------------------------------------------
  static const double rayonCarte = 28;
  static const double rayonPetit = 16;
  static const double largeurMax = 1200;
  static const double largeurBureau = 900; // Ã  partir de cette largeur : rail latÃ©ral

  static bool estLarge(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= largeurBureau;

  /// Espace Ã  laisser en bas des listes (barre flottante sur mobile).
  static double basListe(BuildContext context) => estLarge(context) ? 40 : 120;

  /// Marge horizontale pour centrer un contenu de largeur maximale [contenu].
  static double margeLaterale(
    double largeurDisponible, {
    double min = 20,
    double contenu = largeurMax,
  }) {
    final marge = (largeurDisponible - contenu) / 2;
    return marge > min ? marge : min;
  }

  // --- Ombres ----------------------------------------------------------------
  static List<BoxShadow> ombreDouce([Color? couleur]) => [
        BoxShadow(
          color: (couleur ?? ocean).withValues(alpha: 0.10),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];

  // --- Typographie -----------------------------------------------------------
  static const String police = 'Poppins';

  static TextStyle get titreEditorial => const TextStyle(
        fontFamily: police,
        fontSize: 34,
        height: 1.12,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: Colors.white,
      );

  // --- ThÃ¨me -----------------------------------------------------------------
  static ThemeData theme() {
    final schema = ColorScheme.fromSeed(
      seedColor: turquoise,
      brightness: Brightness.light,
    ).copyWith(
      primary: ocean,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFD6F4F0),
      onPrimaryContainer: ocean,
      secondary: turquoise,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFD6F4F0),
      onSecondaryContainer: ocean,
      tertiary: corail,
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFFFE3DD),
      onTertiaryContainer: const Color(0xFF7A2A1E),
      error: const Color(0xFFD64545),
      surface: blancChaud,
      onSurface: marine,
      onSurfaceVariant: texteDoux,
      outline: const Color(0xFFC9D3DA),
      outlineVariant: const Color(0xFFE5E8E6),
      surfaceContainerHighest: sable,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: schema,
      fontFamily: police,
      scaffoldBackgroundColor: blancChaud,
    );

    final texte = base.textTheme
        .apply(fontFamily: police, bodyColor: marine, displayColor: ocean)
        .copyWith(
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: ocean,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: ocean,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: ocean,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: ocean,
          ),
          bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.5, color: marine),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.5, color: marine),
        );

    return base.copyWith(
      textTheme: texte,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: ocean,
        centerTitle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ocean,
        contentTextStyle: const TextStyle(
          fontFamily: police,
          color: Colors.white,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: const TextStyle(color: texteDoux, fontWeight: FontWeight.w400),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rayonPetit),
          borderSide: const BorderSide(color: Color(0xFFE2E6E4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rayonPetit),
          borderSide: const BorderSide(color: Color(0xFFE2E6E4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rayonPetit),
          borderSide: const BorderSide(color: turquoise, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rayonPetit),
          borderSide: const BorderSide(color: corail, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rayonPetit),
          borderSide: const BorderSide(color: corail, width: 2),
        ),
        errorStyle: const TextStyle(color: Color(0xFFC0392B), fontWeight: FontWeight.w500),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ocean,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
          textStyle: const TextStyle(
            fontFamily: police,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: turquoise),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          side: const WidgetStatePropertyAll(BorderSide(color: Color(0xFFE2E6E4))),
          backgroundColor: WidgetStateProperty.resolveWith((etats) {
            return etats.contains(WidgetState.selected) ? ocean : Colors.white;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((etats) {
            return etats.contains(WidgetState.selected) ? Colors.white : marine;
          }),
          iconColor: WidgetStateProperty.resolveWith((etats) {
            return etats.contains(WidgetState.selected) ? Colors.white : marine;
          }),
        ),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFFE5E8E6), space: 1),
    );
  }

  static ThemeData darkTheme() {
    const fond = Color(0xFF101E27);
    const surface = Color(0xFF1B303B);
    const texte = Color(0xFFF1F6F5);
    const secondaire = Color(0xFFB5C9CC);

    final schema = ColorScheme.fromSeed(
      seedColor: turquoise,
      brightness: Brightness.dark,
    ).copyWith(
      primary: aqua,
      onPrimary: marine,
      secondary: turquoise,
      onSecondary: marine,
      surface: surface,
      onSurface: texte,
      onSurfaceVariant: secondaire,
      error: corail,
      outline: const Color(0xFF49616D),
      outlineVariant: const Color(0xFF344B57),
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: schema,
      fontFamily: police,
      scaffoldBackgroundColor: fond,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: police,
        bodyColor: texte,
        displayColor: texte,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: fond,
        foregroundColor: texte,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(rayonCarte),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: const TextStyle(color: secondaire),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rayonPetit),
          borderSide: const BorderSide(color: Color(0xFF49616D)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rayonPetit),
          borderSide: const BorderSide(color: Color(0xFF49616D)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(rayonPetit),
          borderSide: const BorderSide(color: aqua, width: 2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: marine,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontFamily: police,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: aqua,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF344B57),
        space: 1,
      ),
    );
  }

}/// Permet de faire dÃ©filer les carrousels Ã  la souris (Flutter Web, bureau).
class ChattScrollBehavior extends MaterialScrollBehavior {
  const ChattScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

/// Transition de page : fondu avec un lÃ©ger glissement vers le haut.
class ChattRoute<T> extends PageRouteBuilder<T> {
  ChattRoute({required WidgetBuilder builder})
      : super(
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          pageBuilder: (context, animation, secondaryAnimation) => builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final courbe = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: courbe,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.04),
                  end: Offset.zero,
                ).animate(courbe),
                child: child,
              ),
            );
          },
        );
}

/// Centre un contenu et limite sa largeur (affichage bureau).
class CentreLargeur extends StatelessWidget {
  final Widget child;
  final double largeurMax;

  const CentreLargeur({super.key, required this.child, this.largeurMax = Chatt.largeurMax});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: largeurMax),
        child: child,
      ),
    );
  }

}



