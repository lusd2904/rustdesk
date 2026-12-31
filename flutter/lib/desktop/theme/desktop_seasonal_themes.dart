import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_hbb/desktop/theme/desktop_lunar_calendar.dart';

enum SeasonalThemeCategory {
  chineseFestival,
  westernFestival,
  solarTerm,
  dailyCurated,
}

enum SeasonalSceneArt {
  lanternFireworks,
  moonRabbit,
  magpieMilkyWay,
  dragonBoat,
  springWillowRain,
  springPetals,
  summerLotus,
  summerWheat,
  autumnMapleGinkgo,
  winterPlumSnow,
  riverLanterns,
  dragonClouds,
  newYearFireworks,
  christmasNordic,
  halloweenMoon,
  thanksgivingHarvest,
  valentineRose,
  bambooMist,
  mountainInk,
  starryAurora,
}

class DesktopSeasonalTheme {
  final String id;
  final String name;
  final String badgeLabel;
  final String subtitle;
  final String poeticLine;
  final SeasonalThemeCategory category;
  final bool isDark;
  final Color accentPrimary;
  final Color accentSecondary;
  final List<Color> skyColors;
  final Color glowPrimary;
  final Color glowSecondary;
  final Color glassTint;
  final SeasonalSceneArt sceneArt;
  final String? scenicAssetPath;
  final Alignment scenicAlignment;

  const DesktopSeasonalTheme({
    required this.id,
    required this.name,
    required this.badgeLabel,
    required this.subtitle,
    required this.poeticLine,
    required this.category,
    required this.isDark,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.skyColors,
    required this.glowPrimary,
    required this.glowSecondary,
    required this.glassTint,
    required this.sceneArt,
    this.scenicAssetPath,
    this.scenicAlignment = const Alignment(0, 0.45),
  });

  String get categoryTag {
    switch (category) {
      case SeasonalThemeCategory.chineseFestival:
        return '传统佳节';
      case SeasonalThemeCategory.westernFestival:
        return '精选节日';
      case SeasonalThemeCategory.solarTerm:
        return '二十四节气';
      case SeasonalThemeCategory.dailyCurated:
        return '每日一景';
    }
  }
}

class ResolvedDailySkin {
  final DesktopSeasonalTheme theme;
  final DateTime date;
  final ChineseLunarDate lunarDate;
  final SolarTerm currentTermPeriod;
  final bool isSpecialDay;
  final bool isManualPreview;
  final bool isShuffled;

  const ResolvedDailySkin({
    required this.theme,
    required this.date,
    required this.lunarDate,
    required this.currentTermPeriod,
    required this.isSpecialDay,
    required this.isManualPreview,
    required this.isShuffled,
  });

  String get lunarBadge => '农历${lunarDate.shortLabel}';

  String get titlebarLabel {
    if (isManualPreview) return theme.badgeLabel;
    if (isSpecialDay && !isShuffled) return theme.badgeLabel;
    return '今日 · ${theme.badgeLabel}';
  }

  String get bannerMetaLine {
    final m = date.month;
    final d = date.day;
    if (isManualPreview) {
      return '${theme.categoryTag} · ${theme.poeticLine}';
    }
    if (isSpecialDay && !isShuffled) {
      return '$m月$d日 $lunarBadge · ${theme.poeticLine}';
    }
    return '$m月$d日 $lunarBadge · ${currentTermPeriod.zhName}时节 · ${theme.poeticLine}';
  }
}

/// 全部内置节日、二十四节气及每日轮换皮肤库（100% 离线，零外部依赖）。
class DesktopSeasonalThemes {
  DesktopSeasonalThemes._();

  // =========================================================================
  // 1. 中国传统节日 & 重要佳节（15 款 + 清明节在二十四节气中共享双归类）
  // =========================================================================
  static const List<DesktopSeasonalTheme> chineseFestivals = [
    DesktopSeasonalTheme(
      id: 'fest_chuxi',
      name: '除夕',
      badgeLabel: '除夕守岁',
      subtitle: '岁暮团圆 · 烟火迎岁',
      poeticLine: '一夜连双岁，五更分二年',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: true,
      accentPrimary: Color(0xFFFF6B5B),
      accentSecondary: Color(0xFFFBBF24),
      skyColors: [Color(0xFF2B0A16), Color(0xFF5C1120), Color(0xFF1F0B19)],
      glowPrimary: Color(0xFFFF6B35),
      glowSecondary: Color(0xFFFBBF24),
      glassTint: Color(0xFF220B14),
      sceneArt: SeasonalSceneArt.lanternFireworks,
    ),
    DesktopSeasonalTheme(
      id: 'fest_spring',
      name: '春节',
      badgeLabel: '新春大吉',
      subtitle: '正月初一 · 瑞雪红灯',
      poeticLine: '爆竹声中一岁除，春风送暖入屠苏',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: true,
      accentPrimary: Color(0xFFFF645A),
      accentSecondary: Color(0xFFF59E0B),
      skyColors: [Color(0xFF450A0A), Color(0xFF7F1D1D), Color(0xFF3B0B14)],
      glowPrimary: Color(0xFFF59E0B),
      glowSecondary: Color(0xFFFB7185),
      glassTint: Color(0xFF2B0A0F),
      sceneArt: SeasonalSceneArt.lanternFireworks,
    ),
    DesktopSeasonalTheme(
      id: 'fest_lantern',
      name: '元宵节',
      badgeLabel: '元宵花灯',
      subtitle: '正月十五 · 花灯如昼',
      poeticLine: '东风夜放花千树，更吹落、星如雨',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: true,
      accentPrimary: Color(0xFFF97316),
      accentSecondary: Color(0xFFFBBF24),
      skyColors: [Color(0xFF171332), Color(0xFF3B1A3C), Color(0xFF522026)],
      glowPrimary: Color(0xFFFBBF24),
      glowSecondary: Color(0xFFF97316),
      glassTint: Color(0xFF1E132B),
      sceneArt: SeasonalSceneArt.lanternFireworks,
    ),
    DesktopSeasonalTheme(
      id: 'fest_longtaitou',
      name: '龙抬头',
      badgeLabel: '龙抬头',
      subtitle: '二月初二 · 祥云瑞雨',
      poeticLine: '二月二，龙抬头，风调雨顺好年头',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: false,
      accentPrimary: Color(0xFF0284C7),
      accentSecondary: Color(0xFFF59E0B),
      skyColors: [Color(0xFFD6EEFF), Color(0xFFEFF8FF), Color(0xFFFDF3DC)],
      glowPrimary: Color(0xFF38BDF8),
      glowSecondary: Color(0xFFFBBF24),
      glassTint: Color(0xFFF8FCFF),
      sceneArt: SeasonalSceneArt.dragonClouds,
    ),
    DesktopSeasonalTheme(
      id: 'fest_dragon_boat',
      name: '端午节',
      badgeLabel: '端午安康',
      subtitle: '五月初五 · 艾草龙舟',
      poeticLine: '轻汗微微透碧纨，明朝端午浴芳兰',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: false,
      accentPrimary: Color(0xFF0D9488),
      accentSecondary: Color(0xFF10B981),
      skyColors: [Color(0xFFCFF6EE), Color(0xFFE6FAF5), Color(0xFFC6EAE4)],
      glowPrimary: Color(0xFF2DD4BF),
      glowSecondary: Color(0xFF34D399),
      glassTint: Color(0xFFF5FFFC),
      sceneArt: SeasonalSceneArt.dragonBoat,
    ),
    DesktopSeasonalTheme(
      id: 'fest_qixi',
      name: '七夕节',
      badgeLabel: '七夕乞巧',
      subtitle: '七月初七 · 银河鹊桥',
      poeticLine: '纤云弄巧，飞星传恨，银汉迢迢暗度',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: true,
      accentPrimary: Color(0xFFA855F7),
      accentSecondary: Color(0xFFF472B6),
      skyColors: [Color(0xFF0B102E), Color(0xFF1E1B4B), Color(0xFF3B1D4A)],
      glowPrimary: Color(0xFFC084FC),
      glowSecondary: Color(0xFFF472B6),
      glassTint: Color(0xFF131333),
      sceneArt: SeasonalSceneArt.magpieMilkyWay,
    ),
    DesktopSeasonalTheme(
      id: 'fest_zhongyuan',
      name: '中元节',
      badgeLabel: '中元河灯',
      subtitle: '七月十五 · 浮灯寄思',
      poeticLine: '清风明月夜，万点河灯寄安澜',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: true,
      accentPrimary: Color(0xFF38BDF8),
      accentSecondary: Color(0xFFFBBF24),
      skyColors: [Color(0xFF081A26), Color(0xFF102A3A), Color(0xFF183642)],
      glowPrimary: Color(0xFFFBBF24),
      glowSecondary: Color(0xFF38BDF8),
      glassTint: Color(0xFF0D202C),
      sceneArt: SeasonalSceneArt.riverLanterns,
    ),
    DesktopSeasonalTheme(
      id: 'fest_mid_autumn',
      name: '中秋节',
      badgeLabel: '中秋团圆',
      subtitle: '八月十五 · 满月桂影',
      poeticLine: '海上生明月，天涯共此时',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: true,
      accentPrimary: Color(0xFFF59E0B),
      accentSecondary: Color(0xFFFDE047),
      skyColors: [Color(0xFF0B132B), Color(0xFF1C2541), Color(0xFF2B2D42)],
      glowPrimary: Color(0xFFFDE68A),
      glowSecondary: Color(0xFF60A5FA),
      glassTint: Color(0xFF111830),
      sceneArt: SeasonalSceneArt.moonRabbit,
    ),
    DesktopSeasonalTheme(
      id: 'fest_chongyang',
      name: '重阳节',
      badgeLabel: '重阳登高',
      subtitle: '九月初九 · 霜叶赏菊',
      poeticLine: '待到重阳日，还来就菊花',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: false,
      accentPrimary: Color(0xFFD97706),
      accentSecondary: Color(0xFFEA580C),
      skyColors: [Color(0xFFFEF0D5), Color(0xFFFDE2B8), Color(0xFFF7CFA6)],
      glowPrimary: Color(0xFFF59E0B),
      glowSecondary: Color(0xFFEA580C),
      glassTint: Color(0xFFFFFBF4),
      sceneArt: SeasonalSceneArt.autumnMapleGinkgo,
    ),
    DesktopSeasonalTheme(
      id: 'fest_laba',
      name: '腊八节',
      badgeLabel: '暖冬腊八',
      subtitle: '腊月初八 · 寒梅煮粥',
      poeticLine: '小孩小孩你别馋，过了腊八就是年',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: false,
      accentPrimary: Color(0xFFB45309),
      accentSecondary: Color(0xFFDC2626),
      skyColors: [Color(0xFFF9EFE4), Color(0xFFF3E2D2), Color(0xFFEAD4C4)],
      glowPrimary: Color(0xFFF59E0B),
      glowSecondary: Color(0xFFEF4444),
      glassTint: Color(0xFFFFFBF7),
      sceneArt: SeasonalSceneArt.winterPlumSnow,
    ),
    DesktopSeasonalTheme(
      id: 'fest_xiaonian',
      name: '小年',
      badgeLabel: '喜迎小年',
      subtitle: '腊月廿三 · 辞旧迎春',
      poeticLine: '腊月廿三糖瓜甜，扫尘纳福迎新年',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: false,
      accentPrimary: Color(0xFFDC2626),
      accentSecondary: Color(0xFFF97316),
      skyColors: [Color(0xFFFFEDE8), Color(0xFFFDE0D6), Color(0xFFFCE7D2)],
      glowPrimary: Color(0xFFF43F5E),
      glowSecondary: Color(0xFFFBBF24),
      glassTint: Color(0xFFFFFAF8),
      sceneArt: SeasonalSceneArt.lanternFireworks,
    ),
    DesktopSeasonalTheme(
      id: 'fest_new_years_eve',
      name: '跨年夜',
      badgeLabel: '跨年迎新',
      subtitle: '12月31日 · 岁暮烟火',
      poeticLine: '凡是过往，皆为序章；新年将至，万事胜意',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: true,
      accentPrimary: Color(0xFFF59E0B),
      accentSecondary: Color(0xFFEC4899),
      skyColors: [Color(0xFF0A1026), Color(0xFF1A1B46), Color(0xFF2D193E)],
      glowPrimary: Color(0xFFFBBF24),
      glowSecondary: Color(0xFFF472B6),
      glassTint: Color(0xFF121530),
      sceneArt: SeasonalSceneArt.newYearFireworks,
    ),
    DesktopSeasonalTheme(
      id: 'fest_new_year',
      name: '元旦',
      badgeLabel: '元旦快乐',
      subtitle: '1月1日 · 旭日新章',
      poeticLine: '一元复始，万象更新，岁岁常欢愉',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: false,
      accentPrimary: Color(0xFFEA580C),
      accentSecondary: Color(0xFFE11D48),
      skyColors: [Color(0xFFFFEFE0), Color(0xFFFFDFC8), Color(0xFFFCD9D9)],
      glowPrimary: Color(0xFFFB923C),
      glowSecondary: Color(0xFFF43F5E),
      glassTint: Color(0xFFFFFBF7),
      sceneArt: SeasonalSceneArt.newYearFireworks,
    ),
    DesktopSeasonalTheme(
      id: 'fest_labor',
      name: '劳动节',
      badgeLabel: '劳动节',
      subtitle: '5月1日 · 晴空致敬',
      poeticLine: '五月风和日丽，致敬每一份热爱与耕耘',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: false,
      accentPrimary: Color(0xFF0284C7),
      accentSecondary: Color(0xFF2563EB),
      skyColors: [Color(0xFFD6EEFF), Color(0xFFEBF6FF), Color(0xFFFEF3DC)],
      glowPrimary: Color(0xFF38BDF8),
      glowSecondary: Color(0xFFFBBF24),
      glassTint: Color(0xFFF8FCFF),
      sceneArt: SeasonalSceneArt.mountainInk,
    ),
    DesktopSeasonalTheme(
      id: 'fest_national',
      name: '国庆节',
      badgeLabel: '盛世国庆',
      subtitle: '10月1日 · 山河锦绣',
      poeticLine: '金秋十月山河锦绣，盛世华章同贺安康',
      category: SeasonalThemeCategory.chineseFestival,
      isDark: true,
      accentPrimary: Color(0xFFFF6B5B),
      accentSecondary: Color(0xFFFBBF24),
      skyColors: [Color(0xFF3A0B14), Color(0xFF6B1220), Color(0xFF2A1024)],
      glowPrimary: Color(0xFFFBBF24),
      glowSecondary: Color(0xFFEF4444),
      glassTint: Color(0xFF280C15),
      sceneArt: SeasonalSceneArt.lanternFireworks,
    ),
  ];

