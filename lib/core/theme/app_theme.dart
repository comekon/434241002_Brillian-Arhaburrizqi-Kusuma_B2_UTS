import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/ticket.dart';

class AppTheme {
  // === VIVID BENTO DESIGN SYSTEM ===

  // Core palette
  static const Color background = Color(0xFFF8FCE5);       // cream/bone
  static const Color surface = Color(0xFFFFFFFF);          // white
  static const Color black = Color(0xFF000000);
  static const Color textPrimary = Color(0xFF111111);
  static const Color textSecondary = Color(0xFF555555);
  static const Color textTertiary = Color(0xFF888888);

  // Accent colors
  static const Color lime = Color(0xFFBDFF00);             // electric lime - primary actions
  static const Color limeDark = Color(0xFF9ECC00);         // lime hover/pressed
  static const Color mint = Color(0xFFB8F0D8);             // success / active
  static const Color coral = Color(0xFFFFC4B0);            // warning / past
  static const Color coralSoft = Color(0xFFFFD9CC);        // lighter coral
  static const Color skyBlue = Color(0xFFC5DDFF);          // info
  static const Color lavender = Color(0xFFDCC8FF);         // accent
  static const Color peach = Color(0xFFFFE4CC);            // warm accent
  static const Color lemon = Color(0xFFFFF5CC);            // bright accent
  static const Color rose = Color(0xFFFFD6E0);             // love/error soft
  static const Color sage = Color(0xFFD4E8D0);            // muted green

  // Functional colors
  static const Color successColor = Color(0xFF34C77B);
  static const Color warningColor = Color(0xFFFF7F50);
  static const Color errorColor = Color(0xFFE84040);

  // Status colors (mapped to bento palette)
  static const Color openColor = Color(0xFF4A90D9);
  static const Color inProgressColor = Color(0xFFFF7F50);
  static const Color resolvedColor = Color(0xFF34C77B);
  static const Color closedColor = Color(0xFF999999);

  // Priority colors
  static const Color lowPriority = Color(0xFF34C77B);
  static const Color mediumPriority = Color(0xFFFF7F50);
  static const Color highPriority = Color(0xFFE84040);
  static const Color urgentPriority = Color(0xFFD94480);

  // === DARK MODE — Refined Neo-Brutalist ===
  static const Color darkBackground = Color(0xFF131313);       // deep charcoal
  static const Color darkSurface = Color(0xFF1C1B1B);          // card surface
  static const Color darkSurfaceAlt = Color(0xFF262626);         // input/alt surface
  static const Color darkTextPrimary = Color(0xFFF0F0F0);       // white
  static const Color darkTextSecondary = Color(0xFF9E9E9E);      // muted
  static const Color darkTextMuted = Color(0xFF6E6E6E);         // subtle
  static const Color darkBorder = Color(0xFF2A2A2A);             // subtle border

  // Dark mode saturated pastel accents (for stat cards & highlights)
  static const Color dkPeriwinkle = Color(0xFF7DA6FF);          // total / info
  static const Color dkCoralPink = Color(0xFFFF8A7D);            // open / warning
  static const Color dkLavender = Color(0xFFB5AAFF);             // in-progress
  static const Color dkMintGreen = Color(0xFF8DF6C2);           // resolved / success
  static const Color dkLemon = Color(0xFFE8E08A);                // yellow accent
  static const Color dkPeach = Color(0xFFFFB88C);                // warm accent
  static const Color dkSky = Color(0xFF7DB8FF);                  // light blue
  static const Color dkRose = Color(0xFFFF7DA0);                 // pink accent
  static const Color dkSage = Color(0xFF8ED4A8);                 // green muted

  // Dark mode subtle card tints (for regular cards — not stat highlights)
  static const Color darkMint = Color(0xFF1A2D24);
  static const Color darkCoral = Color(0xFF2D1E1A);
  static const Color darkSkyBlue = Color(0xFF1A2230);
  static const Color darkLavender = Color(0xFF221E30);
  static const Color darkPeach = Color(0xFF2D2618);
  static const Color darkLemon = Color(0xFF2D2B1A);
  static const Color darkRose = Color(0xFF2D1E24);
  static const Color darkSage = Color(0xFF1A2620);

