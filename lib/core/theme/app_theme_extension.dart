// lib/core/theme/app_theme_extension.dart
import 'package:flutter/material.dart';

@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.bgPrimary,
    required this.bgSecondary,
    required this.surface,
    required this.card,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textHint,
    required this.primary,
    required this.primaryGradient,
    required this.secondaryGradient,
    required this.success,
    required this.danger,
    required this.blobActive,
    required this.inactiveButton,
    required this.disabledBg,
    required this.ventBg,
    required this.captionStrongOpacity,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusFull,
    required this.shadowLow,
    required this.shadowMedium,
    required this.shadowHigh,
    required this.shadowGlow,
    required this.spacing,
    required this.text, 
    required this.textDark,
  });

  // Backgrounds
  final Color bgPrimary;      // Main scaffold
  final Color bgSecondary;    // Slightly different screens (e.g. Vent)
  final Color surface;        // Elevated surfaces
  final Color card;           // Cards, bubbles
  final Color divider;

  // Text
  final Color textPrimary;
  final Color textSecondary;
  final Color textDark;
  final Color textMuted;
  final Color textHint;

  // Brand & Semantic
  final Color primary;
  final LinearGradient primaryGradient;
  final LinearGradient secondaryGradient;
  final Color success;
  final Color danger;
  final Color blobActive;     // Voice blob active color

  // UI States
  final Color inactiveButton;
  final Color disabledBg;

  // Specific screens
  final Color ventBg;

  // Opacity
  final double captionStrongOpacity;

  // Radii
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusFull;

  // Shadows
  final BoxShadow shadowLow;
  final BoxShadow shadowMedium;
  final BoxShadow shadowHigh;
  final BoxShadow shadowGlow;

  // Spacing
  final _AppSpacing spacing;

  // Text Styles
  final _AppTextStyles text;

  // ====================== DARK THEME ======================
  static const AppThemeExtension dark = AppThemeExtension(
    bgPrimary: Color(0xFF0E0F14),
    bgSecondary: Color(0xFF0A0E1A),
    surface: Color(0xFF1A1C23),
    card: Color(0xFF1F2230),
    divider: Color(0xFF2A2F3F),

    textPrimary: Colors.white,
    textSecondary: Colors.white70,
    textDark: Color(0xFF111827),
    textMuted: Color(0xFF9CA3AF),
    textHint: Color(0xFF6B7280),

    primary: Color(0xFF6B8F71),        
  primaryGradient: LinearGradient(
  colors: [
    Color(0xFF6B8F71),
    Color(0xFF8FBFA8),
  ],
),
    secondaryGradient: LinearGradient(
      begin: Alignment.bottomCenter,
  end: Alignment.topCenter,
      colors: [
        Color(0xFF8FBFA8),
        Color(0xFF6B8F71),
      ],
    ),
    success: Color(0xFF22C55E),
    danger: Color(0xFFEF4444),
    blobActive: Color(0xFF00D4D4),

    inactiveButton: Color(0xFF1A2035),
    disabledBg: Color(0xFF2A2F3F),
    ventBg: Color(0xFF0A0E1A),

    captionStrongOpacity: 0.25,

    radiusSm: 12,
    radiusMd: 16,
    radiusLg: 24,
    radiusFull: 28,

    shadowLow: BoxShadow(
      color: Colors.black26,
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
    shadowMedium: BoxShadow(
      color: Colors.black38,
      blurRadius: 12,
      offset: Offset(0, 6),
    ),
    shadowHigh: BoxShadow(
      color: Colors.black45,
      blurRadius: 20,
      offset: Offset(0, 10),
    ),
    shadowGlow: BoxShadow(
      color: Color(0xFF2563EB),
      blurRadius: 20,
      offset: Offset(0, 8),
      spreadRadius: 0,
    ),

    spacing: _AppSpacing(),
    text: _AppTextStyles.dark,
  );

  // ====================== LIGHT THEME ======================
 static const AppThemeExtension light = AppThemeExtension(
  // Softer, more neutral backgrounds
  bgPrimary: Color(0xFFF8F9FA),        // Very light gray-blue
  bgSecondary: Color(0xFFF1F3F5),      // Slightly darker for contrast
  surface: Colors.white,                // Pure white for cards
  card: Color(0xFFFAFBFC),             // Off-white for subtle elevation
  divider: Color(0xFFE9ECEF),          // Softer divider
  
  // Text colors with better hierarchy
  textPrimary: Color(0xFF1A1D29),      // Dark blue-gray (not pure black)
  textSecondary: Color(0xFF4A5568),  
  textDark: Colors.white,  // Medium gray
  textMuted: Color(0xFFA0AEC0),        // Light muted text (like captions)
  textHint: Color(0xFFCBD5E0),         // Very light hints
  
  // Brand colors - softer, more approachable
  primary: Color(0xFF6B8F71),        
  primaryGradient: LinearGradient(
  colors: [
    Color(0xFF6B8F71),
    Color(0xFF8FBFA8),
  ],
),
  secondaryGradient: LinearGradient(
    begin: Alignment.bottomCenter,
  end: Alignment.topCenter,
    colors: [
      Color(0xFF8FBFA8),
      Color(0xFF6B8F71),
    ],
  ),

  success: Color(0xFF10B981),
  danger: Color(0xFFF87171),           // Softer red
  blobActive: Color(0xFF14B8A6),       // Teal for voice
  
  // UI states
  inactiveButton: Color(0xFFF1F3F5),   // Light gray
  disabledBg: Color(0xFFF8F9FA),
  ventBg: Color(0xFFFAFBFC),
  
  captionStrongOpacity: 0.5,           // Adjusted for better visibility
  
  // Keep existing radius values
  radiusSm: 12,
  radiusMd: 16,
  radiusLg: 20,                        // Slightly reduced for softer look
  radiusFull: 28,
  
  // Softer shadows for light mode
  shadowLow: BoxShadow(
    color: Color(0x0A000000),          // 4% black
    blurRadius: 8,
    offset: Offset(0, 2),
  ),
  shadowMedium: BoxShadow(
    color: Color(0x14000000),          // 8% black
    blurRadius: 16,
    offset: Offset(0, 4),
  ),
  shadowHigh: BoxShadow(
    color: Color(0x1F000000),          // 12% black
    blurRadius: 24,
    offset: Offset(0, 8),
  ),
  shadowGlow: BoxShadow(
    color: Color(0x266366F1),          // 15% primary color
    blurRadius: 20,
    offset: Offset(0, 4),
  ),
  
  spacing: _AppSpacing(),
  text: _AppTextStyles.light,
);

  @override
  AppThemeExtension copyWith({
    Color? bgPrimary,
    Color? bgSecondary,
    Color? surface,
    Color? card,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDark,
    Color? textMuted,
    Color? textHint,
    Color? primary,
    LinearGradient? primaryGradient,
    LinearGradient? secondaryGradient,
    Color? success,
    Color? danger,
    Color? blobActive,
    Color? inactiveButton,
    Color? disabledBg,
    Color? ventBg,
    double? captionStrongOpacity,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusFull,
    BoxShadow? shadowLow,
    BoxShadow? shadowMedium,
    BoxShadow? shadowHigh,
    BoxShadow? shadowGlow,
    _AppSpacing? spacing,
    _AppTextStyles? text,
  }) => AppThemeExtension(
    bgPrimary: bgPrimary ?? this.bgPrimary,
    bgSecondary: bgSecondary ?? this.bgSecondary,
    surface: surface ?? this.surface,
    card: card ?? this.card,
    divider: divider ?? this.divider,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textDark: textDark ?? this.textDark,
    textMuted: textMuted ?? this.textMuted,
    textHint: textHint ?? this.textHint,
    primary: primary ?? this.primary,
    primaryGradient: primaryGradient ?? this.primaryGradient,
    secondaryGradient: secondaryGradient ?? this.secondaryGradient,
    success: success ?? this.success,
    danger: danger ?? this.danger,
    blobActive: blobActive ?? this.blobActive,
    inactiveButton: inactiveButton ?? this.inactiveButton,
    disabledBg: disabledBg ?? this.disabledBg,
    ventBg: ventBg ?? this.ventBg,
    captionStrongOpacity: captionStrongOpacity ?? this.captionStrongOpacity,
    radiusSm: radiusSm ?? this.radiusSm,
    radiusMd: radiusMd ?? this.radiusMd,
    radiusLg: radiusLg ?? this.radiusLg,
    radiusFull: radiusFull ?? this.radiusFull,
    shadowLow: shadowLow ?? this.shadowLow,
    shadowMedium: shadowMedium ?? this.shadowMedium,
    shadowHigh: shadowHigh ?? this.shadowHigh,
    shadowGlow: shadowGlow ?? this.shadowGlow,
    spacing: spacing ?? this.spacing,
    text: text ?? this.text,
  );

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return this; // For simplicity — full lerp if needed later
  }
}