  // =========================================================================
  // 2. 精选西方节日（仅圣诞节/平安夜、感恩节、万圣节、情人节）
  // =========================================================================
  static const List<DesktopSeasonalTheme> westernFestivals = [
    DesktopSeasonalTheme(
      id: 'fest_valentine',
      name: '情人节',
      badgeLabel: '情人节',
      subtitle: '2月14日 · 玫瑰流光',
      poeticLine: '浪漫与温柔，藏在每一个心动的瞬间',
      category: SeasonalThemeCategory.westernFestival,
      isDark: false,
      accentPrimary: Color(0xFFDB2777),
      accentSecondary: Color(0xFFF43F5E),
      skyColors: [Color(0xFFFFE4EE), Color(0xFFFCE7F3), Color(0xFFFFEDE6)],
      glowPrimary: Color(0xFFF472B6),
      glowSecondary: Color(0xFFFB7185),
      glassTint: Color(0xFFFFF8FA),
      sceneArt: SeasonalSceneArt.valentineRose,
    ),
    DesktopSeasonalTheme(
      id: 'fest_halloween',
      name: '万圣节',
      badgeLabel: '万圣幻夜',
      subtitle: '10月31日 · 南瓜满月',
      poeticLine: '秋夜微凉，月色与南瓜灯点亮奇幻之夜',
      category: SeasonalThemeCategory.westernFestival,
      isDark: true,
      accentPrimary: Color(0xFFF97316),
      accentSecondary: Color(0xFFA855F7),
      skyColors: [Color(0xFF140B29), Color(0xFF2C1345), Color(0xFF3E1929)],
      glowPrimary: Color(0xFFF97316),
      glowSecondary: Color(0xFF9333EA),
      glassTint: Color(0xFF1A0F2E),
      sceneArt: SeasonalSceneArt.halloweenMoon,
    ),
    DesktopSeasonalTheme(
      id: 'fest_thanksgiving',
      name: '感恩节',
      badgeLabel: '感恩暖秋',
      subtitle: '11月第四个周四 · 丰收金麦',
      poeticLine: '秋意满仓，感恩相伴与每一次温暖相逢',
      category: SeasonalThemeCategory.westernFestival,
      isDark: false,
      accentPrimary: Color(0xFFD97706),
      accentSecondary: Color(0xFFB45309),
      skyColors: [Color(0xFFFDF0DA), Color(0xFFFBE2C0), Color(0xFFF4CDA4)],
      glowPrimary: Color(0xFFF59E0B),
      glowSecondary: Color(0xFFEA580C),
      glassTint: Color(0xFFFFFBF5),
      sceneArt: SeasonalSceneArt.thanksgivingHarvest,
    ),
    DesktopSeasonalTheme(
      id: 'fest_christmas_eve',
      name: '平安夜',
      badgeLabel: '平安夜',
      subtitle: '12月24日 · 星夜初雪',
      poeticLine: '冬夜雪落无声，愿星光护佑岁岁平安',
      category: SeasonalThemeCategory.westernFestival,
      isDark: true,
      accentPrimary: Color(0xFF10B981),
      accentSecondary: Color(0xFFF59E0B),
      skyColors: [Color(0xFF071B26), Color(0xFF0E2C3B), Color(0xFF10312B)],
      glowPrimary: Color(0xFFFDE68A),
      glowSecondary: Color(0xFF34D399),
      glassTint: Color(0xFF0A2029),
      sceneArt: SeasonalSceneArt.christmasNordic,
    ),
    DesktopSeasonalTheme(
      id: 'fest_christmas',
      name: '圣诞节',
      badgeLabel: '圣诞快乐',
      subtitle: '12月25日 · 松雪冬歌',
      poeticLine: '星光落满松枝，愿冬日暖意常伴左右',
      category: SeasonalThemeCategory.westernFestival,
      isDark: true,
      accentPrimary: Color(0xFFFF6B6B),
      accentSecondary: Color(0xFF10B981),
      skyColors: [Color(0xFF0A231E), Color(0xFF12352D), Color(0xFF2C1620)],
      glowPrimary: Color(0xFFFBBF24),
      glowSecondary: Color(0xFFEF4444),
      glassTint: Color(0xFF0F2622),
      sceneArt: SeasonalSceneArt.christmasNordic,
    ),
  ];

