import 'dart:io';

import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/desktop/theme/desktop_lunar_calendar.dart';
import 'package:flutter_hbb/desktop/theme/desktop_seasonal_themes.dart';
import 'package:flutter_hbb/desktop/theme/desktop_skin.dart';
import 'package:flutter_hbb/desktop/theme/modern_theme.dart';
import 'package:get/get.dart';

/// 移动端顶部 AppBar 右侧快捷皮肤胶囊按钮
class MobileSkinAppBarAction extends StatelessWidget {
  const MobileSkinAppBarAction({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    DesktopSkinController.instance.ensureLoaded();
    return Obx(() {
      final cfg = DesktopSkinController.instance.config.value;
      final modern = ModernThemeExtension.of(context);
      final isDark = cfg.isDarkSurface(Theme.of(context).brightness);

      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Center(
          child: InkWell(
            key: const ValueKey('mobile_skin_picker_btn'),
            borderRadius: BorderRadius.circular(999),
            onTap: () => showMobileSkinBottomSheet(context),
            child: Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: cfg.isGlassActive
                    ? cfg.glassFillStrong(isDark)
                    : Theme.of(context).cardColor.withOpacity(0.88),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: cfg.isGlassActive
                      ? cfg.glassBorder(isDark)
                      : modern.borderStrong,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    cfg.isAutoDaily
                        ? Icons.auto_awesome_rounded
                        : Icons.palette_outlined,
                    size: 14,
                    color: modern.accent,
                  ),
                  const SizedBox(width: 5),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 88),
                    child: Text(
                      cfg.displayLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: modern.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// 移动端首页 Google Doodle 风格「今日节令 / 节日主题」紧凑玻璃小卡
class MobileDailyDoodleCard extends StatelessWidget {
  const MobileDailyDoodleCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    DesktopSkinController.instance.ensureLoaded();
    return Obx(() {
      final cfg = DesktopSkinController.instance.config.value;
      if (!cfg.isAutoDaily || !cfg.showDoodleBanner) {
        return const SizedBox.shrink();
      }
      final ctrl = DesktopSkinController.instance;
      final daily = cfg.resolvedDaily;
      final modern = ModernThemeExtension.of(context);
      final isDark = cfg.isDarkSurface(Theme.of(context).brightness);
      final tagLabel = daily.isManualPreview
          ? '图鉴预览'
          : daily.isShuffled
              ? '今日手气'
              : daily.theme.categoryTag;

      return Padding(
        padding: const EdgeInsets.fromLTRB(2, 6, 2, 2),
        child: DesktopGlassCard(
          key: const ValueKey('mobile_daily_doodle_card'),
          borderRadius: 14,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => showMobileSkinBottomSheet(
                  context,
                  initialTab: DesktopSkinDialogTab.seasonal,
                ),
                child: DesktopDoodleEmblem(
                  theme: daily.theme,
                  width: 52,
                  height: 36,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showMobileSkinBottomSheet(
                    context,
                    initialTab: DesktopSkinDialogTab.seasonal,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: modern.accentSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tagLabel,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: modern.accent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${daily.theme.name} · ${daily.lunarBadge}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: modern.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        daily.theme.poeticLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: modern.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              if (daily.isManualPreview || daily.isShuffled)
                _MobileTinyCircleBtn(
                  icon: Icons.today_rounded,
                  tooltip: '回到今日',
                  color: modern.accent,
                  bg: modern.accentSoft,
                  onTap: () => ctrl.enableLiveAutoDaily(),
                ),
              _MobileTinyCircleBtn(
                key: const ValueKey('mobile_doodle_shuffle_btn'),
                icon: Icons.shuffle_rounded,
                tooltip: '换一张',
                color: modern.textPrimary,
                bg: isDark
                    ? Colors.white.withOpacity(0.08)
                    : Colors.white.withOpacity(0.65),
                onTap: () => ctrl.shuffleDailySkin(),
              ),
              _MobileTinyCircleBtn(
                key: const ValueKey('mobile_doodle_gallery_btn'),
                icon: Icons.calendar_month_rounded,
                tooltip: '节日节气图鉴',
                color: modern.accent,
                bg: modern.accentSoft,
                onTap: () => showMobileSkinBottomSheet(
                  context,
                  initialTab: DesktopSkinDialogTab.seasonal,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _MobileTinyCircleBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _MobileTinyCircleBtn({
    Key? key,
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.bg,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 15, color: color),
          ),
        ),
      ),
    );
  }
}

/// 移动端底部抽屉皮肤工坊：每日自动（56套节日/节气/画廊）+ 云壳皮肤 + 自定义颜色 + 相册选壁纸
Future<void> showMobileSkinBottomSheet(
  BuildContext context, {
  DesktopSkinDialogTab? initialTab,
}) async {
  DesktopSkinController.instance.ensureLoaded();
  final resolvedTab = initialTab ??
      (DesktopSkinController.instance.config.value.isAutoDaily
          ? DesktopSkinDialogTab.seasonal
          : DesktopSkinDialogTab.classicCustom);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _MobileSkinBottomSheet(initialTab: resolvedTab),
  );
}

class _MobileSkinBottomSheet extends StatefulWidget {
  final DesktopSkinDialogTab initialTab;

  const _MobileSkinBottomSheet({required this.initialTab});

  @override
  State<_MobileSkinBottomSheet> createState() => _MobileSkinBottomSheetState();
}

class _MobileSkinBottomSheetState extends State<_MobileSkinBottomSheet> {
  late DesktopSkinDialogTab _activeTab;
  SeasonalThemeCategory _activeCategory = SeasonalThemeCategory.chineseFestival;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    final cfg = DesktopSkinController.instance.config.value;
    if (cfg.isAutoDaily) {
      _activeCategory = cfg.resolvedDaily.theme.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = DesktopSkinController.instance;
    final screenH = MediaQuery.of(context).size.height;
    final sheetH = (screenH * 0.84).clamp(420.0, 760.0);

    return Obx(() {
      final cfg = ctrl.config.value;
      final isDark = cfg.isDarkSurface(Theme.of(context).brightness);
      final modern = cfg.resolveModernTheme(Theme.of(context).brightness);
      final sheetBg =
          isDark ? const Color(0xFF141925) : const Color(0xFFFFFFFF);
      final subtleBg =
          isDark ? const Color(0xFF1C2333) : const Color(0xFFF6F7FB);
      final borderCol =
          isDark ? Colors.white.withOpacity(0.12) : const Color(0xFFE5E7EB);

      return SafeArea(
        top: false,
        child: Container(
          height: sheetH,
          decoration: BoxDecoration(
            color: sheetBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            border: Border(top: BorderSide(color: borderCol)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: borderCol,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 8, 8),
                child: Row(
                  children: [
                    Icon(
                      _activeTab == DesktopSkinDialogTab.seasonal
                          ? Icons.auto_awesome_rounded
                          : Icons.palette_rounded,
                      size: 19,
                      color: modern.accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '外观皮肤工坊',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: modern.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded,
                          size: 20, color: modern.textSecondary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: subtleBg,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: borderCol),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MobileSegmentBtn(
                          key: const ValueKey('mobile_skin_tab_seasonal'),
                          label: '每日自动 · 节日节气',
                          selected:
                              _activeTab == DesktopSkinDialogTab.seasonal,
                          modern: modern,
                          onTap: () => setState(
                            () => _activeTab = DesktopSkinDialogTab.seasonal,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _MobileSegmentBtn(
                          key: const ValueKey('mobile_skin_tab_classic'),
                          label: '经典皮肤 · 相册壁纸',
                          selected:
                              _activeTab == DesktopSkinDialogTab.classicCustom,
                          modern: modern,
                          onTap: () => setState(
                            () =>
                                _activeTab = DesktopSkinDialogTab.classicCustom,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(height: 1, color: borderCol),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: _activeTab == DesktopSkinDialogTab.seasonal
                      ? _buildSeasonalBody(
                          context,
                          cfg: cfg,
                          ctrl: ctrl,
                          modern: modern,
                          subtleBg: subtleBg,
                          borderCol: borderCol,
                        )
                      : _buildClassicBody(
                          context,
                          cfg: cfg,
                          ctrl: ctrl,
                          modern: modern,
                          subtleBg: subtleBg,
                          borderCol: borderCol,
                        ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSeasonalBody(
    BuildContext context, {
    required DesktopSkinConfig cfg,
    required DesktopSkinController ctrl,
    required ModernThemeExtension modern,
    required Color subtleBg,
    required Color borderCol,
  }) {
    final today =
        cfg.calendarDate ?? DesktopLunarCalendar.dateOnly(DateTime.now());
    final liveToday = DesktopSeasonalThemes.resolveForDate(today);
    final activeDaily = cfg.resolvedDaily;
    final upcoming = DesktopLunarCalendar.findNextUpcomingEvent(
      today,
      resolveName: DesktopSeasonalThemes.nameOf,
    );
    final displayTheme = cfg.isAutoDaily ? activeDaily.theme : liveToday.theme;
    final displayMeta = cfg.isAutoDaily ? activeDaily : liveToday;

    final categories = const <(SeasonalThemeCategory, String)>[
      (SeasonalThemeCategory.chineseFestival, '传统节日'),
      (SeasonalThemeCategory.solarTerm, '二十四节气'),
      (SeasonalThemeCategory.westernFestival, '西方精选'),
      (SeasonalThemeCategory.dailyCurated, '每日画廊'),
    ];
    final items = DesktopSeasonalThemes.byCategory(_activeCategory);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 112,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DesktopSeasonalBackdrop(theme: displayTheme, compact: true),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.black
                            .withOpacity(displayTheme.isDark ? 0.56 : 0.44),
                        Colors.black
                            .withOpacity(displayTheme.isDark ? 0.28 : 0.16),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.22),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              cfg.isAutoDaily
                                  ? (activeDaily.isManualPreview
                                      ? '图鉴预览 · ${displayTheme.categoryTag}'
                                      : '每日自动 · ${displayTheme.categoryTag}')
                                  : '今日推荐 · ${liveToday.theme.categoryTag}',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (upcoming != null)
                            Text(
                              '${upcoming.daysUntil}天后 · ${upcoming.name}',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.92),
                              ),
                            ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        '${displayTheme.name} · ${today.month}月${today.day}日 ${displayMeta.lunarBadge}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displayTheme.poeticLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.90),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: subtleBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderCol),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      key: const ValueKey('mobile_skin_enable_auto_btn'),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: modern.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      icon: const Icon(Icons.auto_awesome_rounded, size: 15),
                      label: Text(
                        !cfg.isAutoDaily
                            ? '启用每日自动'
                            : (activeDaily.isManualPreview ||
                                    activeDaily.isShuffled)
                                ? '恢复今日自动'
                                : '已同步今日',
                        style: const TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                      onPressed: () => ctrl.enableLiveAutoDaily(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: modern.textPrimary,
                      side: BorderSide(color: borderCol),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    icon: Icon(Icons.shuffle_rounded,
                        size: 15, color: modern.accent),
                    label: const Text('换一张', style: TextStyle(fontSize: 12.5)),
                    onPressed: () => ctrl.shuffleDailySkin(),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    '首页显示今日节令小卡',
                    style: TextStyle(fontSize: 12.5, color: modern.textSecondary),
                  ),
                  const Spacer(),
                  Switch(
                    value: cfg.showDoodleBanner,
                    activeColor: Colors.white,
                    activeTrackColor: modern.accent,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: borderCol,
                    onChanged: (v) => ctrl.setShowDoodleBanner(v),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((entry) {
              final selected = _activeCategory == entry.$1;
              final count = DesktopSeasonalThemes.byCategory(entry.$1).length;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => setState(() => _activeCategory = entry.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? modern.accentSoft : subtleBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: selected ? modern.accent : borderCol,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      '${entry.$2} ($count)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? modern.accent : modern.textPrimary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 9,
            crossAxisSpacing: 9,
            childAspectRatio: 1.24,
          ),
          itemBuilder: (context, index) {
            final t = items[index];
            final selected = cfg.isAutoDaily && activeDaily.theme.id == t.id;
            return InkWell(
              borderRadius: BorderRadius.circular(11),
              onTap: () => ctrl.setAutoPreviewTheme(t.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                padding: const EdgeInsets.all(5),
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
                        child: DesktopSeasonalBackdrop(theme: t, compact: true),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      t.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: modern.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildClassicBody(
    BuildContext context, {
    required DesktopSkinConfig cfg,
    required DesktopSkinController ctrl,
    required ModernThemeExtension modern,
    required Color subtleBg,
    required Color borderCol,
  }) {
    final presets = <(DesktopSkinId, String, Widget)>[
      (
        DesktopSkinId.sunrise,
        '晨曦日出',
        Image.asset('assets/skins/theme_bg_sunrise.jpg', fit: BoxFit.cover),
      ),
      (
        DesktopSkinId.sunset,
        '暮色夕阳',
        Image.asset('assets/skins/theme_bg_sunset.jpg', fit: BoxFit.cover),
      ),
      (
        DesktopSkinId.snow,
        '凛冬雪景',
        Image.asset('assets/skins/theme_bg_snow.jpg', fit: BoxFit.cover),
      ),
      (
        DesktopSkinId.auroraLight,
        '晴空极光',
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF93C5FD), Color(0xFFE2E8F0), Color(0xFFC084FC)],
            ),
          ),
        ),
      ),
      (
        DesktopSkinId.auroraDark,
        '极夜深空',
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF581C87)],
            ),
          ),
        ),
      ),
      (
        DesktopSkinId.classic,
        '经典纯净',
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF6F7FB), Color(0xFF181C26)],
              stops: [0.49, 0.51],
            ),
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '云壳预设 & 经典纯净',
          style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: modern.textSecondary),
        ),
        const SizedBox(height: 8),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 9,
          crossAxisSpacing: 9,
          childAspectRatio: 1.24,
          children: presets.map((entry) {
            final selected = cfg.skinId == entry.$1;
            return InkWell(
              borderRadius: BorderRadius.circular(11),
              onTap: () => ctrl.setSkin(entry.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                padding: const EdgeInsets.all(5),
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
                        child: entry.$3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: modern.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Text(
          '自定义主题色',
          style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: modern.textSecondary),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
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
                final active = cfg.skinId == DesktopSkinId.customColor &&
                    (cfg.customPrimaryColor.value & 0x00FFFFFF) ==
                        (preset.primary.value & 0x00FFFFFF);
                return InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => ctrl.setCustomColor(
                    preset.primary,
                    darkGlass: preset.preferDarkGlass,
                  ),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [preset.primary, preset.secondary],
                      ),
                      border: Border.all(
                        color: active
                            ? modern.textPrimary
                            : Colors.white.withOpacity(0.75),
                        width: active ? 2.5 : 1.5,
                      ),
                    ),
                  ),
                );
              }),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: modern.textPrimary,
                  side: BorderSide(color: borderCol),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: Icon(Icons.colorize_rounded,
                    size: 14, color: modern.accent),
                label: const Text('自由取色', style: TextStyle(fontSize: 12)),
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
        const SizedBox(height: 14),
        Text(
          '相册选图做壁纸 & 材质微调',
          style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: modern.textSecondary),
        ),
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
                  if (cfg.hasValidCustomImage) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(cfg.customImagePath),
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        cacheWidth: 160,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: modern.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      icon: const Icon(Icons.photo_library_outlined, size: 16),
                      label: Text(
                        cfg.hasValidCustomImage ? '更换相册壁纸' : '从相册选择壁纸',
                        style: const TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                      onPressed: () => ctrl.pickAndSaveCustomImage(),
                    ),
                  ),
                  if (cfg.hasValidCustomImage) ...[
                    const SizedBox(width: 6),
                    TextButton(
                      onPressed: () => ctrl.clearCustomImage(),
                      child: Text(
                        '移除',
                        style: TextStyle(fontSize: 12, color: modern.danger),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('深色玻璃',
                      style: TextStyle(
                          fontSize: 12.5, color: modern.textSecondary)),
                  const Spacer(),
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
              Row(
                children: [
                  SizedBox(
                    width: 62,
                    child: Text('背景模糊',
                        style: TextStyle(
                            fontSize: 12, color: modern.textSecondary)),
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
                    child: Text('${cfg.blurRadius.round()}px',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                            fontSize: 11, color: modern.textSecondary)),
                  ),
                ],
              ),
              Row(
                children: [
                  SizedBox(
                    width: 62,
                    child: Text('压暗遮罩',
                        style: TextStyle(
                            fontSize: 12, color: modern.textSecondary)),
                  ),
                  Expanded(
                    child: Slider(
                      value: cfg.dimOpacity,
                      min: 0,
                      max: 0.60,
                      divisions: 12,
                      activeColor: modern.accent,
                      onChanged: (v) => ctrl.setDimOpacity(v),
                    ),
                  ),
                  SizedBox(
                    width: 34,
                    child: Text('${(cfg.dimOpacity * 100).round()}%',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                            fontSize: 11, color: modern.textSecondary)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MobileSegmentBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final ModernThemeExtension modern;
  final VoidCallback onTap;

  const _MobileSegmentBtn({
    Key? key,
    required this.label,
    required this.selected,
    required this.modern,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(vertical: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? modern.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : modern.textSecondary,
          ),
        ),
      ),
    );
  }
}
