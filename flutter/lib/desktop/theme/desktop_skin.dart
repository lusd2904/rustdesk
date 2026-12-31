import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:file_picker/file_picker.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart' hide Dialog;
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/theme/modern_theme.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const String kOptionDesktopSkinId = 'desktop-skin-id';
const String kOptionDesktopSkinCustomColor = 'desktop-skin-custom-color';
const String kOptionDesktopSkinCustomImage = 'desktop-skin-custom-image';
const String kOptionDesktopSkinBlur = 'desktop-skin-blur';
const String kOptionDesktopSkinDim = 'desktop-skin-dim';
const String kOptionDesktopSkinDarkGlass = 'desktop-skin-dark-glass';
const String kOptionDesktopHomeLayout = 'desktop-home-layout';

enum DesktopSkinId {
  classic,
  sunrise,
  sunset,
  snow,
  auroraLight,
  auroraDark,
  customColor,
  customImage,
}

enum DesktopHomeLayout {
  stackedOverview,
  splitOverview,
}

class DesktopColorPreset {
  final String name;
  final Color primary;
  final Color secondary;
  final bool preferDarkGlass;

  const DesktopColorPreset({
    required this.name,
    required this.primary,
    required this.secondary,
    this.preferDarkGlass = false,
  });
}

const List<DesktopColorPreset> kDesktopSkinColorPresets = [
  DesktopColorPreset(
    name: '极光天青',
    primary: Color(0xFF0284C7),
    secondary: Color(0xFF38BDF8),
  ),
  DesktopColorPreset(
    name: '翡翠森林',
    primary: Color(0xFF059669),
    secondary: Color(0xFF34D399),
  ),
  DesktopColorPreset(
    name: '琥珀暖阳',
    primary: Color(0xFFEA580C),
    secondary: Color(0xFFFB923C),
  ),
  DesktopColorPreset(
    name: '樱花粉霞',
    primary: Color(0xFFDB2777),
    secondary: Color(0xFFF472B6),
  ),
  DesktopColorPreset(
    name: '皇家蔚蓝',
    primary: Color(0xFF2563EB),
    secondary: Color(0xFF60A5FA),
  ),
  DesktopColorPreset(
    name: '碧海青翠',
    primary: Color(0xFF0D9488),
    secondary: Color(0xFF2DD4BF),
  ),
  DesktopColorPreset(
    name: '魅影紫罗',
    primary: Color(0xFF7C3AED),
    secondary: Color(0xFFA78BFA),
    preferDarkGlass: true,
  ),
  DesktopColorPreset(
    name: '午夜靛蓝',
    primary: Color(0xFF4F46E5),
    secondary: Color(0xFF818CF8),
    preferDarkGlass: true,
  ),
  DesktopColorPreset(
    name: '落日珊瑚',
    primary: Color(0xFFE11D48),
    secondary: Color(0xFFFB7185),
    preferDarkGlass: true,
  ),
  DesktopColorPreset(
    name: '石墨暗夜',
    primary: Color(0xFF334155),
    secondary: Color(0xFF64748B),
    preferDarkGlass: true,
  ),
];

class DesktopSkinConfig {
  final DesktopSkinId skinId;
  final String customColorHex;
  final String customImagePath;
  final double blurRadius;
  final double dimOpacity;
  final bool darkGlass;
  final DesktopHomeLayout homeLayout;

  const DesktopSkinConfig({
    this.skinId = DesktopSkinId.sunrise,
    this.customColorHex = '#0284C7',
    this.customImagePath = '',
    this.blurRadius = 0.0,
    this.dimOpacity = 0.16,
    this.darkGlass = false,
    this.homeLayout = DesktopHomeLayout.stackedOverview,
  });

  bool get isGlassActive => skinId != DesktopSkinId.classic;

  bool get hasValidCustomImage =>
      customImagePath.isNotEmpty && File(customImagePath).existsSync();

  String? get scenicAssetPath {
    switch (skinId) {
      case DesktopSkinId.sunrise:
        return 'assets/skins/theme_bg_sunrise.jpg';
      case DesktopSkinId.sunset:
        return 'assets/skins/theme_bg_sunset.jpg';
      case DesktopSkinId.snow:
        return 'assets/skins/theme_bg_snow.jpg';
      default:
        return null;
    }
  }

  Alignment get scenicAlignment {
    switch (skinId) {
      case DesktopSkinId.snow:
        return const Alignment(0, 0.52);
      case DesktopSkinId.sunrise:
      case DesktopSkinId.sunset:
        return const Alignment(0, 0.44);
      default:
        return Alignment.center;
    }
  }

  String get displayLabel => skinDisplayName(skinId);

  static String skinDisplayName(DesktopSkinId id) {
    switch (id) {
      case DesktopSkinId.classic:
        return '经典纯净';
      case DesktopSkinId.sunrise:
        return '晨曦日出';
      case DesktopSkinId.sunset:
        return '暮色夕阳';
      case DesktopSkinId.snow:
        return '凛冬雪景';
      case DesktopSkinId.auroraLight:
        return '晴空极光';
      case DesktopSkinId.auroraDark:
        return '极夜深空';
      case DesktopSkinId.customColor:
        return '自定义色';
      case DesktopSkinId.customImage:
        return '自选壁纸';
    }
  }

  static String skinIdToStorage(DesktopSkinId id) {
    switch (id) {
      case DesktopSkinId.classic:
        return 'classic';
      case DesktopSkinId.sunrise:
        return 'sunrise';
      case DesktopSkinId.sunset:
        return 'sunset';
      case DesktopSkinId.snow:
        return 'snow';
      case DesktopSkinId.auroraLight:
        return 'aurora_light';
      case DesktopSkinId.auroraDark:
        return 'aurora_dark';
      case DesktopSkinId.customColor:
        return 'custom_color';
      case DesktopSkinId.customImage:
        return 'custom_image';
    }
  }