  // =========================================================================
  // 3. 完整二十四节气（全部 24 款，含春/夏/秋/冬各 6 节气）
  // =========================================================================
  static const List<DesktopSeasonalTheme> solarTerms = [
    // 春
    DesktopSeasonalTheme(
      id: 'term_lichun',
      name: '立春',
      badgeLabel: '立春',
      subtitle: '春之伊始 · 东风解冻',
      poeticLine: '律回岁晚冰霜少，春到人间草木知',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF16A34A),
      accentSecondary: Color(0xFF34D399),
      skyColors: [Color(0xFFE3F9EC), Color(0xFFF1FCF5), Color(0xFFFDF5E6)],
      glowPrimary: Color(0xFF4ADE80),
      glowSecondary: Color(0xFFFDE68A),
      glassTint: Color(0xFFF7FFF9),
      sceneArt: SeasonalSceneArt.springPetals,
    ),
    DesktopSeasonalTheme(
      id: 'term_yushui',
      name: '雨水',
      badgeLabel: '雨水',
      subtitle: '好雨知时 · 润物无声',
      poeticLine: '随风潜入夜，润物细无声',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF0284C7),
      accentSecondary: Color(0xFF14B8A6),
      skyColors: [Color(0xFFD8EEF7), Color(0xFFEAF5F8), Color(0xFFDFEFEA)],
      glowPrimary: Color(0xFF38BDF8),
      glowSecondary: Color(0xFF2DD4BF),
      glassTint: Color(0xFFF6FBFC),
      sceneArt: SeasonalSceneArt.springWillowRain,
    ),
    DesktopSeasonalTheme(
      id: 'term_jingzhe',
      name: '惊蛰',
      badgeLabel: '惊蛰',
      subtitle: '春雷始鸣 · 桃始华绽',
      poeticLine: '微雨众卉新，一雷惊蛰始',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFFEC4899),
      accentSecondary: Color(0xFF10B981),
      skyColors: [Color(0xFFFDEAF2), Color(0xFFF4F8F2), Color(0xFFE3F3EA)],
      glowPrimary: Color(0xFFF472B6),
      glowSecondary: Color(0xFF34D399),
      glassTint: Color(0xFFFFF9FB),
      sceneArt: SeasonalSceneArt.springPetals,
    ),
    DesktopSeasonalTheme(
      id: 'term_chunfen',
      name: '春分',
      badgeLabel: '春分',
      subtitle: '昼夜平分 · 燕舞花明',
      poeticLine: '日月阳阴两均天，玄鸟不辞桃花寒',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF0EA5E9),
      accentSecondary: Color(0xFFF472B6),
      skyColors: [Color(0xFFDCF2FF), Color(0xFFFDF2F8), Color(0xFFE9F7EF)],
      glowPrimary: Color(0xFFF9A8D4),
      glowSecondary: Color(0xFF38BDF8),
      glassTint: Color(0xFFFAFDFF),
      sceneArt: SeasonalSceneArt.springPetals,
    ),
    DesktopSeasonalTheme(
      id: 'term_qingming',
      name: '清明',
      badgeLabel: '清明',
      subtitle: '传统节日 · 细雨青柳',
      poeticLine: '梨花风起正清明，游子寻春半出城',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF0D9488),
      accentSecondary: Color(0xFF22C55E),
      skyColors: [Color(0xFFD7F0E8), Color(0xFFEAF6F2), Color(0xFFE1ECE8)],
      glowPrimary: Color(0xFF2DD4BF),
      glowSecondary: Color(0xFF86EFAC),
      glassTint: Color(0xFFF5FCFA),
      sceneArt: SeasonalSceneArt.springWillowRain,
    ),
    DesktopSeasonalTheme(
      id: 'term_guyu',
      name: '谷雨',
      badgeLabel: '谷雨',
      subtitle: '雨生百谷 · 牡丹春深',
      poeticLine: '风吹雨洗一城花，绿树阴浓春欲晚',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF059669),
      accentSecondary: Color(0xFF8B5CF6),
      skyColors: [Color(0xFFD8F3E8), Color(0xFFEDEAF9), Color(0xFFE4F4EE)],
      glowPrimary: Color(0xFF34D399),
      glowSecondary: Color(0xFFA78BFA),
      glassTint: Color(0xFFF7FCFA),
      sceneArt: SeasonalSceneArt.springWillowRain,
    ),

    // 夏
    DesktopSeasonalTheme(
      id: 'term_lixia',
      name: '立夏',
      badgeLabel: '立夏',
      subtitle: '绿树阴浓 · 初夏清风',
      poeticLine: '绿树阴浓夏日长，楼台倒影入池塘',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF059669),
      accentSecondary: Color(0xFF06B6D4),
      skyColors: [Color(0xFFD5F5EE), Color(0xFFE8FAF6), Color(0xFFDBF4DF)],
      glowPrimary: Color(0xFF10B981),
      glowSecondary: Color(0xFF38BDF8),
      glassTint: Color(0xFFF5FFFD),
      sceneArt: SeasonalSceneArt.summerLotus,
    ),
    DesktopSeasonalTheme(
      id: 'term_xiaoman',
      name: '小满',
      badgeLabel: '小满',
      subtitle: '麦穗初盈 · 盈而未满',
      poeticLine: '最爱垄头麦，迎风笑落红',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF65A30D),
      accentSecondary: Color(0xFFEAB308),
      skyColors: [Color(0xFFEAF7D8), Color(0xFFFAF6E1), Color(0xFFE5F3E3)],
      glowPrimary: Color(0xFFA3E635),
      glowSecondary: Color(0xFFFACC15),
      glassTint: Color(0xFFFAFFF5),
      sceneArt: SeasonalSceneArt.summerWheat,
    ),
    DesktopSeasonalTheme(
      id: 'term_mangzhong',
      name: '芒种',
      badgeLabel: '芒种',
      subtitle: '风吹麦浪 · 仲夏耕云',
      poeticLine: '时雨及芒种，四野皆插秧',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFFCA8A04),
      accentSecondary: Color(0xFF16A34A),
      skyColors: [Color(0xFFFEF5D4), Color(0xFFF3F8DE), Color(0xFFE1F1DA)],
      glowPrimary: Color(0xFFFACC15),
      glowSecondary: Color(0xFF4ADE80),
      glassTint: Color(0xFFFFFDF4),
      sceneArt: SeasonalSceneArt.summerWheat,
    ),
    DesktopSeasonalTheme(
      id: 'term_xiazhi',
      name: '夏至',
      badgeLabel: '夏至',
      subtitle: '日影至短 · 碧荷映日',
      poeticLine: '接天莲叶无穷碧，映日荷花别样红',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF0D9488),
      accentSecondary: Color(0xFFF43F5E),
      skyColors: [Color(0xFFD5F3F7), Color(0xFFE7F9F4), Color(0xFFFCE8EE)],
      glowPrimary: Color(0xFF2DD4BF),
      glowSecondary: Color(0xFFFB7185),
      glassTint: Color(0xFFF6FFFE),
      sceneArt: SeasonalSceneArt.summerLotus,
    ),
    DesktopSeasonalTheme(
      id: 'term_xiaoshu',
      name: '小暑',
      badgeLabel: '小暑',
      subtitle: '温风初至 · 竹荫清凉',
      poeticLine: '倏忽温风至，因循小暑来',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF0F766E),
      accentSecondary: Color(0xFF0EA5E9),
      skyColors: [Color(0xFFD3F1EC), Color(0xFFE5F6F7), Color(0xFFD9ECE5)],
      glowPrimary: Color(0xFF14B8A6),
      glowSecondary: Color(0xFF38BDF8),
      glassTint: Color(0xFFF4FCFB),
      sceneArt: SeasonalSceneArt.bambooMist,
    ),
    DesktopSeasonalTheme(
      id: 'term_dashu',
      name: '大暑',
      badgeLabel: '大暑',
      subtitle: '荷风夏夜 · 腐草为萤',
      poeticLine: '轻罗小扇扑流萤，荷风送香气',
      category: SeasonalThemeCategory.solarTerm,
      isDark: true,
      accentPrimary: Color(0xFF2DD4BF),
      accentSecondary: Color(0xFFFDE047),
      skyColors: [Color(0xFF071D26), Color(0xFF0E323C), Color(0xFF15403B)],
      glowPrimary: Color(0xFF2DD4BF),
      glowSecondary: Color(0xFFFDE047),
      glassTint: Color(0xFF0B232B),
      sceneArt: SeasonalSceneArt.summerLotus,
    ),

    // 秋
    DesktopSeasonalTheme(
      id: 'term_liqiu',
      name: '立秋',
      badgeLabel: '立秋',
      subtitle: '一叶知秋 · 凉风初至',
      poeticLine: '云天收夏色，木叶动秋声',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFFD97706),
      accentSecondary: Color(0xFF0284C7),
      skyColors: [Color(0xFFDFEEFA), Color(0xFFF6F2E4), Color(0xFFF9E6C9)],
      glowPrimary: Color(0xFFFBBF24),
      glowSecondary: Color(0xFF60A5FA),
      glassTint: Color(0xFFFFFCF7),
      sceneArt: SeasonalSceneArt.autumnMapleGinkgo,
    ),
    DesktopSeasonalTheme(
      id: 'term_chushu',
      name: '处暑',
      badgeLabel: '处暑',
      subtitle: '暑气渐消 · 天高云淡',
      poeticLine: '离离暑云散，袅袅凉风起',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF2563EB),
      accentSecondary: Color(0xFFF59E0B),
      skyColors: [Color(0xFFD4E9FF), Color(0xFFECF4FF), Color(0xFFFBECD5)],
      glowPrimary: Color(0xFF60A5FA),
      glowSecondary: Color(0xFFFBBF24),
      glassTint: Color(0xFFF8FBFF),
      sceneArt: SeasonalSceneArt.mountainInk,
    ),
    DesktopSeasonalTheme(
      id: 'term_bailu',
      name: '白露',
      badgeLabel: '白露',
      subtitle: '蒹葭苍苍 · 晨露微凉',
      poeticLine: '露从今夜白，月是故乡明',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF4F46E5),
      accentSecondary: Color(0xFF0EA5E9),
      skyColors: [Color(0xFFE3ECFA), Color(0xFFF0F4FC), Color(0xFFE8EEF6)],
      glowPrimary: Color(0xFF93C5FD),
      glowSecondary: Color(0xFFA5B4FC),
      glassTint: Color(0xFFF8FAFF),
      sceneArt: SeasonalSceneArt.mountainInk,
    ),
    DesktopSeasonalTheme(
      id: 'term_qiufen',
      name: '秋分',
      badgeLabel: '秋分',
      subtitle: '平分秋色 · 丹桂飘香',
      poeticLine: '暑退秋澄气转凉，日光夜色两均长',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFFD97706),
      accentSecondary: Color(0xFFEA580C),
      skyColors: [Color(0xFFFEF3D6), Color(0xFFFCE4BE), Color(0xFFF7D5B0)],
      glowPrimary: Color(0xFFFBBF24),
      glowSecondary: Color(0xFFFB923C),
      glassTint: Color(0xFFFFFCF5),
      sceneArt: SeasonalSceneArt.autumnMapleGinkgo,
    ),
    DesktopSeasonalTheme(
      id: 'term_hanlu',
      name: '寒露',
      badgeLabel: '寒露',
      subtitle: '露重风清 · 菊黄秋深',
      poeticLine: '袅袅凉风动，凄凄寒露零',
      category: SeasonalThemeCategory.solarTerm,
      isDark: true,
      accentPrimary: Color(0xFFF59E0B),
      accentSecondary: Color(0xFF818CF8),
      skyColors: [Color(0xFF14182D), Color(0xFF232542), Color(0xFF3A2836)],
      glowPrimary: Color(0xFFFBBF24),
      glowSecondary: Color(0xFF818CF8),
      glassTint: Color(0xFF181C32),
      sceneArt: SeasonalSceneArt.autumnMapleGinkgo,
    ),
    DesktopSeasonalTheme(
      id: 'term_shuangjiang',
      name: '霜降',
      badgeLabel: '霜降',
      subtitle: '霜叶红于 · 染尽层林',
      poeticLine: '停车坐爱枫林晚，霜叶红于二月花',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFFDC2626),
      accentSecondary: Color(0xFFEA580C),
      skyColors: [Color(0xFFFCE8DE), Color(0xFFFAD8CA), Color(0xFFF5CCA8)],
      glowPrimary: Color(0xFFEF4444),
      glowSecondary: Color(0xFFF97316),
      glassTint: Color(0xFFFFF9F6),
      sceneArt: SeasonalSceneArt.autumnMapleGinkgo,
    ),

    // 冬
    DesktopSeasonalTheme(
      id: 'term_lidong',
      name: '立冬',
      badgeLabel: '立冬',
      subtitle: '水始冰凝 · 初冬藏暖',
      poeticLine: '细雨生寒未有霜，庭前木叶半青黄',
      category: SeasonalThemeCategory.solarTerm,
      isDark: true,
      accentPrimary: Color(0xFF38BDF8),
      accentSecondary: Color(0xFFF59E0B),
      skyColors: [Color(0xFF0E1B2E), Color(0xFF192B44), Color(0xFF282E42)],
      glowPrimary: Color(0xFF38BDF8),
      glowSecondary: Color(0xFFFBBF24),
      glassTint: Color(0xFF121F33),
      sceneArt: SeasonalSceneArt.winterPlumSnow,
    ),
    DesktopSeasonalTheme(
      id: 'term_xiaoxue',
      name: '小雪',
      badgeLabel: '小雪',
      subtitle: '晚来天欲雪 · 轻雪初落',
      poeticLine: '晚来天欲雪，能饮一杯无',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF0284C7),
      accentSecondary: Color(0xFF6366F1),
      skyColors: [Color(0xFFE1EFFA), Color(0xFFEEF6FC), Color(0xFFE3ECF5)],
      glowPrimary: Color(0xFF7DD3FC),
      glowSecondary: Color(0xFFA5B4FC),
      glassTint: Color(0xFFF7FBFF),
      sceneArt: SeasonalSceneArt.winterPlumSnow,
    ),
    DesktopSeasonalTheme(
      id: 'term_daxue',
      name: '大雪',
      badgeLabel: '大雪',
      subtitle: '银装素裹 · 寒江飞雪',
      poeticLine: '孤舟蓑笠翁，独钓寒江雪',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF0369A1),
      accentSecondary: Color(0xFF38BDF8),
      skyColors: [Color(0xFFD9EBF8), Color(0xFFEBF5FC), Color(0xFFDCE9F5)],
      glowPrimary: Color(0xFF38BDF8),
      glowSecondary: Color(0xFFBAE6FD),
      glassTint: Color(0xFFF6FBFF),
      sceneArt: SeasonalSceneArt.winterPlumSnow,
    ),
    DesktopSeasonalTheme(
      id: 'term_dongzhi',
      name: '冬至',
      badgeLabel: '冬至',
      subtitle: '阴极阳生 · 岁寒团圆',
      poeticLine: '天时人事日相催，冬至阳生春又来',
      category: SeasonalThemeCategory.solarTerm,
      isDark: true,
      accentPrimary: Color(0xFF38BDF8),
      accentSecondary: Color(0xFFFBBF24),
      skyColors: [Color(0xFF09162B), Color(0xFF15294A), Color(0xFF233252)],
      glowPrimary: Color(0xFFFDE68A),
      glowSecondary: Color(0xFF38BDF8),
      glassTint: Color(0xFF0E1D34),
      sceneArt: SeasonalSceneArt.winterPlumSnow,
    ),
    DesktopSeasonalTheme(
      id: 'term_xiaohan',
      name: '小寒',
      badgeLabel: '小寒',
      subtitle: '寒梅初绽 · 冰凌映日',
      poeticLine: '墙角数枝梅，凌寒独自开',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFFE11D48),
      accentSecondary: Color(0xFF0284C7),
      skyColors: [Color(0xFFE3EFFA), Color(0xFFF4F6FA), Color(0xFFFBE9EE)],
      glowPrimary: Color(0xFFFB7185),
      glowSecondary: Color(0xFF7DD3FC),
      glassTint: Color(0xFFF9FBFF),
      sceneArt: SeasonalSceneArt.winterPlumSnow,
    ),
    DesktopSeasonalTheme(
      id: 'term_dahan',
      name: '大寒',
      badgeLabel: '大寒',
      subtitle: '瑞雪迎春 · 岁暮寒梅',
      poeticLine: '旧雪未及消，新雪又拥户，春意渐近',
      category: SeasonalThemeCategory.solarTerm,
      isDark: false,
      accentPrimary: Color(0xFF0284C7),
      accentSecondary: Color(0xFFDC2626),
      skyColors: [Color(0xFFDBEBF8), Color(0xFFEEF4FA), Color(0xFFFCE9E6)],
      glowPrimary: Color(0xFF38BDF8),
      glowSecondary: Color(0xFFF43F5E),
      glassTint: Color(0xFFF7FAFF),
      sceneArt: SeasonalSceneArt.winterPlumSnow,
    ),
  ];

  // =========================================================================
  // 4. 平日「每日一换」精选画廊（12 款，含 3 套实景雪山 + 9 套东方美学意境）
  // =========================================================================
  static const List<DesktopSeasonalTheme> dailyCurated = [
    DesktopSeasonalTheme(
      id: 'daily_sunrise',
      name: '晨曦雪峰',
      badgeLabel: '晨曦雪峰',
      subtitle: '实景画廊 · 日照金山',
      poeticLine: '晨光漫过雪峰，开启从容高效的一天',
      category: SeasonalThemeCategory.dailyCurated,
      isDark: false,
      accentPrimary: Color(0xFFEA580C),
      accentSecondary: Color(0xFFF43F5E),
      skyColors: [Color(0xFFFDE6D2), Color(0xFFFFF1E6), Color(0xFFF6D5C0)],
      glowPrimary: Color(0xFFFB923C),
      glowSecondary: Color(0xFFF43F5E),
      glassTint: Color(0xFFFFFCF8),
      sceneArt: SeasonalSceneArt.mountainInk,
      scenicAssetPath: 'assets/skins/theme_bg_sunrise.jpg',
      scenicAlignment: Alignment(0, 0.44),
    ),
    DesktopSeasonalTheme(
      id: 'daily_sunset',
      name: '暮色晚霞',
      badgeLabel: '暮色晚霞',
      subtitle: '实景画廊 · 紫霞落日',
      poeticLine: '落日熔金，暮云合璧，静享片刻从容',
      category: SeasonalThemeCategory.dailyCurated,
      isDark: true,
      accentPrimary: Color(0xFFFB923C),
      accentSecondary: Color(0xFFEC4899),
      skyColors: [Color(0xFF1D1028), Color(0xFF39183A), Color(0xFF28122E)],
      glowPrimary: Color(0xFFF97316),
      glowSecondary: Color(0xFFEC4899),
      glassTint: Color(0xFF1A0D24),
      sceneArt: SeasonalSceneArt.mountainInk,
      scenicAssetPath: 'assets/skins/theme_bg_sunset.jpg',
      scenicAlignment: Alignment(0, 0.44),
    ),
    DesktopSeasonalTheme(
      id: 'daily_snow',
      name: '极简初雪',
      badgeLabel: '极简初雪',
      subtitle: '实景画廊 · 澄澈冰川',
      poeticLine: '天地澄明如雪，思绪轻盈无扰',
      category: SeasonalThemeCategory.dailyCurated,
      isDark: false,
      accentPrimary: Color(0xFF0284C7),
      accentSecondary: Color(0xFF38BDF8),
      skyColors: [Color(0xFFDCEEFB), Color(0xFFEDF6FD), Color(0xFFDCE9F5)],
      glowPrimary: Color(0xFF38BDF8),
      glowSecondary: Color(0xFF93C5FD),
      glassTint: Color(0xFFF8FCFF),
      sceneArt: SeasonalSceneArt.winterPlumSnow,
      scenicAssetPath: 'assets/skins/theme_bg_snow.jpg',
      scenicAlignment: Alignment(0, 0.52),
    ),
    DesktopSeasonalTheme(
      id: 'daily_celadon_peaks',
      name: '千里江山',
      badgeLabel: '千里江山',
      subtitle: '东方画意 · 青绿叠嶂',
      poeticLine: '青绿千载，山河无垠，远峰入画来',
      category: SeasonalThemeCategory.dailyCurated,
      isDark: false,
      accentPrimary: Color(0xFF0D9488),
      accentSecondary: Color(0xFF0284C7),
      skyColors: [Color(0xFFD2F0EA), Color(0xFFE9F6F1), Color(0xFFF6EFDB)],
      glowPrimary: Color(0xFF2DD4BF),
      glowSecondary: Color(0xFFFBBF24),
      glassTint: Color(0xFFF6FCFA),
      sceneArt: SeasonalSceneArt.mountainInk,
    ),
    DesktopSeasonalTheme(
      id: 'daily_sakura_breeze',
      name: '樱风浅春',
      badgeLabel: '樱风浅春',
      subtitle: '东方画意 · 落樱微风',
      poeticLine: '微风拂过樱梢，人间处处好春光',
      category: SeasonalThemeCategory.dailyCurated,
      isDark: false,
      accentPrimary: Color(0xFFDB2777),
      accentSecondary: Color(0xFFF472B6),
      skyColors: [Color(0xFFFEEAF2), Color(0xFFFFF5F8), Color(0xFFE8F4FC)],
      glowPrimary: Color(0xFFF9A8D4),
      glowSecondary: Color(0xFF93C5FD),
      glassTint: Color(0xFFFFFAFC),
      sceneArt: SeasonalSceneArt.springPetals,
    ),
    DesktopSeasonalTheme(
      id: 'daily_bamboo_rain',
      name: '竹影听雨',
      badgeLabel: '竹影听雨',
      subtitle: '东方画意 · 墨竹清岚',
      poeticLine: '竹杖芒鞋轻胜马，一蓑烟雨任平生',
      category: SeasonalThemeCategory.dailyCurated,
      isDark: false,
      accentPrimary: Color(0xFF059669),
      accentSecondary: Color(0xFF14B8A6),
      skyColors: [Color(0xFFD8EFE6), Color(0xFFEDF7F2), Color(0xFFE1EEE8)],
      glowPrimary: Color(0xFF34D399),
      glowSecondary: Color(0xFF2DD4BF),
      glassTint: Color(0xFFF5FBF8),
      sceneArt: SeasonalSceneArt.bambooMist,
    ),
    DesktopSeasonalTheme(
      id: 'daily_lotus_mist',
      name: '烟雨荷塘',
      badgeLabel: '烟雨荷塘',
      subtitle: '东方画意 · 清荷映水',
      poeticLine: '水面清圆，一一风荷举',
      category: SeasonalThemeCategory.dailyCurated,
      isDark: false,
      accentPrimary: Color(0xFF0D9488),
      accentSecondary: Color(0xFFEC4899),
      skyColors: [Color(0xFFD6F3F0), Color(0xFFEBF9F7), Color(0xFFFBEBF1)],
      glowPrimary: Color(0xFF2DD4BF),
      glowSecondary: Color(0xFFF472B6),
      glassTint: Color(0xFFF6FFFD),
      sceneArt: SeasonalSceneArt.summerLotus,
    ),
    DesktopSeasonalTheme(
      id: 'daily_ginkgo_gold',
      name: '金秋银杏',
      badgeLabel: '金秋银杏',
      subtitle: '东方画意 · 满城秋金',
      poeticLine: '风拂银杏叶落金，最是一年澄澈时',
      category: SeasonalThemeCategory.dailyCurated,
      isDark: false,
      accentPrimary: Color(0xFFD97706),
      accentSecondary: Color(0xFFF59E0B),
      skyColors: [Color(0xFFFEF3D2), Color(0xFFFFF8E6), Color(0xFFF6DDB5)],
      glowPrimary: Color(0xFFFBBF24),
      glowSecondary: Color(0xFFFB923C),
      glassTint: Color(0xFFFFFDF7),
      sceneArt: SeasonalSceneArt.autumnMapleGinkgo,
    ),
    DesktopSeasonalTheme(
      id: 'daily_ink_wash',
      name: '水墨远山',
      badgeLabel: '水墨远山',
      subtitle: '东方画意 · 徽派淡墨',
      poeticLine: '远山如黛，淡墨留白，心静自生明',
      category: SeasonalThemeCategory.dailyCurated,
      isDark: false,
      accentPrimary: Color(0xFF334155),
      accentSecondary: Color(0xFF0284C7),
      skyColors: [Color(0xFFE2E8F0), Color(0xFFF1F5F9), Color(0xFFDBE4EE)],
      glowPrimary: Color(0xFF94A3B8),
      glowSecondary: Color(0xFF60A5FA),
      glassTint: Color(0xFFF8FAFC),
      sceneArt: SeasonalSceneArt.mountainInk,
    ),
    DesktopSeasonalTheme(
      id: 'daily_starry_aurora',
      name: '星河极光',
      badgeLabel: '星河极光',
      subtitle: '极夜画廊 · 深空星轨',
      poeticLine: '星河垂野，极光流转，奔赴山海之远',
      category: SeasonalThemeCategory.dailyCurated,
      isDark: true,
      accentPrimary: Color(0xFF38BDF8),
      accentSecondary: Color(0xFFA855F7),
      skyColors: [Color(0xFF040B1C), Color(0xFF0F1D3A), Color(0xFF1E1740)],
      glowPrimary: Color(0xFF38BDF8),
      glowSecondary: Color(0xFFC084FC),
      glassTint: Color(0xFF0C152B),
      sceneArt: SeasonalSceneArt.starryAurora,
    ),
    DesktopSeasonalTheme(
      id: 'daily_plum_frost',
      name: '疏影寒梅',
      badgeLabel: '疏影寒梅',
      subtitle: '东方画意 · 暗香浮动',
      poeticLine: '疏影横斜水清浅，暗香浮动月黄昏',
      category: SeasonalThemeCategory.dailyCurated,
      isDark: true,
      accentPrimary: Color(0xFFFB7185),
      accentSecondary: Color(0xFF38BDF8),
      skyColors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF2B1D34)],
      glowPrimary: Color(0xFFFB7185),
      glowSecondary: Color(0xFF60A5FA),
      glassTint: Color(0xFF141C2E),
      sceneArt: SeasonalSceneArt.winterPlumSnow,
    ),
    DesktopSeasonalTheme(
      id: 'daily_ocean_breeze',
      name: '沧海晴澜',
      badgeLabel: '沧海晴澜',
      subtitle: '自然画廊 · 晴海蔚蓝',
      poeticLine: '海风澄澈，晴澜万里，行所当行',
      category: SeasonalThemeCategory.dailyCurated,
      isDark: false,
      accentPrimary: Color(0xFF0284C7),
      accentSecondary: Color(0xFF06B6D4),
      skyColors: [Color(0xFFCDEEFF), Color(0xFFE7F7FF), Color(0xFFD0F2F2)],
      glowPrimary: Color(0xFF38BDF8),
      glowSecondary: Color(0xFF22D3EE),
      glassTint: Color(0xFFF5FCFF),
      sceneArt: SeasonalSceneArt.dragonClouds,
    ),
  ];

  static final List<DesktopSeasonalTheme> allThemes = [
    ...chineseFestivals,
    ...westernFestivals,
    ...solarTerms,
    ...dailyCurated,
  ];

  static final Map<String, DesktopSeasonalTheme> _byId = {
    for (final t in allThemes) t.id: t,
  };

  /// 按类别筛选供皮肤工坊图鉴展示（清明节同时归入传统佳节与二十四节气）。
  static List<DesktopSeasonalTheme> byCategory(SeasonalThemeCategory cat) {
    switch (cat) {
      case SeasonalThemeCategory.chineseFestival:
        final qingming = _byId['term_qingming']!;
        return [
          ...chineseFestivals.take(4),
          qingming,
          ...chineseFestivals.skip(4),
        ];
      case SeasonalThemeCategory.westernFestival:
        return westernFestivals;
      case SeasonalThemeCategory.solarTerm:
        return solarTerms;
      case SeasonalThemeCategory.dailyCurated:
        return dailyCurated;
    }
  }

  static DesktopSeasonalTheme? findById(String id) => _byId[id.trim()];

  static String nameOf(String id) => _byId[id]?.name ?? id;

  static const Map<MeteorologicalSeason, List<String>> _seasonDailyPlaylists = {
    MeteorologicalSeason.spring: [
      'daily_sakura_breeze',
      'daily_celadon_peaks',
      'daily_sunrise',
      'daily_bamboo_rain',
      'daily_ink_wash',
      'daily_ocean_breeze',
      'daily_sunset',
      'daily_starry_aurora',
    ],
    MeteorologicalSeason.summer: [
      'daily_lotus_mist',
      'daily_ocean_breeze',
      'daily_bamboo_rain',
      'daily_celadon_peaks',
      'daily_starry_aurora',
      'daily_sunrise',
      'daily_sunset',
      'daily_ink_wash',
    ],
    MeteorologicalSeason.autumn: [
      'daily_ginkgo_gold',
      'daily_sunset',
      'daily_sunrise',
      'daily_ink_wash',
      'daily_celadon_peaks',
      'daily_starry_aurora',
      'daily_ocean_breeze',
      'daily_plum_frost',
    ],
    MeteorologicalSeason.winter: [
      'daily_snow',
      'daily_sunrise',
      'daily_plum_frost',
      'daily_starry_aurora',
      'daily_sunset',
      'daily_ink_wash',
      'daily_celadon_peaks',
      'daily_ocean_breeze',
    ],
  };

  /// 解析指定日期实际生效的每日/节日/节气皮肤。
  ///
  /// - 若 [previewThemeId] 非空且有效，直接返回用户当前锁定的图鉴主题；
  /// - 否则若当天命中节日或二十四节气且 [shuffleOffset] == 0，返回该节日/节气专属皮肤；
  /// - 平日或用户点击「换一张」后，按日期序号与季节画廊确定性轮换，保证相邻两天绝不重复。
  static ResolvedDailySkin resolveForDate(
    DateTime date, {
    String previewThemeId = '',
    int shuffleOffset = 0,
  }) {
    final d = DesktopLunarCalendar.dateOnly(date);
    final lunar = DesktopLunarCalendar.solarToLunar(d);
    final period = DesktopLunarCalendar.currentSolarTermPeriod(d);
    final specialId = DesktopLunarCalendar.matchSpecialThemeId(d);

    if (previewThemeId.isNotEmpty) {
      final manual = findById(previewThemeId);
      if (manual != null) {
        return ResolvedDailySkin(
          theme: manual,
          date: d,
          lunarDate: lunar,
          currentTermPeriod: period,
          isSpecialDay: specialId != null,
          isManualPreview: true,
          isShuffled: false,
        );
      }
    }

    if (specialId != null && shuffleOffset == 0) {
      final special = findById(specialId);
      if (special != null) {
        return ResolvedDailySkin(
          theme: special,
          date: d,
          lunarDate: lunar,
          currentTermPeriod: period,
          isSpecialDay: true,
          isManualPreview: false,
          isShuffled: false,
        );
      }
    }

    final daySerial =
        DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(2020, 1, 1)).inDays;

    DesktopSeasonalTheme picked;
    if (shuffleOffset > 0) {
      // 用户主动点「换一张」：遍历全部 12 款平日精选，确保每次点击都肉眼可见换新
      final idx = ((daySerial + shuffleOffset) % dailyCurated.length +
              dailyCurated.length) %
          dailyCurated.length;
      picked = dailyCurated[idx];
    } else {
      final season = DesktopLunarCalendar.seasonForDate(d);
      final playlist = _seasonDailyPlaylists[season]!;
      final idx =
          (daySerial % playlist.length + playlist.length) % playlist.length;
      picked = findById(playlist[idx]) ?? dailyCurated.first;
    }

    return ResolvedDailySkin(
      theme: picked,
      date: d,
      lunarDate: lunar,
      currentTermPeriod: period,
      isSpecialDay: specialId != null,
      isManualPreview: false,
      isShuffled: shuffleOffset > 0,
    );
  }
}