  // Design tokens
  static const double borderWidth = 2.0;
  static const double borderRadius = 8.0;
  static const double borderRadiusSm = 6.0;
  static const double borderRadiusLg = 12.0;
  static const double shadowOffset = 3.0;

  // Shadows — hard-edged "sticker" effect
  static List<BoxShadow> get stickerShadow => const [
    BoxShadow(color: Color(0xFF000000), offset: Offset(3, 3), blurRadius: 0),
  ];

  static List<BoxShadow> get stickerShadowSmall => const [
    BoxShadow(color: Color(0xFF000000), offset: Offset(2, 2), blurRadius: 0),
  ];

  static List<BoxShadow> get stickerShadowLime => const [
    BoxShadow(color: Color(0xFFBDFF00), offset: Offset(3, 3), blurRadius: 0),
  ];

  static List<BoxShadow> get stickerShadowDark => const []; // flat in dark mode — no shadow

  // Borders
  static BorderSide get border => const BorderSide(color: Color(0xFF000000), width: borderWidth);
  static BorderSide get borderDark => const BorderSide(color: Color(0xFF2A2A2A), width: 1.5);

  // Bento card backgrounds
  static const List<Color> lightBentoColors = [
    Color(0xFFFFFFFF),   // white
    Color(0xFFFFE5E5),   // light rose
    Color(0xFFB8F0D8),   // mint
    Color(0xFFFFC4B0),   // coral
    Color(0xFFC5DDFF),   // sky blue
    Color(0xFFFFF5CC),   // lemon
    Color(0xFFDCC8FF),   // lavender
    Color(0xFFFFE4CC),   // peach
    Color(0xFFFFD6E0),   // rose
    Color(0xFFD4E8D0),   // sage
  ];

  static const List<Color> darkBentoColors = [
    Color(0xFF1C1B1B),   // card surface (base)
    Color(0xFF262626),   // slightly lighter
    Color(0xFF1A2D24),   // dark mint tint
    Color(0xFF2D1E1A),   // dark coral tint
    Color(0xFF1A2230),   // dark sky tint
    Color(0xFF2D2B1A),   // dark lemon tint
    Color(0xFF221E30),   // dark lavender tint
    Color(0xFF2D2618),   // dark peach tint
    Color(0xFF2D1E24),   // dark rose tint
    Color(0xFF1A2620),   // dark sage tint
  ];

  // Saturated pastel colors for dark mode stat/highlight cards
  static const List<Color> darkAccentColors = [
    dkPeriwinkle,  // #7DA6FF — info / total
    dkCoralPink,   // #FF8A7D — open / warning
    dkLavender,    // #B5AAFF — in-progress
    dkMintGreen,   // #8DF6C2 — resolved / success
    dkLemon,       // #E8E08A — yellow accent
    dkPeach,       // #FFB88C — warm accent
    dkSky,         // #7DB8FF — light blue
    dkRose,        // #FF7DA0 — pink accent
    dkSage,        // #8ED4A8 — green muted
  ];

  static Color bentoColor(int index, bool isDark) {
    if (isDark) return darkBentoColors[index % darkBentoColors.length];
    return lightBentoColors[index % lightBentoColors.length];
  }

