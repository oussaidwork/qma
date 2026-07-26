import 'package:flutter/material.dart';

class QMATheme {
  QMATheme._();

  // ─── Colors ───────────────────────────────────────────────────────────
  static const Color _surfaceLight = Color(0xFFF1F5F9);
  static const Color _surfaceDark = Color(0xFF0F172A);
  static const Color _glassWhite = Color(0x33FFFFFF);
  static const Color _glassBorder = Color(0x4DFFFFFF);
  static const Color _emerald = Color(0xFF065F46);
  static const Color _emeraldLight = Color(0xFFA7F3D0);
  static const Color _slate800 = Color(0xFF1E293B);
  static const Color _slate500 = Color(0xFF64748B);
  static const Color _white = Colors.white;

  // ─── Light ────────────────────────────────────────────────────────────
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: _surfaceLight,
      colorScheme: ColorScheme.light(
        primary: _emerald,
        secondary: const Color(0xFF6366F1),
        tertiary: const Color(0xFF0891B2),
        surface: _white.withOpacity(0.25),
        error: const Color(0xFFDC2626),
        onSurface: _slate800,
        onSurfaceVariant: _slate500,
        outline: _glassBorder,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: _slate800,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: _slate800,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        color: _glassWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: _glassBorder, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: _glassWhite.withOpacity(0.5),
        indicatorColor: _emeraldLight.withOpacity(0.3),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _emerald);
          }
          return const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: _slate500);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: _emerald, size: 24);
          }
          return const IconThemeData(color: _slate500, size: 24);
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        backgroundColor: _glassWhite,
        foregroundColor: _slate800,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: _glassBorder, width: 1),
        ),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: _slate800, letterSpacing: -0.3),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _slate800),
        titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _slate800),
        bodySmall: TextStyle(fontSize: 12, color: _slate500),
        labelMedium: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _slate800),
        headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: _slate800, letterSpacing: -0.5),
        headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: _slate800, letterSpacing: -1),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _glassWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _emerald, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: const TextStyle(color: _slate500),
        prefixIconColor: _slate500,
      ),
      dividerTheme: const DividerThemeData(color: _glassBorder, thickness: 1),
      chipTheme: ChipThemeData(
        backgroundColor: _glassWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: const BorderSide(color: _glassBorder),
      ),
    );
  }

  // ─── Dark ─────────────────────────────────────────────────────────────
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _surfaceDark,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF6EE7B7),
        secondary: Color(0xFFA5B4FC),
        tertiary: Color(0xFF67E8F9),
        surface: Color(0x1AFFFFFF),
        error: Color(0xFFFCA5A5),
        onSurface: Color(0xFFF1F5F9),
        onSurfaceVariant: Color(0xFF94A3B8),
        outline: Color(0x33FFFFFF),
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Color(0xFFF1F5F9),
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Color(0xFFF1F5F9),
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        color: const Color(0x1AFFFFFF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0x33FFFFFF), width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: const Color(0x1AFFFFFF),
        indicatorColor: const Color(0xFF6EE7B7).withOpacity(0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF6EE7B7));
          }
          return const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Color(0xFF94A3B8));
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFF6EE7B7), size: 24);
          }
          return const IconThemeData(color: Color(0xFF94A3B8), size: 24);
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        backgroundColor: const Color(0x1AFFFFFF),
        foregroundColor: const Color(0xFFF1F5F9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0x33FFFFFF), width: 1),
        ),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9), letterSpacing: -0.3),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        bodySmall: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
        labelMedium: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9)),
        headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFFF1F5F9), letterSpacing: -0.5),
        headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFFF1F5F9), letterSpacing: -1),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x1AFFFFFF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0x33FFFFFF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0x33FFFFFF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF6EE7B7), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
        prefixIconColor: const Color(0xFF94A3B8),
      ),
      dividerTheme: const DividerThemeData(color: Color(0x33FFFFFF), thickness: 1),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0x1AFFFFFF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: const BorderSide(color: Color(0x33FFFFFF)),
      ),
    );
  }
}

/// Glass card widget matching the design reference.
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
    this.borderRadius = 24,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding ?? const EdgeInsets.all(20),
      margin: margin ?? EdgeInsets.zero,
      decoration: BoxDecoration(
        color: context.isDark
            ? const Color(0x1AFFFFFF)
            : const Color(0x33FFFFFF),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: context.isDark
              ? const Color(0x33FFFFFF)
              : const Color(0x4DFFFFFF),
        ),
        boxShadow: [
          BoxShadow(
            color: context.isDark
                ? Colors.black.withOpacity(0.2)
                : const Color(0xFF1E293B).withOpacity(0.08),
            blurRadius: 32,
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