  static DesktopSkinId parseSkinId(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'classic':
        return DesktopSkinId.classic;
      case 'sunrise':
        return DesktopSkinId.sunrise;
      case 'sunset':
        return DesktopSkinId.sunset;
      case 'snow':
        return DesktopSkinId.snow;
      case 'aurora_light':
        return DesktopSkinId.auroraLight;
      case 'aurora_dark':
        return DesktopSkinId.auroraDark;
      case 'custom_color':
        return DesktopSkinId.customColor;
      case 'custom_image':
        return DesktopSkinId.customImage;
      default:
        return DesktopSkinId.sunrise;
    }
  }

  static String layoutToStorage(DesktopHomeLayout layout) {
    switch (layout) {
      case DesktopHomeLayout.stackedOverview:
        return 'stacked';
      case DesktopHomeLayout.splitOverview:
        return 'split';
    }
  }

  static DesktopHomeLayout parseHomeLayout(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'split':
        return DesktopHomeLayout.splitOverview;
      case 'stacked':
      default:
        return DesktopHomeLayout.stackedOverview;
    }
  }

  static Color parseHexColor(String hex, {Color fallback = const Color(0xFF0284C7)}) {
    final cleaned = hex.trim().replaceAll('#', '').toUpperCase();
    if (cleaned.length == 6) {
      final v = int.tryParse('FF$cleaned', radix: 16);
      if (v != null) return Color(v);
    } else if (cleaned.length == 8) {
      final v = int.tryParse(cleaned, radix: 16);
      if (v != null) return Color(v);
    }
    return fallback;
  }

  static String colorToHex(Color color) {
    final rgb = color.value & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  bool isDarkSurface(Brightness hostBrightness) {
    switch (skinId) {
      case DesktopSkinId.classic:
        return hostBrightness == Brightness.dark;
      case DesktopSkinId.sunrise:
      case DesktopSkinId.snow:
      case DesktopSkinId.auroraLight:
        return false;
      case DesktopSkinId.sunset:
      case DesktopSkinId.auroraDark:
        return true;
      case DesktopSkinId.customColor:
      case DesktopSkinId.customImage:
        return darkGlass;
    }
  }

  Color get customPrimaryColor => parseHexColor(customColorHex);

  Color get customSecondaryColor {
    final p = customPrimaryColor;
    for (final preset in kDesktopSkinColorPresets) {
      if ((preset.primary.value & 0x00FFFFFF) == (p.value & 0x00FFFFFF)) {
        return preset.secondary;
      }
    }
    final hsl = HSLColor.fromColor(p);
    return hsl
        .withHue((hsl.hue + 22) % 360)
        .withLightness((hsl.lightness + 0.12).clamp(0.25, 0.78))
        .toColor();
  }

  Color accentColor(bool isDark) {
    switch (skinId) {
      case DesktopSkinId.classic:
        return isDark ? ModernColors.darkAccent : ModernColors.lightAccent;
      case DesktopSkinId.sunrise:
        return const Color(0xFFEA580C);
      case DesktopSkinId.sunset:
        return const Color(0xFFFB923C);
      case DesktopSkinId.snow:
        return const Color(0xFF0284C7);
      case DesktopSkinId.auroraLight:
        return const Color(0xFF0284C7);
      case DesktopSkinId.auroraDark:
        return const Color(0xFF38BDF8);
      case DesktopSkinId.customColor:
      case DesktopSkinId.customImage:
        return isDark ? customSecondaryColor : customPrimaryColor;
    }
  }

  LinearGradient accentGradient(bool isDark) {
    switch (skinId) {
      case DesktopSkinId.classic:
        return LinearGradient(
          colors: isDark
              ? const [ModernColors.darkAccent, ModernColors.darkAccentHover]
              : const [ModernColors.lightAccent, ModernColors.lightAccentHover],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case DesktopSkinId.sunrise:
        return const LinearGradient(
          colors: [Color(0xFFEA580C), Color(0xFFF43F5E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case DesktopSkinId.sunset:
        return const LinearGradient(
          colors: [Color(0xFFF97316), Color(0xFFBE185D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case DesktopSkinId.snow:
        return const LinearGradient(
          colors: [Color(0xFF0284C7), Color(0xFF38BDF8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case DesktopSkinId.auroraLight:
        return const LinearGradient(
          colors: [Color(0xFF0284C7), Color(0xFF4F46E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case DesktopSkinId.auroraDark:
        return const LinearGradient(
          colors: [Color(0xFF00C3FF), Color(0xFF6366F1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case DesktopSkinId.customColor:
      case DesktopSkinId.customImage:
        return LinearGradient(
          colors: [customPrimaryColor, customSecondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  Color glassFill(bool isDark) {
    switch (skinId) {
      case DesktopSkinId.classic:
        return isDark ? ModernColors.darkSurface : ModernColors.lightSurface;
      case DesktopSkinId.sunrise:
        return const Color(0xFFFFFCF8).withOpacity(0.68);
      case DesktopSkinId.sunset:
        return const Color(0xFF1A0D24).withOpacity(0.56);
      case DesktopSkinId.snow:
        return Colors.white.withOpacity(0.68);
      case DesktopSkinId.auroraLight:
        return Colors.white.withOpacity(0.68);
      case DesktopSkinId.auroraDark:
        return const Color(0xFF0F172A).withOpacity(0.58);
      case DesktopSkinId.customColor:
      case DesktopSkinId.customImage:
        return isDark
            ? const Color(0xFF0F172A).withOpacity(0.58)
            : Colors.white.withOpacity(0.68);
    }
  }

  Color glassFillStrong(bool isDark) {
    switch (skinId) {
      case DesktopSkinId.classic:
        return isDark ? ModernColors.darkSurface : ModernColors.lightSurface;
      case DesktopSkinId.sunrise:
        return const Color(0xFFFFFCF8).withOpacity(0.84);
      case DesktopSkinId.sunset:
        return const Color(0xFF1A0D24).withOpacity(0.72);
      case DesktopSkinId.snow:
      case DesktopSkinId.auroraLight:
        return Colors.white.withOpacity(0.84);
      case DesktopSkinId.auroraDark:
        return const Color(0xFF0F172A).withOpacity(0.74);
      case DesktopSkinId.customColor:
      case DesktopSkinId.customImage:
        return isDark
            ? const Color(0xFF0F172A).withOpacity(0.74)
            : Colors.white.withOpacity(0.84);
    }
  }

  Color glassFillSoft(bool isDark) {
    switch (skinId) {
      case DesktopSkinId.classic:
        return isDark
            ? ModernColors.darkSurfaceSubtle
            : ModernColors.lightSurfaceSubtle;
      case DesktopSkinId.sunrise:
        return const Color(0xFFFFFAF5).withOpacity(0.48);
      case DesktopSkinId.sunset:
        return const Color(0xFF1A0D24).withOpacity(0.38);
      case DesktopSkinId.snow:
      case DesktopSkinId.auroraLight:
        return Colors.white.withOpacity(0.50);
      case DesktopSkinId.auroraDark:
        return const Color(0xFF0F172A).withOpacity(0.42);
      case DesktopSkinId.customColor:
      case DesktopSkinId.customImage:
        return isDark
            ? const Color(0xFF0F172A).withOpacity(0.42)
            : Colors.white.withOpacity(0.50);
    }
  }

  Color glassBorder(bool isDark) {
    if (!isGlassActive) {
      return isDark ? ModernColors.darkBorder : ModernColors.lightBorder;
    }
    if (isDark) {
      return Colors.white.withOpacity(skinId == DesktopSkinId.sunset ? 0.22 : 0.18);
    }
    return Colors.white.withOpacity(skinId == DesktopSkinId.snow ? 0.88 : 0.78);
  }

  Color titlebarGlassFill(bool isDark) {
    switch (skinId) {
      case DesktopSkinId.classic:
        return isDark
            ? ModernColors.darkTitlebarBg
            : ModernColors.lightTitlebarBg;
      case DesktopSkinId.sunrise:
        return const Color(0xFFFFFAF5).withOpacity(0.56);
      case DesktopSkinId.sunset:
        return const Color(0xFF1A0D24).withOpacity(0.52);
      case DesktopSkinId.snow:
        return const Color(0xFFF8FCFF).withOpacity(0.58);
      case DesktopSkinId.auroraLight:
        return Colors.white.withOpacity(0.56);
      case DesktopSkinId.auroraDark:
        return const Color(0xFF0B1224).withOpacity(0.56);
      case DesktopSkinId.customColor:
      case DesktopSkinId.customImage:
        return isDark
            ? const Color(0xFF0B1224).withOpacity(0.56)
            : Colors.white.withOpacity(0.56);
    }
  }

  ModernThemeExtension resolveModernTheme(Brightness hostBrightness) {
    final isDark = isDarkSurface(hostBrightness);
    final base = isDark ? ModernThemeExtension.dark : ModernThemeExtension.light;
    if (!isGlassActive) return base;

    final accent = accentColor(isDark);
    final accentSoft = accent.withOpacity(isDark ? 0.20 : 0.13);
    final textPrimary = skinId == DesktopSkinId.sunrise
        ? const Color(0xFF1C1917)
        : skinId == DesktopSkinId.sunset
            ? const Color(0xFFFDF4FF)
            : (isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A));
    final textSecondary = skinId == DesktopSkinId.sunrise
        ? const Color(0xFF57534E)
        : skinId == DesktopSkinId.sunset
            ? const Color(0xFFE2D4EC)
            : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569));
    final textTertiary = skinId == DesktopSkinId.sunrise
        ? const Color(0xFF78716C)
        : skinId == DesktopSkinId.sunset
            ? const Color(0xFFBDA6CF)
            : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B));

    return base.copyWith(
      isDark: isDark,
      canvasBg: Colors.transparent,
      sidebarBg: glassFillSoft(isDark),
      titlebarBg: titlebarGlassFill(isDark),
      surface: glassFill(isDark),
      surfaceSubtle: glassFillSoft(isDark),
      surfaceHover: isDark
          ? Colors.white.withOpacity(0.10)
          : Colors.white.withOpacity(0.86),
      border: glassBorder(isDark),
      borderStrong: isDark
          ? Colors.white.withOpacity(0.26)
          : const Color(0xFF0F172A).withOpacity(0.12),
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textTertiary: textTertiary,
      accent: accent,
      accentHover: accent.withOpacity(0.88),
      accentSoft: accentSoft,
    );
  }

  DesktopSkinConfig copyWith({
    DesktopSkinId? skinId,
    String? customColorHex,
    String? customImagePath,
    double? blurRadius,
    double? dimOpacity,
    bool? darkGlass,
    DesktopHomeLayout? homeLayout,
  }) {
    return DesktopSkinConfig(
      skinId: skinId ?? this.skinId,
      customColorHex: customColorHex ?? this.customColorHex,
      customImagePath: customImagePath ?? this.customImagePath,
      blurRadius: blurRadius ?? this.blurRadius,
      dimOpacity: dimOpacity ?? this.dimOpacity,
      darkGlass: darkGlass ?? this.darkGlass,
      homeLayout: homeLayout ?? this.homeLayout,
    );
  }
}

class DesktopSkinController {
  DesktopSkinController._();

  static final DesktopSkinController instance = DesktopSkinController._();

  final Rx<DesktopSkinConfig> config = const DesktopSkinConfig().obs;
  bool _loaded = false;

  void ensureLoaded() {
    if (_loaded) return;
    _loaded = true;
    reloadFromStorage();
  }

  void reloadFromStorage() {
    String readOpt(String key) {
      try {
        return bind.mainGetLocalOption(key: key);
      } catch (_) {
        return '';
      }
    }

    final skinRaw = readOpt(kOptionDesktopSkinId);
    final colorRaw = readOpt(kOptionDesktopSkinCustomColor);
    final imgRaw = readOpt(kOptionDesktopSkinCustomImage);
    final blurRaw = double.tryParse(readOpt(kOptionDesktopSkinBlur));
    final dimRaw = double.tryParse(readOpt(kOptionDesktopSkinDim));
    final darkGlassRaw = readOpt(kOptionDesktopSkinDarkGlass);
    final layoutRaw = readOpt(kOptionDesktopHomeLayout);

    config.value = DesktopSkinConfig(
      skinId: skinRaw.isEmpty
          ? DesktopSkinId.sunrise
          : DesktopSkinConfig.parseSkinId(skinRaw),
      customColorHex: colorRaw.isEmpty ? '#0284C7' : colorRaw,
      customImagePath: imgRaw,
      blurRadius: (blurRaw ?? 0.0).clamp(0.0, 20.0),
      dimOpacity: (dimRaw ?? 0.16).clamp(0.0, 0.70),
      darkGlass: darkGlassRaw == 'Y',
      homeLayout: DesktopSkinConfig.parseHomeLayout(layoutRaw),
    );
  }

  @visibleForTesting
  void resetForTest([DesktopSkinConfig next = const DesktopSkinConfig()]) {
    _loaded = true;
    config.value = next;
  }

  Future<void> _saveOpt(String key, String value) async {
    try {
      await bind.mainSetLocalOption(key: key, value: value);
    } catch (_) {}
  }

  Future<void> setSkin(DesktopSkinId id, {bool syncThemeMode = true}) async {
    ensureLoaded();
    final next = config.value.copyWith(skinId: id);
    config.value = next;
    await _saveOpt(
      kOptionDesktopSkinId,
      DesktopSkinConfig.skinIdToStorage(id),
    );
    if (syncThemeMode && id != DesktopSkinId.classic && !isOptionFixed(kCommConfKeyTheme)) {
      final targetDark = next.isDarkSurface(Brightness.light);
      final targetMode = targetDark ? ThemeMode.dark : ThemeMode.light;
      try {
        await MyTheme.changeDarkMode(targetMode);
      } catch (_) {}
    }
  }

  Future<void> setCustomColor(
    Color color, {
    bool? darkGlass,
    bool activateSkin = true,
  }) async {
    ensureLoaded();
    final hex = DesktopSkinConfig.colorToHex(color);
    final resolvedDark = darkGlass ?? (color.computeLuminance() < 0.24);
    final next = config.value.copyWith(
      skinId: activateSkin ? DesktopSkinId.customColor : config.value.skinId,
      customColorHex: hex,
      darkGlass: resolvedDark,
    );
    config.value = next;
    await _saveOpt(kOptionDesktopSkinCustomColor, hex);
    await _saveOpt(kOptionDesktopSkinDarkGlass, resolvedDark ? 'Y' : '');
    if (activateSkin) {
      await _saveOpt(
        kOptionDesktopSkinId,
        DesktopSkinConfig.skinIdToStorage(DesktopSkinId.customColor),
      );
      if (!isOptionFixed(kCommConfKeyTheme)) {
        try {
          await MyTheme.changeDarkMode(
              resolvedDark ? ThemeMode.dark : ThemeMode.light);
        } catch (_) {}
      }
    }
  }

  Future<bool> pickAndSaveCustomImage() async {
    ensureLoaded();
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      dialogTitle: '选择壁纸图片',
    );
    final srcPath = result?.files.single.path;
    if (srcPath == null || srcPath.isEmpty) return false;
    final srcFile = File(srcPath);
    if (!srcFile.existsSync()) return false;

    String savedPath = srcPath;
    try {
      final dir = await getApplicationSupportDirectory();
      final skinsDir = Directory(p.join(dir.path, 'skins'));
      if (!skinsDir.existsSync()) {
        skinsDir.createSync(recursive: true);
      }
      for (final entity in skinsDir.listSync()) {
        if (entity is File &&
            p.basename(entity.path).startsWith('custom_wallpaper_')) {
          try {
            entity.deleteSync();
          } catch (_) {}
        }
      }
      final ext = p.extension(srcPath).isEmpty ? '.jpg' : p.extension(srcPath);
      final ts = DateTime.now().millisecondsSinceEpoch;
      final dest = File(p.join(skinsDir.path, 'custom_wallpaper_$ts$ext'));
      await srcFile.copy(dest.path);
      savedPath = dest.path;
    } catch (_) {
      savedPath = srcPath;
    }

    await setCustomImagePath(savedPath);
    return true;
  }

  Future<void> setCustomImagePath(String path) async {
    ensureLoaded();
    final next = config.value.copyWith(
      skinId: DesktopSkinId.customImage,
      customImagePath: path,
    );
    config.value = next;
    await _saveOpt(kOptionDesktopSkinCustomImage, path);
    await _saveOpt(
      kOptionDesktopSkinId,
      DesktopSkinConfig.skinIdToStorage(DesktopSkinId.customImage),
    );
  }

  Future<void> clearCustomImage() async {
    ensureLoaded();
    final oldPath = config.value.customImagePath;
    final nextId = config.value.skinId == DesktopSkinId.customImage
        ? DesktopSkinId.sunrise
        : config.value.skinId;
    config.value = config.value.copyWith(
      skinId: nextId,
      customImagePath: '',
    );
    await _saveOpt(kOptionDesktopSkinCustomImage, '');
    await _saveOpt(
      kOptionDesktopSkinId,
      DesktopSkinConfig.skinIdToStorage(nextId),
    );
    if (oldPath.isNotEmpty) {
      try {
        final f = File(oldPath);
        if (f.existsSync() && p.basename(oldPath).startsWith('custom_wallpaper_')) {
          f.deleteSync();
        }
      } catch (_) {}
    }
  }

  Future<void> setBlurRadius(double value) async {
    ensureLoaded();
    final clamped = value.clamp(0.0, 20.0);
    config.value = config.value.copyWith(blurRadius: clamped);
    await _saveOpt(kOptionDesktopSkinBlur, clamped.toStringAsFixed(1));
  }

  Future<void> setDimOpacity(double value) async {
    ensureLoaded();
    final clamped = value.clamp(0.0, 0.70);
    config.value = config.value.copyWith(dimOpacity: clamped);
    await _saveOpt(kOptionDesktopSkinDim, clamped.toStringAsFixed(2));
  }

  Future<void> setDarkGlass(bool dark) async {
    ensureLoaded();
    config.value = config.value.copyWith(darkGlass: dark);
    await _saveOpt(kOptionDesktopSkinDarkGlass, dark ? 'Y' : '');
    if ((config.value.skinId == DesktopSkinId.customColor ||
            config.value.skinId == DesktopSkinId.customImage) &&
        !isOptionFixed(kCommConfKeyTheme)) {
      try {
        await MyTheme.changeDarkMode(dark ? ThemeMode.dark : ThemeMode.light);
      } catch (_) {}
    }
  }

  Future<void> setHomeLayout(DesktopHomeLayout layout) async {
    ensureLoaded();
    config.value = config.value.copyWith(homeLayout: layout);
    await _saveOpt(
      kOptionDesktopHomeLayout,
      DesktopSkinConfig.layoutToStorage(layout),
    );
  }
}

/// 顶层皮肤主题与背景注入容器：统一渲染全窗背景并向子树提供皮肤派生主题。
class DesktopSkinScope extends StatelessWidget {
  final Widget child;
  final double extraBackdropBlur;

  const DesktopSkinScope({
    Key? key,
    required this.child,
    this.extraBackdropBlur = 0.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    DesktopSkinController.instance.ensureLoaded();
    return Obx(() {
      final cfg = DesktopSkinController.instance.config.value;
      final baseTheme = Theme.of(context);
      final isDark = cfg.isDarkSurface(baseTheme.brightness);
      final resolvedModern = cfg.resolveModernTheme(baseTheme.brightness);

      final existingExts = Map<Object, ThemeExtension<dynamic>>.from(
        baseTheme.extensions,
      );
      existingExts[ModernThemeExtension] = resolvedModern;

      final derivedTheme = cfg.isGlassActive
          ? baseTheme.copyWith(
              brightness: isDark ? Brightness.dark : Brightness.light,
              colorScheme: baseTheme.colorScheme.copyWith(
                brightness: isDark ? Brightness.dark : Brightness.light,
                primary: resolvedModern.accent,
              ),
              extensions: existingExts.values,
            )
          : baseTheme;

      return Theme(
        data: derivedTheme,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (cfg.isGlassActive)
              Positioned.fill(
                child: DesktopSkinBackdrop(
                  config: cfg,
                  extraBlur: extraBackdropBlur,
                ),
              ),
            child,
          ],
        ),
      );
    });
  }
}

/// 全窗动态皮肤背景（云壳 5 套内置皮肤 + 自定义极光色 + 自定义本地壁纸）
class DesktopSkinBackdrop extends StatelessWidget {
  final DesktopSkinConfig config;
  final double extraBlur;

  const DesktopSkinBackdrop({
    Key? key,
    required this.config,
    this.extraBlur = 0.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = config.isDarkSurface(Theme.of(context).brightness);
    final effectiveBlur = (config.blurRadius + extraBlur).clamp(0.0, 24.0);

    Widget content;
    switch (config.skinId) {
      case DesktopSkinId.classic:
        return const SizedBox.shrink();
      case DesktopSkinId.auroraLight:
        content = _AuroraBackdrop(isDark: false);
        break;
      case DesktopSkinId.auroraDark:
        content = _AuroraBackdrop(isDark: true);
        break;
      case DesktopSkinId.sunrise:
      case DesktopSkinId.sunset:
      case DesktopSkinId.snow:
        content = _ScenicBackdrop(
          assetPath: config.scenicAssetPath!,
          alignment: config.scenicAlignment,
          fallbackColor: config.skinId == DesktopSkinId.sunset
              ? const Color(0xFF1D1028)
              : config.skinId == DesktopSkinId.snow
                  ? const Color(0xFFE6F0FA)
                  : const Color(0xFFFCE7D8),
          tintColor: config.skinId == DesktopSkinId.sunset
              ? const Color(0xFF1A0D24).withOpacity(0.14)
              : config.skinId == DesktopSkinId.snow
                  ? const Color(0xFFF0F9FF).withOpacity(0.08)
                  : const Color(0xFFFFF7ED).withOpacity(0.08),
          blurRadius: effectiveBlur,
        );
        break;
      case DesktopSkinId.customColor:
        content = _CustomColorBackdrop(
          primary: config.customPrimaryColor,
          secondary: config.customSecondaryColor,
          isDark: isDark,
        );
        break;
      case DesktopSkinId.customImage:
        if (config.hasValidCustomImage) {
          content = _CustomFileBackdrop(
            filePath: config.customImagePath,
            isDark: isDark,
            blurRadius: effectiveBlur,
            dimOpacity: config.dimOpacity,
          );
        } else {
          content = _AuroraBackdrop(isDark: isDark);
        }
        break;
    }

    return RepaintBoundary(child: content);
  }
}

class _AuroraBackdrop extends StatelessWidget {
  final bool isDark;
  const _AuroraBackdrop({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF020617) : const Color(0xFFE2E8F0),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.78, -0.66),
                radius: 0.95,
                colors: [
                  (isDark ? const Color(0xFF3B82F6) : const Color(0xFF60A5FA))
                      .withOpacity(isDark ? 0.44 : 0.55),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.80, 0.68),
                radius: 0.95,
                colors: [
                  (isDark ? const Color(0xFF9333EA) : const Color(0xFFC084FC))
                      .withOpacity(isDark ? 0.40 : 0.48),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.05,
                colors: [
                  (isDark ? const Color(0xFF10B981) : const Color(0xFF34D399))
                      .withOpacity(isDark ? 0.22 : 0.34),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomColorBackdrop extends StatelessWidget {
  final Color primary;
  final Color secondary;
  final bool isDark;

  const _CustomColorBackdrop({
    required this.primary,
    required this.secondary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0B1120) : const Color(0xFFF1F5F9),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.74, -0.68),
                radius: 1.05,
                colors: [
                  primary.withOpacity(isDark ? 0.54 : 0.44),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.76, 0.72),
                radius: 1.05,
                colors: [
                  secondary.withOpacity(isDark ? 0.46 : 0.38),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScenicBackdrop extends StatelessWidget {
  final String assetPath;
  final Alignment alignment;
  final Color fallbackColor;
  final Color tintColor;
  final double blurRadius;

  const _ScenicBackdrop({
    required this.assetPath,
    required this.alignment,
    required this.fallbackColor,
    required this.tintColor,
    required this.blurRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget img = Image.asset(
      assetPath,
      fit: BoxFit.cover,
      alignment: alignment,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, __, ___) => ColoredBox(color: fallbackColor),
    );
    if (blurRadius > 0.2) {
      img = ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: blurRadius,
          sigmaY: blurRadius,
          tileMode: TileMode.clamp,
        ),
        child: img,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: fallbackColor),
        img,
        ColoredBox(color: tintColor),
      ],
    );
  }
}

class _CustomFileBackdrop extends StatelessWidget {
  final String filePath;
  final bool isDark;
  final double blurRadius;
  final double dimOpacity;

  const _CustomFileBackdrop({
    required this.filePath,
    required this.isDark,
    required this.blurRadius,
    required this.dimOpacity,
  });

  @override
  Widget build(BuildContext context) {
    Widget img = Image.file(
      File(filePath),
      fit: BoxFit.cover,
      alignment: Alignment.center,
      cacheWidth: 1920,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, __, ___) => _AuroraBackdrop(isDark: isDark),
    );
    if (blurRadius > 0.2) {
      img = ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: blurRadius,
          sigmaY: blurRadius,
          tileMode: TileMode.clamp,
        ),
        child: img,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: isDark ? const Color(0xFF020617) : const Color(0xFF0F172A),
        ),
        img,
        ColoredBox(color: Colors.black.withOpacity(dimOpacity.clamp(0.0, 0.72))),
      ],
    );
  }
}

/// 液态玻璃卡片容器：皮肤启用时呈现磨砂通透与 1px 高光亮边，经典模式自动回归纯色卡片。
class DesktopGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final bool strong;
  final bool soft;
  final double blurSigma;

  const DesktopGlassCard({
    Key? key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 15.0,
    this.strong = false,
    this.soft = false,
    this.blurSigma = 18.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cfg = DesktopSkinController.instance.config.value;
      final modern = ModernThemeExtension.of(context);
      final isDark = cfg.isDarkSurface(Theme.of(context).brightness);

      final fill = strong
          ? cfg.glassFillStrong(isDark)
          : soft
              ? cfg.glassFillSoft(isDark)
              : cfg.glassFill(isDark);
      final borderColor = cfg.glassBorder(isDark);

      final decorated = Container(
        padding: padding,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                cfg.isGlassActive
                    ? (isDark ? 0.24 : 0.06)
                    : (modern.isDark ? 0.0 : 0.04),
              ),
              blurRadius: cfg.isGlassActive ? 18 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: child,
      );

      final content = cfg.isGlassActive
          ? ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: blurSigma,
                  sigmaY: blurSigma,
                ),
                child: decorated,
              ),
            )
          : decorated;

      if (margin != null) {
        return Padding(padding: margin!, child: content);
      }
      return content;
    });
  }
}

/// 标题栏右侧一键皮肤入口胶囊按钮
class DesktopSkinTitlebarButton extends StatefulWidget {
  const DesktopSkinTitlebarButton({Key? key}) : super(key: key);

  @override
  State<DesktopSkinTitlebarButton> createState() =>
      _DesktopSkinTitlebarButtonState();
}

class _DesktopSkinTitlebarButtonState extends State<DesktopSkinTitlebarButton> {
  final RxBool _hovered = false.obs;

  @override
  Widget build(BuildContext context) {
    DesktopSkinController.instance.ensureLoaded();
    return Obx(() {
      final cfg = DesktopSkinController.instance.config.value;
      final hovered = _hovered.value;
      final modern = ModernThemeExtension.of(context);
      final isDark = cfg.isDarkSurface(Theme.of(context).brightness);
      final bg = hovered
          ? cfg.glassFillStrong(isDark)
          : (cfg.isGlassActive ? cfg.glassFill(isDark) : modern.surface);

      return Tooltip(
        message: '外观皮肤与主页布局',
        child: InkWell(
          key: const ValueKey('desktop_skin_picker_btn'),
          borderRadius: BorderRadius.circular(999),
          onHover: (v) => _hovered.value = v,
          onTap: () => showDesktopSkinPickerDialog(context),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: 24,
            margin: const EdgeInsets.only(right: 4),
            padding: const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: hovered ? modern.accent : cfg.glassBorder(isDark),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.palette_outlined,
                  size: 13,
                  color: modern.accent,
                ),
                const SizedBox(width: 5),
                Text(
                  cfg.displayLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: modern.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// 皮肤工坊弹窗：内置 5 套云壳皮肤 + 经典纯净 + 自定义颜色 + 本地上传壁纸 + 布局切换
Future<void> showDesktopSkinPickerDialog(BuildContext context) async {
  DesktopSkinController.instance.ensureLoaded();
  await showDialog<void>(
    context: context,
    builder: (ctx) => const _DesktopSkinPickerDialog(),
  );
}

class _DesktopSkinPickerDialog extends StatelessWidget {
  const _DesktopSkinPickerDialog();

  @override
  Widget build(BuildContext context) {
    final ctrl = DesktopSkinController.instance;
    return Obx(() {
      final cfg = ctrl.config.value;
      final isDark = cfg.isDarkSurface(Theme.of(context).brightness);
      final modern = cfg.resolveModernTheme(Theme.of(context).brightness);
      final dialogBg =
          isDark ? const Color(0xFF141925) : const Color(0xFFFFFFFF);
      final subtleBg =
          isDark ? const Color(0xFF1C2333) : const Color(0xFFF6F7FB);
      final borderCol =
          isDark ? Colors.white.withOpacity(0.12) : const Color(0xFFE5E7EB);

      return Dialog(
        backgroundColor: dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderCol),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 620),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
                child: Row(
                  children: [
                    Icon(Icons.palette_rounded, size: 19, color: modern.accent),
                    const SizedBox(width: 8),
                    Text(
                      '外观皮肤与主页布局',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: modern.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(Icons.close_rounded,
                          size: 18, color: modern.textSecondary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: borderCol),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle('预设皮肤（云壳风格 + 经典纯净）', modern),
                      const SizedBox(height: 10),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 4,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.48,
                        children: [
                          _SkinGridTile(
                            id: DesktopSkinId.sunrise,
                            subtitle: '雪山暖金',
                            selected: cfg.skinId == DesktopSkinId.sunrise,
                            modern: modern,
                            borderCol: borderCol,
                            preview: Image.asset(
                              'assets/skins/theme_bg_sunrise.jpg',
                              fit: BoxFit.cover,
                              alignment: const Alignment(0, 0.5),
                            ),
                            onTap: () => ctrl.setSkin(DesktopSkinId.sunrise),
                          ),
                          _SkinGridTile(
                            id: DesktopSkinId.sunset,
                            subtitle: '紫霞落日',
                            selected: cfg.skinId == DesktopSkinId.sunset,
                            modern: modern,
                            borderCol: borderCol,
                            preview: Image.asset(
                              'assets/skins/theme_bg_sunset.jpg',
                              fit: BoxFit.cover,
                              alignment: const Alignment(0, 0.5),
                            ),
                            onTap: () => ctrl.setSkin(DesktopSkinId.sunset),
                          ),
                          _SkinGridTile(
                            id: DesktopSkinId.snow,
                            subtitle: '极简初雪',
                            selected: cfg.skinId == DesktopSkinId.snow,
                            modern: modern,
                            borderCol: borderCol,
                            preview: Image.asset(
                              'assets/skins/theme_bg_snow.jpg',
                              fit: BoxFit.cover,
                              alignment: const Alignment(0, 0.55),
                            ),
                            onTap: () => ctrl.setSkin(DesktopSkinId.snow),
                          ),
                          _SkinGridTile(
                            id: DesktopSkinId.auroraLight,
                            subtitle: '浅色极光',
                            selected: cfg.skinId == DesktopSkinId.auroraLight,
                            modern: modern,
                            borderCol: borderCol,
                            preview: const _AuroraBackdrop(isDark: false),
                            onTap: () =>
                                ctrl.setSkin(DesktopSkinId.auroraLight),
                          ),
                          _SkinGridTile(
                            id: DesktopSkinId.auroraDark,
                            subtitle: '赛博深空',
                            selected: cfg.skinId == DesktopSkinId.auroraDark,
                            modern: modern,
                            borderCol: borderCol,
                            preview: const _AuroraBackdrop(isDark: true),
                            onTap: () => ctrl.setSkin(DesktopSkinId.auroraDark),
                          ),
                          _SkinGridTile(
                            id: DesktopSkinId.classic,
                            subtitle: '纯净无背景',
                            selected: cfg.skinId == DesktopSkinId.classic,
                            modern: modern,
                            borderCol: borderCol,
                            preview: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0xFFF6F7FB),
                                    const Color(0xFF181C26),
                                  ],
                                  stops: const [0.49, 0.51],
                                ),
                              ),
                            ),
                            onTap: () => ctrl.setSkin(DesktopSkinId.classic),
                          ),
                          _SkinGridTile(
                            id: DesktopSkinId.customColor,
                            subtitle: cfg.customColorHex,
                            selected: cfg.skinId == DesktopSkinId.customColor,
                            modern: modern,
                            borderCol: borderCol,
                            preview: _CustomColorBackdrop(
                              primary: cfg.customPrimaryColor,
                              secondary: cfg.customSecondaryColor,
                              isDark: cfg.darkGlass,
                            ),
                            onTap: () =>
                                ctrl.setSkin(DesktopSkinId.customColor),
                          ),
                          _SkinGridTile(
                            id: DesktopSkinId.customImage,
                            subtitle: cfg.hasValidCustomImage ? '已选图片' : '点此选图',
                            selected: cfg.skinId == DesktopSkinId.customImage,
                            modern: modern,
                            borderCol: borderCol,
                            preview: cfg.hasValidCustomImage
                                ? Image.file(
                                    File(cfg.customImagePath),
                                    fit: BoxFit.cover,
                                    cacheWidth: 320,
                                  )
                                : Container(
                                    color: subtleBg,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.add_photo_alternate_outlined,
                                      size: 20,
                                      color: modern.textSecondary,
                                    ),
                                  ),
                            onTap: () async {
                              if (cfg.hasValidCustomImage) {
                                await ctrl.setSkin(DesktopSkinId.customImage);
                              } else {
                                await ctrl.pickAndSaveCustomImage();
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _sectionTitle('自定义主题色', modern),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: subtleBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderCol),
                        ),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            ...kDesktopSkinColorPresets.map((preset) {
                              final active = cfg.skinId ==
                                      DesktopSkinId.customColor &&
                                  (cfg.customPrimaryColor.value & 0x00FFFFFF) ==
                                      (preset.primary.value & 0x00FFFFFF);
                              return Tooltip(
                                message: preset.name,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () => ctrl.setCustomColor(
                                    preset.primary,
                                    darkGlass: preset.preferDarkGlass,
                                  ),
                                  child: Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          preset.primary,
                                          preset.secondary,
                                        ],
                                      ),
                                      border: Border.all(
                                        color: active
                                            ? modern.textPrimary
                                            : Colors.white.withOpacity(0.7),
                                        width: active ? 2.5 : 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: modern.textPrimary,
                                side: BorderSide(color: borderCol),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                minimumSize: const Size(0, 30),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: Icon(Icons.colorize_rounded,
                                  size: 14, color: modern.accent),
                              label: const Text('自由取色器',
                                  style: TextStyle(fontSize: 12)),
                              onPressed: () async {
                                Color picked = cfg.customPrimaryColor;
                                final ok = await ColorPicker(
                                  color: picked,
                                  onColorChanged: (c) => picked = c,
                                  pickersEnabled: const <ColorPickerType, bool>{
                                    ColorPickerType.wheel: true,
                                    ColorPickerType.primary: true,
                                    ColorPickerType.accent: false,
                                  },
                                  showColorCode: true,
                                  colorCodeHasColor: true,
                                  heading: const Text('选择自定义皮肤主色'),
                                ).showPickerDialog(context);
                                if (ok) {
                                  await ctrl.setCustomColor(picked);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _sectionTitle('上传本地图片作为壁纸 & 材质微调', modern),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: subtleBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderCol),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    elevation: 0,
                                    backgroundColor: modern.accent,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  icon: const Icon(Icons.upload_rounded,
                                      size: 15),
                                  label: Text(
                                    cfg.hasValidCustomImage
                                        ? '更换本地壁纸'
                                        : '选择本地图片',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  onPressed: () => ctrl.pickAndSaveCustomImage(),
                                ),
                                if (cfg.hasValidCustomImage) ...[
                                  const SizedBox(width: 8),
                                  TextButton(
                                    onPressed: () => ctrl.clearCustomImage(),
                                    child: Text(
                                      '移除壁纸',
                                      style: TextStyle(
                                          fontSize: 12, color: modern.danger),
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '深色玻璃',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: modern.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Switch(
                                      value: cfg.darkGlass,
                                      activeColor: Colors.white,
                                      activeTrackColor: modern.accent,
                                      inactiveThumbColor: Colors.white,
                                      inactiveTrackColor: borderCol,
                                      onChanged: (v) => ctrl.setDarkGlass(v),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                SizedBox(
                                  width: 66,
                                  child: Text(
                                    '背景模糊',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: modern.textSecondary),
                                  ),
                                ),
                                Expanded(
                                  child: Slider(
                                    value: cfg.blurRadius,
                                    min: 0,
                                    max: 16,
                                    divisions: 16,
                                    activeColor: modern.accent,
                                    onChanged: (v) => ctrl.setBlurRadius(v),
                                  ),
                                ),
                                SizedBox(
                                  width: 34,
                                  child: Text(
                                    '${cfg.blurRadius.round()}px',
                                    textAlign: TextAlign.right,
                                    style: ModernTypography.monoStyle(
                                      fontSize: 11,
                                      color: modern.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                SizedBox(
                                  width: 66,
                                  child: Text(
                                    '压暗遮罩',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: modern.textSecondary),
                                  ),
                                ),
                                Expanded(
                                  child: Slider(
                                    value: cfg.dimOpacity,
                                    min: 0.0,
                                    max: 0.60,
                                    divisions: 12,
                                    activeColor: modern.accent,
                                    onChanged: (v) => ctrl.setDimOpacity(v),
                                  ),
                                ),
                                SizedBox(
                                  width: 34,
                                  child: Text(
                                    '${(cfg.dimOpacity * 100).round()}%',
                                    textAlign: TextAlign.right,
                                    style: ModernTypography.monoStyle(
                                      fontSize: 11,
                                      color: modern.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _sectionTitle('主页一屏总览布局（同步设置页）', modern),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _LayoutOptionTile(
                              title: '上下通栏一屏总览',
                              subtitle: '上名片状态 · 下通栏设备（推荐）',
                              selected: cfg.homeLayout ==
                                  DesktopHomeLayout.stackedOverview,
                              modern: modern,
                              borderCol: borderCol,
                              subtleBg: subtleBg,
                              onTap: () => ctrl.setHomeLayout(
                                  DesktopHomeLayout.stackedOverview),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _LayoutOptionTile(
                              title: '左右双浮卡一屏总览',
                              subtitle: '左本机名片 · 右设备卡片',
                              selected: cfg.homeLayout ==
                                  DesktopHomeLayout.splitOverview,
                              modern: modern,
                              borderCol: borderCol,
                              subtleBg: subtleBg,
                              onTap: () => ctrl.setHomeLayout(
                                  DesktopHomeLayout.splitOverview),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _sectionTitle(String title, ModernThemeExtension modern) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: modern.textSecondary,
      ),
    );
  }
}

class _SkinGridTile extends StatelessWidget {
  final DesktopSkinId id;
  final String subtitle;
  final bool selected;
  final ModernThemeExtension modern;
  final Color borderCol;
  final Widget preview;
  final VoidCallback onTap;

  const _SkinGridTile({
    required this.id,
    required this.subtitle,
    required this.selected,
    required this.modern,
    required this.borderCol,
    required this.preview,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected ? modern.accent : borderCol,
            width: selected ? 2 : 1,
          ),
          color: selected ? modern.accentSoft : Colors.transparent,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: preview,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              DesktopSkinConfig.skinDisplayName(id),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: modern.textPrimary,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: modern.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LayoutOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final ModernThemeExtension modern;
  final Color borderCol;
  final Color subtleBg;
  final VoidCallback onTap;

  const _LayoutOptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.modern,
    required this.borderCol,
    required this.subtleBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? modern.accentSoft : subtleBg,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected ? modern.accent : borderCol,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 17,
              color: selected ? modern.accent : modern.textTertiary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: modern.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: modern.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
