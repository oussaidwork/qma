import 'package:flutter/material.dart';

// ══════════════════════════════════════════════════════════════════════════
// Vivid Glass Design System
// ══════════════════════════════════════════════════════════════════════════

class VividColors {
  VividColors._();

  // Surface
  static const surface = Color(0xFF0b1326);
  static const surfaceDim = Color(0xFF0b1326);
  static const surfaceBright = Color(0xFF31394d);
  static const surfaceContainerLowest = Color(0xFF060e20);
  static const surfaceContainerLow = Color(0xFF131b2e);
  static const surfaceContainer = Color(0xFF171f33);
  static const surfaceContainerHigh = Color(0xFF222a3d);
  static const surfaceContainerHighest = Color(0xFF2d3449);
  static const onSurface = Color(0xFFdae2fd);
  static const onSurfaceVariant = Color(0xFFb9caca);
  static const inverseSurface = Color(0xFFdae2fd);
  static const inverseOnSurface = Color(0xFF283044);
  static const surfaceTint = Color(0xFF00dce5);

  // Primary (Cyan)
  static const primary = Color(0xFFe9feff);
  static const onPrimary = Color(0xFF003739);
  static const primaryContainer = Color(0xFF00f5ff);
  static const onPrimaryContainer = Color(0xFF006c71);
  static const inversePrimary = Color(0xFF00696e);
  static const primaryFixed = Color(0xFF63f7ff);
  static const primaryFixedDim = Color(0xFF00dce5);
  static const onPrimaryFixed = Color(0xFF002021);
  static const onPrimaryFixedVariant = Color(0xFF004f53);

  // Secondary (Purple)
  static const secondary = Color(0xFFd2bbff);
  static const onSecondary = Color(0xFF3d147e);
  static const secondaryContainer = Color(0xFF563398);
  static const onSecondaryContainer = Color(0xFFc6aaff);
  static const secondaryFixed = Color(0xFFeaddff);
  static const secondaryFixedDim = Color(0xFFd2bbff);
  static const onSecondaryFixed = Color(0xFF25005a);
  static const onSecondaryFixedVariant = Color(0xFF543196);

  // Tertiary (Deep Purple)
  static const tertiary = Color(0xFFfef8ff);
  static const onTertiary = Color(0xFF3c0090);
  static const tertiaryContainer = Color(0xFFe5d7ff);
  static const onTertiaryContainer = Color(0xFF751fff);
  static const tertiaryFixed = Color(0xFFe9ddff);
  static const tertiaryFixedDim = Color(0xFFd1bcff);
  static const onTertiaryFixed = Color(0xFF23005b);
  static const onTertiaryFixedVariant = Color(0xFF5700c9);

  // Error
  static const error = Color(0xFFffb4ab);
  static const onError = Color(0xFF690005);
  static const errorContainer = Color(0xFF93000a);
  static const onErrorContainer = Color(0xFFffdad6);

  // Outline
  static const outline = Color(0xFF849495);
  static const outlineVariant = Color(0xFF3a494a);

  // Background
  static const background = Color(0xFF0b1326);
  static const onBackground = Color(0xFFdae2fd);

  // Override / accent tokens
  static const overrideNeutral = Color(0xFF0F172A);
  static const overridePrimary = Color(0xFF00F5FF);
  static const overrideSecondary = Color(0xFFB794FF);
  static const overrideTertiary = Color(0xFF7000FF);

  // Glass helpers
  static const glassFill = Color(0x1AFFFFFF); // 10% white
  static const glassStroke = Color(0x33FFFFFF); // 20% white
}

class QMATheme {
  QMATheme._();