/// 节日/节气/每日一景的全屏或缩略图渲染器（支持实景图与矢量意境插画混合）。
class DesktopSeasonalBackdrop extends StatelessWidget {
  final DesktopSeasonalTheme theme;
  final double blurRadius;
  final bool compact;

  const DesktopSeasonalBackdrop({
    Key? key,
    required this.theme,
    this.blurRadius = 0.0,
    this.compact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget visual;
    if (theme.scenicAssetPath != null) {
      visual = Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: theme.skyColors.first),
          Image.asset(
            theme.scenicAssetPath!,
            fit: BoxFit.cover,
            alignment: theme.scenicAlignment,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, __, ___) => CustomPaint(
              painter: DesktopSeasonalArtPainter(
                theme: theme,
                compact: compact,
              ),
            ),
          ),
          ColoredBox(
            color: theme.glassTint.withOpacity(theme.isDark ? 0.14 : 0.08),
          ),
        ],
      );
    } else {
      visual = CustomPaint(
        painter: DesktopSeasonalArtPainter(
          theme: theme,
          compact: compact,
        ),
        child: const SizedBox.expand(),
      );
    }

    if (blurRadius > 0.2) {
      visual = ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: blurRadius,
          sigmaY: blurRadius,
          tileMode: TileMode.clamp,
        ),
        child: visual,
      );
    }

    return RepaintBoundary(child: visual);
  }
}