class _AppSpacing {
  const _AppSpacing();
  double get xs => 4;
  double get sm => 8;
  double get md => 16;
  double get lg => 24;
  double get xl => 32;
  double get xxl => 48;
}
class _AppTextStyles {
  const _AppTextStyles._({
    required this.display,
    required this.headline,
    required this.titleLarge,
    required this.title,
    required this.titleMedium,
    required this.bodyLarge,
    required this.body,
    required this.bodySmall,
    required this.caption,
    required this.captionStrong,
  });

  static const String font = "Inter";

  final TextStyle display;
  final TextStyle headline;
  final TextStyle titleLarge;
  final TextStyle title;
  final TextStyle titleMedium;
  final TextStyle bodyLarge;
  final TextStyle body;
  final TextStyle bodySmall;
  final TextStyle caption;
  final TextStyle captionStrong;

  // ====================== DARK ======================
  static const _AppTextStyles dark = _AppTextStyles._(
    display: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      height: 1.15,
      letterSpacing: -0.8,
      fontFamily: font,
      color: Colors.white,
    ),
    headline: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: -0.6,
      fontFamily: font,
      color: Colors.white,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.4,
      fontFamily: font,
      color: Colors.white,
    ),
    title: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.3,
      fontFamily: font,
      color: Colors.white,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.35,
      fontFamily: font,
      color: Colors.white,
    ),
    bodyLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      height: 1.5,
      fontFamily: font,
      color: Colors.white,
    ),
    body: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.55,
      fontFamily: font,
      color: Colors.white70,
    ),
    bodySmall: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.45,
      fontFamily: font,
      color: Colors.white70,
    ),
    caption: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.4,
      fontFamily: font,
      color: Color(0xFF9CA3AF),
    ),
    captionStrong: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      height: 1.3,
      letterSpacing: 1.1,
      fontFamily: font,
      color: Colors.white,
    ),
  );

  // ====================== LIGHT ======================
  static const _AppTextStyles light = _AppTextStyles._(
    display: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      height: 1.15,
      letterSpacing: -0.8,
      fontFamily: font,
      color: Color(0xFF1A1D29),
    ),
    headline: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: -0.6,
      fontFamily: font,
      color: Color(0xFF1A1D29),
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.4,
      fontFamily: font,
      color: Color(0xFF1A1D29),
    ),
    title: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.3,
      fontFamily: font,
      color: Color(0xFF1A1D29),
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.35,
      fontFamily: font,
      color: Color(0xFF1A1D29),
    ),
    bodyLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      height: 1.5,
      fontFamily: font,
      color: Color(0xFF2D3748),
    ),
    body: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.55,
      fontFamily: font,
      color: Color(0xFF4A5568),
    ),
    bodySmall: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.45,
      fontFamily: font,
      color: Color(0xFF4A5568),
    ),
    caption: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.4,
      fontFamily: font,
      color: Color(0xFFA0AEC0),
    ),
    captionStrong: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      height: 1.3,
      letterSpacing: 1.1,
      fontFamily: font,
      color: Color(0xFF4A5568),
    ),
  );
}