  // ─── Light ────────────────────────────────────────────────────────────
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF00696e),
        onPrimary: Color(0xFFFFFFFF),
        primaryContainer: Color(0xFF00F5FF),
        onPrimaryContainer: Color(0xFF006c71),
        secondary: Color(0xFF563398),
        onSecondary: Color(0xFFFFFFFF),
        secondaryContainer: Color(0xFFeaddff),
        onSecondaryContainer: Color(0xFF25005a),
        tertiary: Color(0xFF5700c9),
        onTertiary: Color(0xFFFFFFFF),
        tertiaryContainer: Color(0xFFe9ddff),
        onTertiaryContainer: Color(0xFF23005b),
        error: Color(0xFFDC2626),
        onError: Color(0xFFFFFFFF),
        errorContainer: Color(0xFFffdad6),
        onErrorContainer: Color(0xFF690005),
        surface: Color(0xFFF1F5F9),
        onSurface: Color(0xFF1E293B),
        onSurfaceVariant: Color(0xFF64748B),
        outline: Color(0x4DFFFFFF),
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Color(0xFF1E293B),
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1E293B),
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        color: const Color(0x33FFFFFF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0x4DFFFFFF), width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: const Color(0x33FFFFFF).withOpacity(0.5),
        indicatorColor: const Color(0xFFA7F3D0).withOpacity(0.3),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF065F46));
          }
          return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Color(0xFF64748B));
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFF065F46), size: 24);
          }
          return const IconThemeData(color: Color(0xFF64748B), size: 24);
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        backgroundColor: const Color(0x33FFFFFF),
        foregroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0x4DFFFFFF), width: 1),
        ),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
            letterSpacing: -0.3),
        titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B)),
        titleSmall: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B)),
        bodySmall: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        labelMedium: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B)),
        headlineSmall: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
            letterSpacing: -0.5),
        headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1E293B),
            letterSpacing: -1),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x33FFFFFF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0x4DFFFFFF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0x4DFFFFFF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF065F46), width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: const TextStyle(color: Color(0xFF64748B)),
        prefixIconColor: const Color(0xFF64748B),
      ),
      dividerTheme:
          const DividerThemeData(color: Color(0x4DFFFFFF), thickness: 1),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0x33FFFFFF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: const BorderSide(color: Color(0x4DFFFFFF)),
      ),
    );
  }

  // ─── Dark (Vivid Glass) ────────────────────────────────────────────────
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: VividColors.overrideNeutral,
      colorScheme: const ColorScheme.dark(
        // Primary — cyan/teal
        primary: VividColors.primary,
        onPrimary: VividColors.onPrimary,
        primaryContainer: VividColors.primaryContainer,
        onPrimaryContainer: VividColors.onPrimaryContainer,
        // Secondary — purple
        secondary: VividColors.secondary,
        onSecondary: VividColors.onSecondary,
        secondaryContainer: VividColors.secondaryContainer,
        onSecondaryContainer: VividColors.onSecondaryContainer,
        // Tertiary — deep purple
        tertiary: VividColors.tertiary,
        onTertiary: VividColors.onTertiary,
        tertiaryContainer: VividColors.tertiaryContainer,
        onTertiaryContainer: VividColors.onTertiaryContainer,
        // Error
        error: VividColors.error,
        onError: VividColors.onError,
        errorContainer: VividColors.errorContainer,
        onErrorContainer: VividColors.onErrorContainer,
        // Surface
        surface: VividColors.surface,
        onSurface: VividColors.onSurface,
        onSurfaceVariant: VividColors.onSurfaceVariant,
        // Outline
        outline: VividColors.outline,
        outlineVariant: VividColors.outlineVariant,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: VividColors.onSurface,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: VividColors.onSurface,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: const CardTheme(
        elevation: 0,
        color: VividColors.glassFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          side: BorderSide(color: VividColors.glassStroke, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: VividColors.glassFill.withOpacity(0.5),
        indicatorColor: VividColors.overridePrimary.withOpacity(0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: VividColors.primaryContainer);
          }
          return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: VividColors.onSurfaceVariant);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: VividColors.primaryContainer, size: 24);
          }
          return const IconThemeData(color: VividColors.onSurfaceVariant, size: 24);
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        backgroundColor: VividColors.glassFill,
        foregroundColor: VividColors.onSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: VividColors.glassStroke, width: 1),
        ),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: VividColors.onSurface,
            letterSpacing: -0.3),
        titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: VividColors.onSurface),
        titleSmall: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: VividColors.onSurface),
        bodySmall: TextStyle(fontSize: 12, color: VividColors.onSurfaceVariant),
        labelMedium: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: VividColors.onSurface),
        headlineSmall: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: VividColors.onSurface,
            letterSpacing: -0.5),
        headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: VividColors.onSurface,
            letterSpacing: -1),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: VividColors.glassFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: VividColors.glassStroke),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: VividColors.glassStroke),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: VividColors.overridePrimary, width: 2),
        ),
        contentPadding:
            EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: TextStyle(color: VividColors.onSurfaceVariant),
        prefixIconColor: VividColors.onSurfaceVariant,
      ),
      dividerTheme:
          const DividerThemeData(color: VividColors.glassStroke, thickness: 1),
      chipTheme: const ChipThemeData(
        backgroundColor: VividColors.glassFill,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8))),
        side: BorderSide(color: VividColors.glassStroke),
      ),
    );
  }
}

/// Glass card widget matching the Vivid Glass design system.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 8,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding ?? const EdgeInsets.all(16),
      margin: margin ?? EdgeInsets.zero,
      decoration: BoxDecoration(
        color: context.isDark ? VividColors.glassFill : const Color(0x33FFFFFF),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: context.isDark
              ? VividColors.glassStroke
              : const Color(0x4DFFFFFF),
        ),
        boxShadow: [
          BoxShadow(
            color: context.isDark
                ? Colors.black.withOpacity(0.25)
                : const Color(0xFF1E293B).withOpacity(0.08),
            blurRadius: 30,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: card,
      );
    }
    return card;
  }
}

/// Extension to detect dark mode in build context.
extension ThemeContext on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