  // Text theme builder
  TextTheme _textTheme(bool isDark) {
    final base = isDark
        ? GoogleFonts.hankenGroteskTextTheme()
        : GoogleFonts.plusJakartaSansTextTheme();
    final onSurface = isDark ? darkTextPrimary : textPrimary;
    final onSurfaceMuted = isDark ? darkTextSecondary : textSecondary;

    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        color: onSurface, fontWeight: FontWeight.w800, letterSpacing: -0.5,
      ),
      displayMedium: base.displayMedium?.copyWith(
        color: onSurface, fontWeight: FontWeight.w800,
      ),
      displaySmall: base.displaySmall?.copyWith(
        color: onSurface, fontWeight: FontWeight.w800,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        color: onSurface, fontWeight: FontWeight.w800,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        color: onSurface, fontWeight: FontWeight.w700,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        color: onSurface, fontWeight: FontWeight.w700,
      ),
      titleLarge: base.titleLarge?.copyWith(
        color: onSurface, fontWeight: FontWeight.w800,
      ),
      titleMedium: base.titleMedium?.copyWith(
        color: onSurface, fontWeight: FontWeight.w700,
      ),
      titleSmall: base.titleSmall?.copyWith(
        color: onSurface, fontWeight: FontWeight.w600, letterSpacing: 0.5,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        color: onSurfaceMuted, fontWeight: FontWeight.w500,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        color: onSurfaceMuted, fontWeight: FontWeight.w500,
      ),
      bodySmall: base.bodySmall?.copyWith(
        color: onSurfaceMuted, fontWeight: FontWeight.w400,
      ),
      labelLarge: base.labelLarge?.copyWith(
        color: onSurface, fontWeight: FontWeight.w700,
      ),
      labelMedium: base.labelMedium?.copyWith(
        color: onSurface, fontWeight: FontWeight.w600,
      ),
      labelSmall: base.labelSmall?.copyWith(
        color: onSurface, fontWeight: FontWeight.w600, letterSpacing: 0.8,
      ),
    );
  }

  // === LIGHT THEME ===
  static ThemeData get lightTheme {
    final t = AppTheme();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      textTheme: t._textTheme(false),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF000000),
        secondary: Color(0xFFBDFF00),
        surface: Color(0xFFFFFFFF),
        onSurface: Color(0xFF111111),
        onPrimary: Color(0xFFFFFFFF),
        error: Color(0xFFE84040),
        surfaceContainerHighest: Color(0xFFF0F0E8),
        outline: Color(0xFF000000),
        outlineVariant: Color(0xFFDDDDD0),
        onSurfaceVariant: Color(0xFF555555),
        primaryContainer: Color(0xFFBDFF00),
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: background,
        foregroundColor: textPrimary,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 18, fontWeight: FontWeight.w800, color: textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: border,
        ),
        margin: const EdgeInsets.only(bottom: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: black,
          foregroundColor: surface,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side: border,
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: black,
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14, fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: black,
          side: border,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.5,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: border,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: border,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: Color(0xFFBDFF00), width: borderWidth),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: errorColor, width: borderWidth),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: errorColor, width: borderWidth),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: black),
        hintStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500, color: textTertiary),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: lime,
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12, fontWeight: FontWeight.w700, color: black,
        ),
        side: border,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: lime,
        foregroundColor: black,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: border,
        ),
      ),
      dividerTheme: const DividerThemeData(color: black, thickness: 1.5),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: black,
        contentTextStyle: GoogleFonts.plusJakartaSans(
          color: surface, fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: border,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusLg),
          side: border,
        ),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 18, fontWeight: FontWeight.w800, color: black,
        ),
        contentTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 14, fontWeight: FontWeight.w500, color: textSecondary,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: lime,
        labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 11),
        ),
        iconTheme: WidgetStatePropertyAll(
          const IconThemeData(color: black),
        ),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        height: 65,
      ),
    );
  }

  // === DARK THEME — Refined Neo-Brutalist ===
  static ThemeData get darkTheme {
    final t = AppTheme();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      textTheme: t._textTheme(true),
      colorScheme: const ColorScheme.dark(
        primary: darkTextPrimary,
        secondary: dkMintGreen,
        surface: darkSurface,
        onSurface: darkTextPrimary,
        onPrimary: black,
        error: Color(0xFFFF6B6B),
        surfaceContainerHighest: darkSurfaceAlt,
        outline: Color(0xFF3A3A3A),
        outlineVariant: Color(0xFF2A2A2A),
        onSurfaceVariant: darkTextSecondary,
        primaryContainer: dkMintGreen,
      ),
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: darkBackground,
        foregroundColor: darkTextPrimary,
        titleTextStyle: GoogleFonts.hankenGrotesk(
          fontSize: 18, fontWeight: FontWeight.w700, color: darkTextPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: borderDark,
        ),
        margin: const EdgeInsets.only(bottom: 12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: dkMintGreen,
          foregroundColor: black,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side: borderDark,
          ),
          textStyle: GoogleFonts.hankenGrotesk(
            fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.5,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: dkMintGreen,
          textStyle: GoogleFonts.hankenGrotesk(
            fontSize: 14, fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkTextPrimary,
          side: borderDark,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          textStyle: GoogleFonts.hankenGrotesk(
            fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.5,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: borderDark,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: borderDark,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: dkMintGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: Color(0xFFFF6B6B), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: GoogleFonts.hankenGrotesk(fontWeight: FontWeight.w600, color: const Color(0xFFCCCCCC)),
        hintStyle: GoogleFonts.hankenGrotesk(fontWeight: FontWeight.w400, color: const Color(0xFF555555)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkSurfaceAlt,
        selectedColor: dkMintGreen,
        labelStyle: GoogleFonts.hankenGrotesk(
          fontSize: 12, fontWeight: FontWeight.w700, color: black,
        ),
        side: borderDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: dkMintGreen,
        foregroundColor: black,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: borderDark,
        ),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFF2A2A2A), thickness: 1.0),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: darkSurface,
        contentTextStyle: GoogleFonts.hankenGrotesk(
          color: darkTextPrimary, fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: borderDark,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusLg),
          side: borderDark,
        ),
        titleTextStyle: GoogleFonts.hankenGrotesk(
          fontSize: 18, fontWeight: FontWeight.w700, color: darkTextPrimary,
        ),
        contentTextStyle: GoogleFonts.hankenGrotesk(
          fontSize: 14, fontWeight: FontWeight.w500, color: darkTextSecondary,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: darkSurface,
        indicatorColor: dkMintGreen,
        indicatorShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return GoogleFonts.hankenGrotesk(
            fontWeight: FontWeight.w700, fontSize: 11,
            color: isSelected ? const Color(0xFFFFFFFF) : const Color(0xFFB0B0B0),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? const Color(0xFFFFFFFF) : const Color(0xFFB0B0B0),
          );
        }),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        height: 65,
      ),
    );
  }

  // Helper: build a bento-styled container
  static BoxDecoration bentoBox({
    required bool isDark,
    required int colorIndex,
    bool shadow = true,
  }) {
    return BoxDecoration(
      color: bentoColor(colorIndex, isDark),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: isDark ? const Color(0xFF2A2A2A) : black,
        width: isDark ? 1.5 : borderWidth,
      ),
      boxShadow: shadow && !isDark ? stickerShadow : null,
    );
  }

  // Helper: dark mode accent card (saturated pastel bg + black text)
  static BoxDecoration darkAccentBox({
    required int accentIndex,
  }) {
    return BoxDecoration(
      color: darkAccentColors[accentIndex % darkAccentColors.length],
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: const Color(0xFF000000),
        width: 1.5,
      ),
    );
  }
}