/// 首页 Doodle 提示条中的精致微缩节令徽章（Google Doodle 风格小插画）
class DesktopDoodleEmblem extends StatelessWidget {
  final DesktopSeasonalTheme theme;
  final double width;
  final double height;

  const DesktopDoodleEmblem({
    Key? key,
    required this.theme,
    this.width = 48,
    this.height = 30,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: width,
        height: height,
        child: DesktopSeasonalBackdrop(
          theme: theme,
          compact: true,
        ),
      ),
    );
  }
}

/// 面向全窗背景、缩略图与 Doodle 徽章的多层东方美学 / 节日矢量画引擎。
class DesktopSeasonalArtPainter extends CustomPainter {
  final DesktopSeasonalTheme theme;
  final bool compact;

  const DesktopSeasonalArtPainter({
    required this.theme,
    this.compact = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final rect = Offset.zero & size;

    // 1. 多段大气天空渐变底色
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: theme.skyColors,
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // 2. 非对称柔和体积光晕（透过磨砂玻璃产生温润层次感）
    _drawGlow(
      canvas,
      size,
      Offset(size.width * 0.16, size.height * 0.18),
      size.shortestSide * 0.82,
      theme.glowPrimary.withOpacity(theme.isDark ? 0.34 : 0.42),
    );
    _drawGlow(
      canvas,
      size,
      Offset(size.width * 0.86, size.height * 0.24),
      size.shortestSide * 0.72,
      theme.glowSecondary.withOpacity(theme.isDark ? 0.28 : 0.36),
    );

    // 3. 主题专属多层意境插画
    switch (theme.sceneArt) {
      case SeasonalSceneArt.lanternFireworks:
        _paintLanternFireworks(canvas, size);
        break;
      case SeasonalSceneArt.moonRabbit:
        _paintMoonRabbit(canvas, size);
        break;
      case SeasonalSceneArt.magpieMilkyWay:
        _paintMagpieMilkyWay(canvas, size);
        break;
      case SeasonalSceneArt.dragonBoat:
        _paintDragonBoat(canvas, size);
        break;
      case SeasonalSceneArt.springWillowRain:
        _paintSpringWillowRain(canvas, size);
        break;
      case SeasonalSceneArt.springPetals:
        _paintSpringPetals(canvas, size);
        break;
      case SeasonalSceneArt.summerLotus:
        _paintSummerLotus(canvas, size);
        break;
      case SeasonalSceneArt.summerWheat:
        _paintSummerWheat(canvas, size);
        break;
      case SeasonalSceneArt.autumnMapleGinkgo:
        _paintAutumnMapleGinkgo(canvas, size);
        break;
      case SeasonalSceneArt.winterPlumSnow:
        _paintWinterPlumSnow(canvas, size);
        break;
      case SeasonalSceneArt.riverLanterns:
        _paintRiverLanterns(canvas, size);
        break;
      case SeasonalSceneArt.dragonClouds:
        _paintDragonClouds(canvas, size);
        break;
      case SeasonalSceneArt.newYearFireworks:
        _paintNewYearFireworks(canvas, size);
        break;
      case SeasonalSceneArt.christmasNordic:
        _paintChristmasNordic(canvas, size);
        break;
      case SeasonalSceneArt.halloweenMoon:
        _paintHalloweenMoon(canvas, size);
        break;
      case SeasonalSceneArt.thanksgivingHarvest:
        _paintThanksgivingHarvest(canvas, size);
        break;
      case SeasonalSceneArt.valentineRose:
        _paintValentineRose(canvas, size);
        break;
      case SeasonalSceneArt.bambooMist:
        _paintBambooMist(canvas, size);
        break;
      case SeasonalSceneArt.mountainInk:
        _paintMountainInk(canvas, size);
        break;
      case SeasonalSceneArt.starryAurora:
        _paintStarryAurora(canvas, size);
        break;
    }
  }

  void _drawGlow(
    Canvas canvas,
    Size size,
    Offset center,
    double radius,
    Color color,
  ) {
    final p = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withOpacity(0.0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, p);
  }

  void _drawMountainRidge(
    Canvas canvas,
    Size size,
    double baseYFactor,
    List<double> heights,
    Color color,
  ) {
    final path = Path()..moveTo(0, size.height);
    final step = size.width / (heights.length - 1);
    path.lineTo(0, size.height * (baseYFactor - heights.first));
    for (int i = 0; i < heights.length - 1; i++) {
      final x1 = step * i;
      final y1 = size.height * (baseYFactor - heights[i]);
      final x2 = step * (i + 1);
      final y2 = size.height * (baseYFactor - heights[i + 1]);
      final midX = (x1 + x2) / 2;
      final midY = (y1 + y2) / 2;
      path.quadraticBezierTo(x1, y1, midX, midY);
    }
    path.lineTo(size.width, size.height * (baseYFactor - heights.last));
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawStars(Canvas canvas, Size size, int count, Color color,
      {int seed = 7, double maxY = 0.65}) {
    final rnd = math.Random(seed);
    final paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < count; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height * maxY;
      final r = (compact ? 0.55 : 0.85) + rnd.nextDouble() * (compact ? 0.8 : 1.5);
      paint.color = color.withOpacity(0.25 + rnd.nextDouble() * 0.65);
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset c,
    double r,
    Color color,
  ) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * 0.16, c.dy - r * 0.16, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * 0.16, c.dy + r * 0.16, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * 0.16, c.dy + r * 0.16, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * 0.16, c.dy - r * 0.16, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawFirework(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    int rays,
  ) {
    _drawGlow(canvas, Size(radius * 4, radius * 4), center, radius * 1.45,
        color.withOpacity(0.28));
    final stroke = Paint()
      ..color = color.withOpacity(0.75)
      ..strokeWidth = compact ? 0.8 : 1.5
      ..strokeCap = StrokeCap.round;
    final dot = Paint()..color = color.withOpacity(0.92);
    for (int i = 0; i < rays; i++) {
      final a = (math.pi * 2 * i) / rays;
      final inner = radius * 0.25;
      final outer = radius * (i.isEven ? 1.0 : 0.72);
      final p1 = Offset(center.dx + math.cos(a) * inner,
          center.dy + math.sin(a) * inner);
      final p2 = Offset(center.dx + math.cos(a) * outer,
          center.dy + math.sin(a) * outer);
      canvas.drawLine(p1, p2, stroke);
      canvas.drawCircle(p2, compact ? 0.9 : 1.9, dot);
    }
  }

  void _drawChineseLantern(
    Canvas canvas,
    Offset topAnchor,
    double lanternRadius,
    Color bodyColor,
    Color goldColor,
  ) {
    final cordLen = lanternRadius * 0.9;
    final center = Offset(topAnchor.dx, topAnchor.dy + cordLen + lanternRadius * 0.9);
    _drawGlow(
      canvas,
      Size(lanternRadius * 6, lanternRadius * 6),
      center,
      lanternRadius * 2.5,
      goldColor.withOpacity(0.32),
    );

    final cordPaint = Paint()
      ..color = goldColor.withOpacity(0.8)
      ..strokeWidth = compact ? 0.8 : 1.5;
    canvas.drawLine(topAnchor, Offset(topAnchor.dx, topAnchor.dy + cordLen), cordPaint);

    final ovalRect = Rect.fromCenter(
      center: center,
      width: lanternRadius * 2.15,
      height: lanternRadius * 1.78,
    );
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.2, -0.2),
        colors: [
          Color.lerp(bodyColor, goldColor, 0.35)!,
          bodyColor,
          Color.lerp(bodyColor, Colors.black, 0.28)!,
        ],
      ).createShader(ovalRect);
    canvas.drawOval(ovalRect, bodyPaint);

    // 灯笼金色筋骨弧线
    final ribPaint = Paint()
      ..color = goldColor.withOpacity(0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0.6 : 1.1;
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: lanternRadius * 1.1,
        height: lanternRadius * 1.75,
      ),
      ribPaint,
    );

