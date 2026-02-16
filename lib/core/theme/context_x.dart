// lib/core/theme/context_x.dart
import 'package:flutter/material.dart';
import 'app_theme_extension.dart';

extension ThemeX on BuildContext {
  AppThemeExtension get theme => Theme.of(this).extension<AppThemeExtension>()!;

  // Backgrounds
  Color get bg => theme.bgPrimary;
  Color get bgAlt => theme.bgSecondary; // e.g., VentScreen background

  // Surfaces & Cards
  Color get surface => theme.surface;
  Color get card => theme.card;
  Color get divider => theme.divider;

  // Text Colors
  Color get text => theme.textPrimary;
  Color get textSecondary => theme.textSecondary;
  Color get muted => theme.textMuted;
  Color get hint => theme.textHint;
  Color get textDark => theme.textDark;
  // Brand
  Color get primary => theme.primary;
  LinearGradient get gradient => theme.primaryGradient;
  LinearGradient get secondaryGradient => theme.secondaryGradient;
  Color get success => theme.success;
  Color get danger => theme.danger;
  Color get blobActive => theme.blobActive;

  // States
  Color get inactive => theme.inactiveButton;
  Color get disabled => theme.disabledBg;

  // Specific
  Color get ventBg => theme.ventBg;

  // Radii
  double get radiusSm => theme.radiusSm;
  double get radiusMd => theme.radiusMd;
  double get radiusLg => theme.radiusLg;
  double get radiusFull => theme.radiusFull;

  // Shadows
  BoxShadow get shadowLow => theme.shadowLow;
  BoxShadow get shadowMedium => theme.shadowMedium;
  BoxShadow get shadowHigh => theme.shadowHigh;
  BoxShadow get shadowGlow => theme.shadowGlow;

  // Spacing
  double get spaceXs => theme.spacing.xs;
  double get spaceSm => theme.spacing.sm;
  double get spaceMd => theme.spacing.md;
  double get spaceLg => theme.spacing.lg;
  double get spaceXl => theme.spacing.xl;
  double get spaceXxl => theme.spacing.xxl;

  // Text Styles (with opacity for captionStrong)
  TextStyle get display => theme.text.display;
  TextStyle get headline => theme.text.headline;
  TextStyle get titleLg => theme.text.titleLarge;
  TextStyle get title => theme.text.title;
  TextStyle get titleMd => theme.text.titleMedium;
  TextStyle get bodyLg => theme.text.bodyLarge;
  TextStyle get body => theme.text.body;
  TextStyle get bodySm => theme.text.bodySmall;
  TextStyle get caption => theme.text.caption;
  TextStyle get captionStrong => theme.text.captionStrong;
}