// === STATUS & PRIORITY EXTENSIONS ===

extension StatusColor on TicketStatus {
  Color get color {
    switch (this) {
      case TicketStatus.open:       return AppTheme.openColor;
      case TicketStatus.inProgress: return AppTheme.inProgressColor;
      case TicketStatus.resolved:   return AppTheme.resolvedColor;
      case TicketStatus.closed:     return AppTheme.closedColor;
    }
  }

  String get label {
    switch (this) {
      case TicketStatus.open:       return 'Open';
      case TicketStatus.inProgress: return 'In Progress';
      case TicketStatus.resolved:   return 'Resolved';
      case TicketStatus.closed:     return 'Closed';
    }
  }

  Color get bentoBg {
    switch (this) {
      case TicketStatus.open:       return const Color(0xFFC5DDFF);
      case TicketStatus.inProgress: return const Color(0xFFFFE4CC);
      case TicketStatus.resolved:   return const Color(0xFFB8F0D8);
      case TicketStatus.closed:     return const Color(0xFFE0E0E0);
    }
  }

  Color get bentoBgDark {
    switch (this) {
      case TicketStatus.open:       return AppTheme.dkPeriwinkle;
      case TicketStatus.inProgress: return AppTheme.dkLavender;
      case TicketStatus.resolved:   return AppTheme.dkMintGreen;
      case TicketStatus.closed:     return const Color(0xFF2A2A2A);
    }
  }
}

extension PriorityColor on TicketPriority {
  Color get color {
    switch (this) {
      case TicketPriority.low:      return AppTheme.lowPriority;
      case TicketPriority.medium:   return AppTheme.mediumPriority;
      case TicketPriority.high:     return AppTheme.highPriority;
      case TicketPriority.urgent:   return AppTheme.urgentPriority;
    }
  }

  String get label {
    switch (this) {
      case TicketPriority.low:      return 'Low';
      case TicketPriority.medium:   return 'Medium';
      case TicketPriority.high:     return 'High';
      case TicketPriority.urgent:   return 'Urgent';
    }
  }
}