    // 上下金帽
    final capW = lanternRadius * 0.88;
    final capH = lanternRadius * 0.26;
    final capPaint = Paint()..color = goldColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy - lanternRadius * 0.88),
          width: capW,
          height: capH,
        ),
        const Radius.circular(2),
      ),
      capPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy + lanternRadius * 0.88),
          width: capW * 0.86,
          height: capH,
        ),
        const Radius.circular(2),
      ),
      capPaint,
    );

    // 底部流苏
    final tasselTop = center.dy + lanternRadius * 1.0;
    final tasselLen = lanternRadius * 1.05;
    for (int i = -1; i <= 1; i++) {
      canvas.drawLine(
        Offset(center.dx + i * lanternRadius * 0.16, tasselTop),
        Offset(center.dx + i * lanternRadius * 0.22, tasselTop + tasselLen),
        Paint()
          ..color = (i == 0 ? goldColor : bodyColor).withOpacity(0.85)
          ..strokeWidth = compact ? 0.7 : 1.4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _paintLanternFireworks(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final dark = theme.isDark;
    _drawMountainRidge(
      canvas,
      size,
      1.02,
      [0.18, 0.26, 0.20, 0.30, 0.22, 0.15, 0.24],
      (dark ? const Color(0xFF3E0A16) : const Color(0xFFE7B3A4)).withOpacity(0.55),
    );
    _drawMountainRidge(
      canvas,
      size,
      1.04,
      [0.10, 0.16, 0.12, 0.19, 0.13, 0.11, 0.16],
      (dark ? const Color(0xFF22060D) : const Color(0xFFD98B7A)).withOpacity(0.65),
    );

    // 烟花绽放
    _drawFirework(
      canvas,
      Offset(w * 0.72, h * 0.24),
      size.shortestSide * (compact ? 0.22 : 0.13),
      const Color(0xFFFDE047),
      12,
    );
    _drawFirework(
      canvas,
      Offset(w * 0.30, h * 0.19),
      size.shortestSide * (compact ? 0.16 : 0.095),
      const Color(0xFFFB7185),
      10,
    );

    // 两侧对称错落红灯笼
    final r = size.shortestSide * (compact ? 0.16 : 0.068);
    _drawChineseLantern(
      canvas,
      Offset(w * 0.11, 0),
      r,
      const Color(0xFFDC2626),
      const Color(0xFFFBBF24),
    );
    _drawChineseLantern(
      canvas,
      Offset(w * 0.89, 0),
      r * 0.84,
      const Color(0xFFE11D48),
      const Color(0xFFFDE047),
    );

    // 飘落金箔星火
    _drawStars(canvas, size, compact ? 10 : 32, const Color(0xFFFDE68A),
        seed: 2026, maxY: 0.85);
  }

  void _paintMoonRabbit(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _drawStars(canvas, size, compact ? 14 : 46, Colors.white, seed: 815);

    // 朗月圆盘与光晕
    final moonCenter = Offset(w * 0.78, h * 0.24);
    final moonR = size.shortestSide * (compact ? 0.24 : 0.125);
    _drawGlow(canvas, size, moonCenter, moonR * 3.0,
        const Color(0xFFFDE68A).withOpacity(0.32));
    final moonPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.25),
        colors: const [Color(0xFFFFFBEB), Color(0xFFFDE68A), Color(0xFFF59E0B)],
      ).createShader(Rect.fromCircle(center: moonCenter, radius: moonR));
    canvas.drawCircle(moonCenter, moonR, moonPaint);

    // 祥云轻拂月缘
    _drawCloudRibbon(
      canvas,
      Offset(w * 0.68, h * 0.34),
      w * 0.28,
      size.shortestSide * (compact ? 0.09 : 0.045),
      const Color(0xFF334155).withOpacity(0.55),
    );
    _drawCloudRibbon(
      canvas,
      Offset(w * 0.14, h * 0.22),
      w * 0.24,
      size.shortestSide * (compact ? 0.08 : 0.038),
      Colors.white.withOpacity(0.14),
    );

    // 远山与剪影
    _drawMountainRidge(
      canvas,
      size,
      1.02,
      [0.22, 0.30, 0.19, 0.27, 0.21, 0.33, 0.20],
      const Color(0xFF1E293B).withOpacity(0.75),
    );
    _drawMountainRidge(
      canvas,
      size,
      1.04,
      [0.12, 0.18, 0.11, 0.16, 0.13, 0.20, 0.11],
      const Color(0xFF0F172A).withOpacity(0.88),
    );

    // 飘落金桂
    _drawStars(canvas, size, compact ? 8 : 22, const Color(0xFFFCD34D),
        seed: 915, maxY: 0.9);
  }

  void _paintMagpieMilkyWay(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 银河斜向星带
    canvas.save();
    canvas.translate(w * 0.5, h * 0.45);
    canvas.rotate(-0.42);
    final bandRect = Rect.fromCenter(
      center: Offset.zero,
      width: w * 1.4,
      height: h * 0.34,
    );
    canvas.drawOval(
      bandRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            const Color(0xFFC084FC).withOpacity(0.28),
            const Color(0xFFF472B6).withOpacity(0.22),
            const Color(0xFF93C5FD).withOpacity(0.28),
            Colors.transparent,
          ],
        ).createShader(bandRect),
    );
    canvas.restore();

    _drawStars(canvas, size, compact ? 18 : 65, Colors.white,
        seed: 707, maxY: 0.85);
    _drawFourPointStar(
      canvas,
      Offset(w * 0.24, h * 0.24),
      size.shortestSide * (compact ? 0.13 : 0.042),
      const Color(0xFFFDE68A),
    );
    _drawFourPointStar(
      canvas,
      Offset(w * 0.78, h * 0.18),
      size.shortestSide * (compact ? 0.11 : 0.036),
      const Color(0xFFFBCFE8),
    );

    // 喜鹊飞影
    _drawSwallow(canvas, Offset(w * 0.44, h * 0.32),
        size.shortestSide * (compact ? 0.12 : 0.038), Colors.white.withOpacity(0.72));
    _drawSwallow(canvas, Offset(w * 0.56, h * 0.26),
        size.shortestSide * (compact ? 0.10 : 0.032), const Color(0xFFFBCFE8).withOpacity(0.78));

    _drawMountainRidge(
      canvas,
      size,
      1.03,
      [0.16, 0.24, 0.15, 0.21, 0.18, 0.26, 0.15],
      const Color(0xFF150E31).withOpacity(0.85),
    );
  }

  void _paintDragonBoat(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 青绿叠嶂
    _drawMountainRidge(
      canvas,
      size,
      0.86,
      [0.24, 0.36, 0.20, 0.32, 0.25, 0.38, 0.22],
      const Color(0xFF0D9488).withOpacity(0.20),
    );
    _drawMountainRidge(
      canvas,
      size,
      0.90,
      [0.14, 0.24, 0.16, 0.22, 0.15, 0.26, 0.14],
      const Color(0xFF0F766E).withOpacity(0.28),
    );

    // 水面与波纹
    final waterTop = h * 0.78;
    canvas.drawRect(
      Rect.fromLTRB(0, waterTop, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF14B8A6).withOpacity(0.22),
            const Color(0xFF0F766E).withOpacity(0.38),
          ],
        ).createShader(Rect.fromLTRB(0, waterTop, w, h)),
    );

    final wavePaint = Paint()
      ..color = Colors.white.withOpacity(0.45)
      ..strokeWidth = compact ? 0.8 : 1.5
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 4; i++) {
      final y = waterTop + (h - waterTop) * (0.28 + i * 0.18);
      final x = w * (0.12 + i * 0.18);
      canvas.drawLine(Offset(x, y), Offset(x + w * 0.14, y), wavePaint);
    }

    // 龙舟简约剪影
    final boatY = waterTop + (h - waterTop) * 0.34;
    final boatPath = Path()
      ..moveTo(w * 0.60, boatY)
      ..quadraticBezierTo(w * 0.74, boatY + h * 0.05, w * 0.88, boatY - h * 0.01)
      ..quadraticBezierTo(w * 0.90, boatY - h * 0.06, w * 0.92, boatY - h * 0.07)
      ..quadraticBezierTo(w * 0.86, boatY + h * 0.01, w * 0.62, boatY + h * 0.02)
      ..close();
    canvas.drawPath(boatPath, Paint()..color = const Color(0xFF0F766E).withOpacity(0.75));

    // 左上角竹叶点缀
    _drawBambooCluster(canvas, Offset(w * 0.04, 0), size.shortestSide * (compact ? 0.28 : 0.15),
        const Color(0xFF0F766E).withOpacity(0.38));
  }

  void _paintSpringWillowRain(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _drawMountainRidge(
      canvas,
      size,
      1.02,
      [0.24, 0.34, 0.22, 0.30, 0.24, 0.35, 0.20],
      theme.accentPrimary.withOpacity(0.16),
    );
    _drawMountainRidge(
      canvas,
      size,
      1.04,
      [0.14, 0.20, 0.13, 0.18, 0.15, 0.22, 0.12],
      theme.accentPrimary.withOpacity(0.26),
    );

    // 垂柳丝绦
    final vinePaint = Paint()
      ..color = theme.accentPrimary.withOpacity(0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 0.9 : 1.6;
    final leafPaint = Paint()..color = theme.accentSecondary.withOpacity(0.42);
    for (int i = 0; i < 4; i++) {
      final startX = w * (0.04 + i * 0.045);
      final len = h * (0.42 - i * 0.06);
      final path = Path()
        ..moveTo(startX, 0)
        ..quadraticBezierTo(startX + w * 0.03, len * 0.5, startX + w * 0.01, len);
      canvas.drawPath(path, vinePaint);
      for (int k = 1; k <= 4; k++) {
        final t = k / 5.0;
        final lx = startX + w * 0.015 * t;
        final ly = len * t;
        canvas.save();
        canvas.translate(lx, ly);
        canvas.rotate(k.isEven ? 0.45 : -0.45);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: compact ? 3.5 : 8,
            height: compact ? 1.5 : 3.2,
          ),
          leafPaint,
        );
        canvas.restore();
      }
    }

    // 斜织细雨丝
    final rainPaint = Paint()
      ..color = theme.accentPrimary.withOpacity(0.20)
      ..strokeWidth = compact ? 0.7 : 1.1
      ..strokeCap = StrokeCap.round;
    final rnd = math.Random(405);
    final dropCount = compact ? 10 : 28;
    for (int i = 0; i < dropCount; i++) {
      final rx = rnd.nextDouble() * w;
      final ry = rnd.nextDouble() * h * 0.8;
      final len = size.shortestSide * (compact ? 0.14 : 0.065);
      canvas.drawLine(Offset(rx, ry), Offset(rx - len * 0.35, ry + len), rainPaint);
    }

    // 双燕剪影
    _drawSwallow(canvas, Offset(w * 0.82, h * 0.22),
        size.shortestSide * (compact ? 0.11 : 0.036), theme.accentPrimary.withOpacity(0.55));
  }

  void _paintSpringPetals(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _drawMountainRidge(
      canvas,
      size,
      1.03,
      [0.20, 0.31, 0.21, 0.28, 0.20, 0.33, 0.18],
      theme.accentPrimary.withOpacity(0.14),
    );
    _drawMountainRidge(
      canvas,
      size,
      1.05,
      [0.12, 0.18, 0.12, 0.17, 0.13, 0.21, 0.11],
      theme.accentPrimary.withOpacity(0.22),
    );

    // 飘零花瓣
    final rnd = math.Random(320);
    final count = compact ? 10 : 26;
    for (int i = 0; i < count; i++) {
      final px = rnd.nextDouble() * w;
      final py = rnd.nextDouble() * h * 0.9;
      final angle = rnd.nextDouble() * math.pi;
      final ps = size.shortestSide * (compact ? 0.05 : 0.018) * (0.7 + rnd.nextDouble() * 0.7);
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: ps * 1.8, height: ps),
        Paint()
          ..color = (i.isEven ? theme.glowPrimary : theme.accentSecondary)
              .withOpacity(0.45),
      );
      canvas.restore();
    }

    _drawSwallow(canvas, Offset(w * 0.76, h * 0.22),
        size.shortestSide * (compact ? 0.12 : 0.038), theme.accentPrimary.withOpacity(0.5));
    _drawSwallow(canvas, Offset(w * 0.85, h * 0.30),
        size.shortestSide * (compact ? 0.09 : 0.028), theme.accentPrimary.withOpacity(0.36));
  }

  void _paintSummerLotus(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 柔和日光/夏夜月晕
    final orbCenter = Offset(w * 0.82, h * 0.20);
    final orbR = size.shortestSide * (compact ? 0.18 : 0.085);
    canvas.drawCircle(
      orbCenter,
      orbR,
      Paint()
        ..color = (theme.isDark ? const Color(0xFFFDE68A) : Colors.white)
            .withOpacity(theme.isDark ? 0.72 : 0.62),
    );

    // 底部荷叶剪影
    final leafCol =
        (theme.isDark ? const Color(0xFF14B8A6) : const Color(0xFF0D9488));
    _drawLotusPad(canvas, Offset(w * 0.14, h * 0.94),
        size.shortestSide * (compact ? 0.30 : 0.18), leafCol.withOpacity(0.28));
    _drawLotusPad(canvas, Offset(w * 0.86, h * 0.95),
        size.shortestSide * (compact ? 0.34 : 0.21), leafCol.withOpacity(0.32));

    // 右下雅致荷花
    final flowerC = Offset(w * 0.86, h * 0.85);
    final flowerR = size.shortestSide * (compact ? 0.14 : 0.068);
    final petalCol =
        (theme.isDark ? const Color(0xFFF9A8D4) : const Color(0xFFF43F5E))
            .withOpacity(0.55);
    for (int i = -2; i <= 2; i++) {
      canvas.save();
      canvas.translate(flowerC.dx, flowerC.dy);
      canvas.rotate(i * 0.36);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -flowerR * 0.5),
          width: flowerR * 0.56,
          height: flowerR * 1.15,
        ),
        Paint()..color = petalCol,
      );
      canvas.restore();
    }

    // 夏夜流萤或水光微点
    _drawStars(
      canvas,
      size,
      compact ? 8 : 22,
      theme.isDark ? const Color(0xFFFDE047) : Colors.white,
      seed: 723,
      maxY: 0.85,
    );
  }

  void _drawLotusPad(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy)
      ..arcTo(
        Rect.fromCenter(center: c, width: r * 2.2, height: r * 1.15),
        0.25,
        math.pi * 1.85,
        false,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _paintSummerWheat(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _drawMountainRidge(
      canvas,
      size,
      1.02,
      [0.20, 0.28, 0.18, 0.25, 0.19, 0.29, 0.17],
      theme.accentSecondary.withOpacity(0.20),
    );
    _drawMountainRidge(
      canvas,
      size,
      1.05,
      [0.12, 0.17, 0.11, 0.16, 0.12, 0.18, 0.10],
      theme.accentPrimary.withOpacity(0.26),
    );

    // 两侧摇曳麦穗
    _drawWheatStalk(canvas, Offset(w * 0.08, h), h * 0.34, 0.22,
        theme.accentPrimary.withOpacity(0.45));
    _drawWheatStalk(canvas, Offset(w * 0.92, h), h * 0.38, -0.24,
        theme.accentPrimary.withOpacity(0.45));
  }

  void _drawWheatStalk(
    Canvas canvas,
    Offset base,
    double len,
    double lean,
    Color color,
  ) {
    final tip = Offset(base.dx + len * lean, base.dy - len);
    final ctrl = Offset(base.dx + len * lean * 0.35, base.dy - len * 0.55);
    final path = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, tip.dx, tip.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 1.0 : 1.8,
    );

    final grainPaint = Paint()..color = color;
    for (int i = 0; i < 6; i++) {
      final t = 0.52 + i * 0.085;
      final gx = (1 - t) * (1 - t) * base.dx +
          2 * (1 - t) * t * ctrl.dx +
          t * t * tip.dx;
      final gy = (1 - t) * (1 - t) * base.dy +
          2 * (1 - t) * t * ctrl.dy +
          t * t * tip.dy;
      for (final side in [-1, 1]) {
        canvas.save();
        canvas.translate(gx + side * (compact ? 2.0 : 4.2), gy);
        canvas.rotate(side * 0.55 + lean);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: compact ? 2.4 : 5.2,
            height: compact ? 4.8 : 10.5,
          ),
          grainPaint,
        );
        canvas.restore();
      }
    }
  }

  void _paintAutumnMapleGinkgo(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _drawMountainRidge(
      canvas,
      size,
      1.02,
      [0.22, 0.32, 0.21, 0.28, 0.23, 0.35, 0.20],
      theme.accentPrimary.withOpacity(theme.isDark ? 0.24 : 0.18),
    );
    _drawMountainRidge(
      canvas,
      size,
      1.05,
      [0.13, 0.19, 0.12, 0.17, 0.14, 0.21, 0.12],
      theme.accentSecondary.withOpacity(theme.isDark ? 0.30 : 0.25),
    );

    // 银杏扇叶与丹枫剪影
    final rnd = math.Random(1023);
    final count = compact ? 8 : 22;
    for (int i = 0; i < count; i++) {
      final lx = rnd.nextDouble() * w;
      final ly = rnd.nextDouble() * h * 0.88;
      final angle = rnd.nextDouble() * math.pi * 2;
      final r = size.shortestSide * (compact ? 0.08 : 0.025) * (0.7 + rnd.nextDouble() * 0.6);
      final col = (i.isEven ? theme.accentPrimary : theme.glowPrimary)
          .withOpacity(theme.isDark ? 0.52 : 0.42);
      canvas.save();
      canvas.translate(lx, ly);
      canvas.rotate(angle);
      // 银杏扇形
      final fan = Path()
        ..moveTo(0, r * 0.6)
        ..lineTo(-r * 0.85, -r * 0.35)
        ..quadraticBezierTo(0, -r * 1.1, r * 0.85, -r * 0.35)
        ..close();
      canvas.drawPath(fan, Paint()..color = col);
      canvas.restore();
    }
  }

  void _paintWinterPlumSnow(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 雪山远景
    _drawMountainRidge(
      canvas,
      size,
      1.02,
      [0.24, 0.35, 0.21, 0.31, 0.23, 0.37, 0.20],
      (theme.isDark ? const Color(0xFF334155) : const Color(0xFF94A3B8))
          .withOpacity(theme.isDark ? 0.42 : 0.26),
    );
    _drawMountainRidge(
      canvas,
      size,
      1.05,
      [0.14, 0.21, 0.12, 0.18, 0.15, 0.24, 0.11],
      (theme.isDark ? const Color(0xFF1E293B) : Colors.white)
          .withOpacity(theme.isDark ? 0.65 : 0.62),
    );

    // 寒梅苍枝（右上斜出）
    final branchColor = (theme.isDark
            ? const Color(0xFFCBD5E1)
            : const Color(0xFF475569))
        .withOpacity(0.50);
    final branch = Path()
      ..moveTo(w, h * 0.08)
      ..quadraticBezierTo(w * 0.84, h * 0.14, w * 0.72, h * 0.28);
    canvas.drawPath(
      branch,
      Paint()
        ..color = branchColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 1.2 : 2.6
        ..strokeCap = StrokeCap.round,
    );

    // 梅花五瓣点染
    final blossomColor = const Color(0xFFE11D48).withOpacity(theme.isDark ? 0.78 : 0.62);
    final spots = [
      Offset(w * 0.89, h * 0.12),
      Offset(w * 0.81, h * 0.19),
      Offset(w * 0.74, h * 0.26),
    ];
    final petalR = size.shortestSide * (compact ? 0.055 : 0.018);
    for (final s in spots) {
      for (int i = 0; i < 5; i++) {
        final a = (math.pi * 2 * i) / 5;
        canvas.drawCircle(
          Offset(s.dx + math.cos(a) * petalR * 0.8,
              s.dy + math.sin(a) * petalR * 0.8),
          petalR * 0.62,
          Paint()..color = blossomColor,
        );
      }
      canvas.drawCircle(s, petalR * 0.36, Paint()..color = const Color(0xFFFDE047));
    }

    // 飘落雪花结晶与雪点
    final rnd = math.Random(1222);
    final flakes = compact ? 12 : 36;
    for (int i = 0; i < flakes; i++) {
      final sx = rnd.nextDouble() * w;
      final sy = rnd.nextDouble() * h * 0.92;
      final sr = (compact ? 1.0 : 1.6) + rnd.nextDouble() * (compact ? 1.2 : 3.2);
      canvas.drawCircle(
        Offset(sx, sy),
        sr,
        Paint()..color = Colors.white.withOpacity(0.35 + rnd.nextDouble() * 0.45),
      );
    }
  }

  void _paintRiverLanterns(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _drawStars(canvas, size, compact ? 12 : 38, Colors.white,
        seed: 715, maxY: 0.55);

    // 水面微光
    final waterY = h * 0.72;
    canvas.drawRect(
      Rect.fromLTRB(0, waterY, w, h),
      Paint()..color = const Color(0xFF0A2431).withOpacity(0.75),
    );

    // 浮动莲花水灯
    final lanternXs = [0.16, 0.36, 0.62, 0.84];
    for (int i = 0; i < lanternXs.length; i++) {
      final lx = w * lanternXs[i];
      final ly = waterY + (h - waterY) * (0.28 + (i % 2) * 0.24);
      final r = size.shortestSide * (compact ? 0.08 : 0.032);
      _drawGlow(canvas, size, Offset(lx, ly), r * 3.0,
          const Color(0xFFFBBF24).withOpacity(0.36));
      canvas.drawOval(
        Rect.fromCenter(center: Offset(lx, ly), width: r * 2.1, height: r * 0.95),
        Paint()..color = const Color(0xFFF59E0B).withOpacity(0.85),
      );
      canvas.drawCircle(
        Offset(lx, ly - r * 0.3),
        r * 0.38,
        Paint()..color = const Color(0xFFFFFBEB),
      );
    }
  }

  void _paintDragonClouds(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 祥云层叠
    _drawCloudRibbon(
      canvas,
      Offset(w * 0.08, h * 0.22),
      w * 0.34,
      size.shortestSide * (compact ? 0.14 : 0.065),
      Colors.white.withOpacity(0.65),
    );
    _drawCloudRibbon(
      canvas,
      Offset(w * 0.56, h * 0.16),
      w * 0.36,
      size.shortestSide * (compact ? 0.15 : 0.072),
      Colors.white.withOpacity(0.55),
    );
    _drawCloudRibbon(
      canvas,
      Offset(w * 0.32, h * 0.78),
      w * 0.42,
      size.shortestSide * (compact ? 0.16 : 0.078),
      theme.glowSecondary.withOpacity(0.30),
    );

    _drawMountainRidge(
      canvas,
      size,
      1.04,
      [0.16, 0.24, 0.14, 0.21, 0.17, 0.26, 0.15],
      theme.accentPrimary.withOpacity(0.18),
    );
  }

  void _paintNewYearFireworks(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (theme.isDark) {
      _drawStars(canvas, size, compact ? 14 : 44, Colors.white, seed: 1231);
    }

    _drawFirework(
      canvas,
      Offset(w * 0.22, h * 0.26),
      size.shortestSide * (compact ? 0.22 : 0.12),
      const Color(0xFFFBBF24),
      14,
    );
    _drawFirework(
      canvas,
      Offset(w * 0.78, h * 0.22),
      size.shortestSide * (compact ? 0.24 : 0.135),
      const Color(0xFFF472B6),
      14,
    );
    _drawFirework(
      canvas,
      Offset(w * 0.52, h * 0.16),
      size.shortestSide * (compact ? 0.16 : 0.09),
      const Color(0xFF38BDF8),
      10,
    );

    _drawMountainRidge(
      canvas,
      size,
      1.03,
      [0.18, 0.26, 0.16, 0.23, 0.18, 0.27, 0.15],
      (theme.isDark ? const Color(0xFF17183B) : const Color(0xFFE5A98A))
          .withOpacity(0.65),
    );
  }

  void _paintChristmasNordic(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _drawStars(canvas, size, compact ? 14 : 46, Colors.white,
        seed: 1225, maxY: 0.75);

    // 圣诞北极星
    final starPos = Offset(w * 0.80, h * 0.20);
    final starR = size.shortestSide * (compact ? 0.20 : 0.075);
    _drawGlow(canvas, size, starPos, starR * 2.8,
        const Color(0xFFFDE68A).withOpacity(0.38));
    _drawFourPointStar(canvas, starPos, starR, const Color(0xFFFEF08A));

    // 顶部暖光灯串弧线
    final swag = Path()
      ..moveTo(0, h * 0.04)
      ..quadraticBezierTo(w * 0.26, h * 0.14, w * 0.52, h * 0.03)
      ..quadraticBezierTo(w * 0.76, h * 0.13, w, h * 0.04);
    canvas.drawPath(
      swag,
      Paint()
        ..color = const Color(0xFFFDE68A).withOpacity(0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 0.8 : 1.3,
    );

    // 雪夜松林剪影
    final pinePositions = [0.06, 0.16, 0.27, 0.74, 0.84, 0.93];
    for (int i = 0; i < pinePositions.length; i++) {
      final px = w * pinePositions[i];
      final ph = h * (0.24 + (i % 3) * 0.07);
      final pw = size.shortestSide * (compact ? 0.18 : 0.10);
      final col = (i.isEven
              ? const Color(0xFF0F3D34)
              : const Color(0xFF092A24))
          .withOpacity(0.92);
      final p = Path()
        ..moveTo(px, h - ph)
        ..lineTo(px - pw * 0.65, h)
        ..lineTo(px + pw * 0.65, h)
        ..close();
      canvas.drawPath(p, Paint()..color = col);
    }

    // 飘雪
    _drawStars(canvas, size, compact ? 10 : 30, const Color(0xFFE0F2FE),
        seed: 1224, maxY: 0.95);
  }

  void _paintHalloweenMoon(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _drawStars(canvas, size, compact ? 12 : 34, const Color(0xFFE9D5FF),
        seed: 1031, maxY: 0.65);

    // 巨型琥珀满月
    final moonPos = Offset(w * 0.76, h * 0.26);
    final moonR = size.shortestSide * (compact ? 0.26 : 0.135);
    _drawGlow(canvas, size, moonPos, moonR * 2.8,
        const Color(0xFFF97316).withOpacity(0.35));
    canvas.drawCircle(
      moonPos,
      moonR,
      Paint()
        ..shader = RadialGradient(
          colors: const [Color(0xFFFEF08A), Color(0xFFF97316), Color(0xFFEA580C)],
        ).createShader(Rect.fromCircle(center: moonPos, radius: moonR)),
    );

    // 飞蝠剪影
    _drawSwallow(canvas, Offset(w * 0.64, h * 0.22),
        size.shortestSide * (compact ? 0.12 : 0.042), const Color(0xFF1E0B36));
    _drawSwallow(canvas, Offset(w * 0.72, h * 0.14),
        size.shortestSide * (compact ? 0.09 : 0.032), const Color(0xFF1E0B36));

    // 山丘与右下南瓜灯轮廓
    _drawMountainRidge(
      canvas,
      size,
      1.03,
      [0.16, 0.24, 0.14, 0.20, 0.15, 0.26, 0.14],
      const Color(0xFF140924).withOpacity(0.92),
    );
    final pCenter = Offset(w * 0.88, h * 0.88);
    final pr = size.shortestSide * (compact ? 0.14 : 0.055);
    _drawGlow(canvas, size, pCenter, pr * 2.5,
        const Color(0xFFF97316).withOpacity(0.40));
    canvas.drawOval(
      Rect.fromCenter(center: pCenter, width: pr * 2.2, height: pr * 1.65),
      Paint()..color = const Color(0xFFEA580C),
    );
    canvas.drawCircle(
      Offset(pCenter.dx - pr * 0.35, pCenter.dy - pr * 0.12),
      pr * 0.16,
      Paint()..color = const Color(0xFFFEF08A),
    );
    canvas.drawCircle(
      Offset(pCenter.dx + pr * 0.35, pCenter.dy - pr * 0.12),
      pr * 0.16,
      Paint()..color = const Color(0xFFFEF08A),
    );
  }

  void _paintThanksgivingHarvest(Canvas canvas, Size size) {
    _paintAutumnMapleGinkgo(canvas, size);
    _drawWheatStalk(
      canvas,
      Offset(size.width * 0.09, size.height),
      size.height * 0.38,
      0.22,
      const Color(0xFFB45309).withOpacity(0.46),
    );
    _drawWheatStalk(
      canvas,
      Offset(size.width * 0.91, size.height),
      size.height * 0.42,
      -0.22,
      const Color(0xFFD97706).withOpacity(0.48),
    );
  }

  void _paintValentineRose(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 柔光散景圆斑
    final rnd = math.Random(214);
    final orbs = compact ? 6 : 16;
    for (int i = 0; i < orbs; i++) {
      final ox = rnd.nextDouble() * w;
      final oy = rnd.nextDouble() * h;
      final or = size.shortestSide * (compact ? 0.12 : 0.045) * (0.6 + rnd.nextDouble());
      canvas.drawCircle(
        Offset(ox, oy),
        or,
        Paint()..color = Colors.white.withOpacity(0.18 + rnd.nextDouble() * 0.18),
      );
    }

    // 漂浮爱心剪影
    final hearts = [
      (Offset(w * 0.16, h * 0.24), size.shortestSide * (compact ? 0.15 : 0.055), 0.36),
      (Offset(w * 0.84, h * 0.22), size.shortestSide * (compact ? 0.18 : 0.068), 0.42),
      (Offset(w * 0.88, h * 0.78), size.shortestSide * (compact ? 0.14 : 0.052), 0.32),
      (Offset(w * 0.12, h * 0.80), size.shortestSide * (compact ? 0.12 : 0.045), 0.28),
    ];
    for (final (pos, r, op) in hearts) {
      _drawHeart(canvas, pos, r, theme.accentPrimary.withOpacity(op));
    }
  }

  void _drawHeart(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy + r * 0.65)
      ..cubicTo(c.dx - r * 1.15, c.dy + r * 0.05, c.dx - r * 0.95, c.dy - r * 0.95,
          c.dx, c.dy - r * 0.32)
      ..cubicTo(c.dx + r * 0.95, c.dy - r * 0.95, c.dx + r * 1.15, c.dy + r * 0.05,
          c.dx, c.dy + r * 0.65)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _paintBambooMist(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _drawMountainRidge(
      canvas,
      size,
      1.03,
      [0.20, 0.30, 0.18, 0.26, 0.20, 0.31, 0.17],
      theme.accentPrimary.withOpacity(0.14),
    );

    final stalkPaint = Paint()
      ..color = theme.accentPrimary.withOpacity(0.32)
      ..strokeWidth = compact ? 1.5 : 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.07, h), Offset(w * 0.10, 0), stalkPaint);
    canvas.drawLine(Offset(w * 0.92, h), Offset(w * 0.88, 0), stalkPaint);

    _drawBambooCluster(
      canvas,
      Offset(w * 0.09, h * 0.22),
      size.shortestSide * (compact ? 0.26 : 0.13),
      theme.accentPrimary.withOpacity(0.38),
    );
    _drawBambooCluster(
      canvas,
      Offset(w * 0.89, h * 0.30),
      size.shortestSide * (compact ? 0.24 : 0.12),
      theme.accentPrimary.withOpacity(0.34),
    );
  }

  void _drawBambooCluster(Canvas canvas, Offset origin, double len, Color color) {
    final angles = [-0.7, -0.25, 0.2, 0.65];
    final paint = Paint()..color = color;
    for (final a in angles) {
      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(len * 0.45, 0), width: len, height: len * 0.16),
        paint,
      );
      canvas.restore();
    }
  }

  void _paintMountainInk(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final sunPos = Offset(w * 0.78, h * 0.24);
    final sunR = size.shortestSide * (compact ? 0.18 : 0.085);
    canvas.drawCircle(
      sunPos,
      sunR,
      Paint()..color = Colors.white.withOpacity(theme.isDark ? 0.22 : 0.68),
    );

    _drawMountainRidge(
      canvas,
      size,
      0.98,
      [0.26, 0.42, 0.25, 0.38, 0.28, 0.45, 0.22],
      theme.accentPrimary.withOpacity(0.14),
    );
    _drawMountainRidge(
      canvas,
      size,
      1.02,
      [0.18, 0.28, 0.16, 0.25, 0.19, 0.30, 0.15],
      theme.accentPrimary.withOpacity(0.24),
    );
    _drawMountainRidge(
      canvas,
      size,
      1.06,
      [0.11, 0.17, 0.10, 0.15, 0.12, 0.19, 0.10],
      theme.accentPrimary.withOpacity(0.36),
    );
  }

  void _paintStarryAurora(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _drawStars(canvas, size, compact ? 18 : 60, Colors.white,
        seed: 99, maxY: 0.78);

    // 流动极光光带
    final ribbon = Path()
      ..moveTo(0, h * 0.35)
      ..cubicTo(w * 0.3, h * 0.14, w * 0.65, h * 0.46, w, h * 0.20)
      ..lineTo(w, h * 0.45)
      ..cubicTo(w * 0.65, h * 0.66, w * 0.3, h * 0.36, 0, h * 0.54)
      ..close();
    canvas.drawPath(
      ribbon,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF22D3EE).withOpacity(0.28),
            const Color(0xFF34D399).withOpacity(0.26),
            const Color(0xFFA855F7).withOpacity(0.26),
          ],
        ).createShader(Offset.zero & size),
    );

    _drawMountainRidge(
      canvas,
      size,
      1.03,
      [0.18, 0.28, 0.16, 0.24, 0.19, 0.30, 0.15],
      const Color(0xFF070E24).withOpacity(0.88),
    );
  }

  void _drawCloudRibbon(
    Canvas canvas,
    Offset origin,
    double width,
    double height,
    Color color,
  ) {
    final paint = Paint()..color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(origin.dx, origin.dy, width, height * 0.58),
        Radius.circular(height),
      ),
      paint,
    );
    canvas.drawCircle(
      Offset(origin.dx + width * 0.32, origin.dy),
      height * 0.48,
      paint,
    );
    canvas.drawCircle(
      Offset(origin.dx + width * 0.60, origin.dy - height * 0.08),
      height * 0.58,
      paint,
    );
  }

  void _drawSwallow(Canvas canvas, Offset center, double span, Color color) {
    final p = Path()
      ..moveTo(center.dx - span, center.dy)
      ..quadraticBezierTo(center.dx - span * 0.35, center.dy - span * 0.48,
          center.dx, center.dy)
      ..quadraticBezierTo(center.dx + span * 0.35, center.dy - span * 0.48,
          center.dx + span, center.dy);
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = compact ? 1.0 : 1.8
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant DesktopSeasonalArtPainter oldDelegate) {
    return oldDelegate.theme.id != theme.id || oldDelegate.compact != compact;
  }
}
