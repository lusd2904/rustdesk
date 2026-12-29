import 'dart:io' show Platform;
import 'dart:ui' show FontFeature;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// 桌面端跨平台排版规范（Windows / macOS 原生清晰字体 + 等宽对齐数字）
class ModernTypography {
  ModernTypography._();

  static bool get _isMacOS => !kIsWeb && Platform.isMacOS;
  static bool get _isWindows => !kIsWeb && Platform.isWindows;

  static List<String> get sansFallback {
    if (_isMacOS) {
      return const ['PingFang SC', 'Hiragino Sans GB', 'Helvetica Neue', 'sans-serif'];
    }
    if (_isWindows) {
      return const ['Segoe UI', 'Microsoft YaHei UI', 'sans-serif'];
    }
    return const ['Noto Sans CJK SC', 'Inter', 'sans-serif'];
  }

  static String? get monoFamily {
    if (_isMacOS) return 'SF Mono';
    if (_isWindows) return 'Cascadia Mono';
    return null;
  }

  static List<String> get monoFallback => const [
        'Cascadia Mono',
        'SF Mono',
        'Consolas',
        'Menlo',
        'Monaco',
        'monospace',
      ];

  static TextStyle monoStyle({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double letterSpacing = 0.2,
    double? height,
  }) {
    return TextStyle(
      fontFamily: monoFamily,
      fontFamilyFallback: monoFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

/// Apple / Linear 极简现代风桌面端色彩 Token（浅色 & 深色）
class ModernColors {
  ModernColors._();

  // Light palette (matching 01-home-light.png & 04-settings-panel.png)
  static const Color lightCanvasBg = Color(0xFFFFFFFF);
  static const Color lightSidebarBg = Color(0xFFF6F7FB);
  static const Color lightTitlebarBg = Color(0xFFF1F3F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF8F9FC);
  static const Color lightSurfaceHover = Color(0xFFF1F3F9);
  static const Color lightBorder = Color(0xFFE5E7EB);
  static const Color lightBorderStrong = Color(0xFFD1D5DB);
  static const Color lightTextPrimary = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF6B7280);
  static const Color lightTextTertiary = Color(0xFF9CA3AF);
  static const Color lightAccent = Color(0xFF4F46E5);
  static const Color lightAccentHover = Color(0xFF4338CA);
  static const Color lightAccentSoft = Color(0xFFEEF2FF);
  static const Color lightOnline = Color(0xFF10B981);
  static const Color lightOnlineBg = Color(0xFFECFDF5);
  static const Color lightOnlineText = Color(0xFF047857);
  static const Color lightWarn = Color(0xFFF59E0B);
  static const Color lightWarnBg = Color(0xFFFFFBEB);
  static const Color lightWarnText = Color(0xFFB45309);
  static const Color lightDanger = Color(0xFFF05252);
  static const Color lightDangerHover = Color(0xFFDC2626);
  static const Color lightDangerBg = Color(0xFFFEF2F2);
  static const Color lightToolbarGlass = Color(0xE0F8FAFC);
  static const Color lightToolbarBorder = Color(0x1F0F172A);
  static const Color lightCardShadow = Color(0x0D0F172A);

  // Dark palette (matching 02-home-dark.png)
  static const Color darkCanvasBg = Color(0xFF0D0F14);
  static const Color darkSidebarBg = Color(0xFF12151C);
  static const Color darkTitlebarBg = Color(0xFF10131A);
  static const Color darkSurface = Color(0xFF181C26);
  static const Color darkSurfaceSubtle = Color(0xFF141821);
  static const Color darkSurfaceHover = Color(0xFF202634);
  static const Color darkBorder = Color(0x14FFFFFF);
  static const Color darkBorderStrong = Color(0x26FFFFFF);
  static const Color darkTextPrimary = Color(0xFFF3F4F6);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkTextTertiary = Color(0xFF6B7280);
  static const Color darkAccent = Color(0xFF6366F1);
  static const Color darkAccentHover = Color(0xFF818CF8);
  static const Color darkAccentSoft = Color(0x266366F1);
  static const Color darkOnline = Color(0xFF34D399);
  static const Color darkOnlineBg = Color(0x1A10B981);
  static const Color darkOnlineText = Color(0xFF34D399);
  static const Color darkWarn = Color(0xFFFBBF24);
  static const Color darkWarnBg = Color(0x1AF59E0B);
  static const Color darkWarnText = Color(0xFFFBBF24);
  static const Color darkDanger = Color(0xFFF05252);
  static const Color darkDangerHover = Color(0xFFEF4444);
  static const Color darkDangerBg = Color(0x26EF4444);
  static const Color darkToolbarGlass = Color(0xD8161B26);
  static const Color darkToolbarBorder = Color(0x26FFFFFF);
  static const Color darkCardShadow = Color(0x4D000000);
}

/// 桌面端主题扩展，供所有桌面页面与组件安全读取语义色。
class ModernThemeExtension extends ThemeExtension<ModernThemeExtension> {
  final bool isDark;
  final Color canvasBg;
  final Color sidebarBg;
  final Color titlebarBg;
  final Color surface;
  final Color surfaceSubtle;
  final Color surfaceHover;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color accent;
  final Color accentHover;
  final Color accentSoft;
  final Color online;
  final Color onlineBg;
  final Color onlineText;
  final Color warn;
  final Color warnBg;
  final Color warnText;
  final Color danger;
  final Color dangerHover;
  final Color dangerBg;
  final Color toolbarGlass;
  final Color toolbarBorder;
  final Color cardShadow;

  const ModernThemeExtension({
    required this.isDark,
    required this.canvasBg,
    required this.sidebarBg,
    required this.titlebarBg,
    required this.surface,
    required this.surfaceSubtle,
    required this.surfaceHover,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accent,
    required this.accentHover,
    required this.accentSoft,
    required this.online,
    required this.onlineBg,
    required this.onlineText,
    required this.warn,
    required this.warnBg,
    required this.warnText,
    required this.danger,
    required this.dangerHover,
    required this.dangerBg,
    required this.toolbarGlass,
    required this.toolbarBorder,
    required this.cardShadow,
  });

  static const ModernThemeExtension light = ModernThemeExtension(
    isDark: false,
    canvasBg: ModernColors.lightCanvasBg,
    sidebarBg: ModernColors.lightSidebarBg,
    titlebarBg: ModernColors.lightTitlebarBg,
    surface: ModernColors.lightSurface,
    surfaceSubtle: ModernColors.lightSurfaceSubtle,
    surfaceHover: ModernColors.lightSurfaceHover,
    border: ModernColors.lightBorder,
    borderStrong: ModernColors.lightBorderStrong,
    textPrimary: ModernColors.lightTextPrimary,
    textSecondary: ModernColors.lightTextSecondary,
    textTertiary: ModernColors.lightTextTertiary,
    accent: ModernColors.lightAccent,
    accentHover: ModernColors.lightAccentHover,
    accentSoft: ModernColors.lightAccentSoft,
    online: ModernColors.lightOnline,
    onlineBg: ModernColors.lightOnlineBg,
    onlineText: ModernColors.lightOnlineText,
    warn: ModernColors.lightWarn,
    warnBg: ModernColors.lightWarnBg,
    warnText: ModernColors.lightWarnText,
    danger: ModernColors.lightDanger,
    dangerHover: ModernColors.lightDangerHover,
    dangerBg: ModernColors.lightDangerBg,
    toolbarGlass: ModernColors.lightToolbarGlass,
    toolbarBorder: ModernColors.lightToolbarBorder,
    cardShadow: ModernColors.lightCardShadow,
  );

  static const ModernThemeExtension dark = ModernThemeExtension(
    isDark: true,
    canvasBg: ModernColors.darkCanvasBg,
    sidebarBg: ModernColors.darkSidebarBg,
    titlebarBg: ModernColors.darkTitlebarBg,
    surface: ModernColors.darkSurface,
    surfaceSubtle: ModernColors.darkSurfaceSubtle,
    surfaceHover: ModernColors.darkSurfaceHover,
    border: ModernColors.darkBorder,
    borderStrong: ModernColors.darkBorderStrong,
    textPrimary: ModernColors.darkTextPrimary,
    textSecondary: ModernColors.darkTextSecondary,
    textTertiary: ModernColors.darkTextTertiary,
    accent: ModernColors.darkAccent,
    accentHover: ModernColors.darkAccentHover,
    accentSoft: ModernColors.darkAccentSoft,
    online: ModernColors.darkOnline,
    onlineBg: ModernColors.darkOnlineBg,
    onlineText: ModernColors.darkOnlineText,
    warn: ModernColors.darkWarn,
    warnBg: ModernColors.darkWarnBg,
    warnText: ModernColors.darkWarnText,
    danger: ModernColors.darkDanger,
    dangerHover: ModernColors.darkDangerHover,
    dangerBg: ModernColors.darkDangerBg,
    toolbarGlass: ModernColors.darkToolbarGlass,
    toolbarBorder: ModernColors.darkToolbarBorder,
    cardShadow: ModernColors.darkCardShadow,
  );

  /// 安全获取当前主题扩展；单测若使用默认 ThemeData 也能平滑兜底。
  static ModernThemeExtension of(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<ModernThemeExtension>();
    if (ext != null) return ext;
    return theme.brightness == Brightness.dark ? dark : light;
  }

  @override
  ModernThemeExtension copyWith({
    bool? isDark,
    Color? canvasBg,
    Color? sidebarBg,
    Color? titlebarBg,
    Color? surface,
    Color? surfaceSubtle,
    Color? surfaceHover,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? accent,
    Color? accentHover,
    Color? accentSoft,
    Color? online,
    Color? onlineBg,
    Color? onlineText,
    Color? warn,
    Color? warnBg,
    Color? warnText,
    Color? danger,
    Color? dangerHover,
    Color? dangerBg,
    Color? toolbarGlass,
    Color? toolbarBorder,
    Color? cardShadow,
  }) {
    return ModernThemeExtension(
      isDark: isDark ?? this.isDark,
      canvasBg: canvasBg ?? this.canvasBg,
      sidebarBg: sidebarBg ?? this.sidebarBg,
      titlebarBg: titlebarBg ?? this.titlebarBg,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      accent: accent ?? this.accent,
      accentHover: accentHover ?? this.accentHover,
      accentSoft: accentSoft ?? this.accentSoft,
      online: online ?? this.online,
      onlineBg: onlineBg ?? this.onlineBg,
      onlineText: onlineText ?? this.onlineText,
      warn: warn ?? this.warn,
      warnBg: warnBg ?? this.warnBg,
      warnText: warnText ?? this.warnText,
      danger: danger ?? this.danger,
      dangerHover: dangerHover ?? this.dangerHover,
      dangerBg: dangerBg ?? this.dangerBg,
      toolbarGlass: toolbarGlass ?? this.toolbarGlass,
      toolbarBorder: toolbarBorder ?? this.toolbarBorder,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  ModernThemeExtension lerp(
      covariant ThemeExtension<ModernThemeExtension>? other, double t) {
    if (other is! ModernThemeExtension) return this;
    return ModernThemeExtension(
      isDark: t < 0.5 ? isDark : other.isDark,
      canvasBg: Color.lerp(canvasBg, other.canvasBg, t)!,
      sidebarBg: Color.lerp(sidebarBg, other.sidebarBg, t)!,
      titlebarBg: Color.lerp(titlebarBg, other.titlebarBg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      online: Color.lerp(online, other.online, t)!,
      onlineBg: Color.lerp(onlineBg, other.onlineBg, t)!,
      onlineText: Color.lerp(onlineText, other.onlineText, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      warnBg: Color.lerp(warnBg, other.warnBg, t)!,
      warnText: Color.lerp(warnText, other.warnText, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerHover: Color.lerp(dangerHover, other.dangerHover, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      toolbarGlass: Color.lerp(toolbarGlass, other.toolbarGlass, t)!,
      toolbarBorder: Color.lerp(toolbarBorder, other.toolbarBorder, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
    );
  }
}
