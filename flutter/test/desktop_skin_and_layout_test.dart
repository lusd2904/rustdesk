import 'package:flutter/material.dart';
import 'package:flutter_hbb/desktop/theme/desktop_lunar_calendar.dart';
import 'package:flutter_hbb/desktop/theme/desktop_seasonal_themes.dart';
import 'package:flutter_hbb/desktop/theme/desktop_skin.dart';
import 'package:flutter_hbb/desktop/theme/modern_theme.dart';
import 'package:flutter_hbb/desktop/widgets/desktop_home_overview.dart';
import 'package:flutter_hbb/mobile/widgets/mobile_skin_widgets.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DesktopSkinConfig serialization & palette', () {
    test('round-trips all skin ids and home layouts cleanly', () {
      for (final id in DesktopSkinId.values) {
        final raw = DesktopSkinConfig.skinIdToStorage(id);
        expect(DesktopSkinConfig.parseSkinId(raw), id);
      }
      expect(DesktopSkinConfig.parseSkinId('unknown'), DesktopSkinId.autoDaily);

      for (final layout in DesktopHomeLayout.values) {
        final raw = DesktopSkinConfig.layoutToStorage(layout);
        expect(DesktopSkinConfig.parseHomeLayout(raw), layout);
      }
      expect(DesktopSkinConfig.parseHomeLayout(''),
          DesktopHomeLayout.stackedOverview);
    });

    test('resolves distinct CloudDock palettes and light/dark surfaces', () {
      const sunrise = DesktopSkinConfig(skinId: DesktopSkinId.sunrise);
      expect(sunrise.isGlassActive, isTrue);
      expect(sunrise.isDarkSurface(Brightness.dark), isFalse);
      expect(sunrise.accentColor(false), const Color(0xFFEA580C));

      const sunset = DesktopSkinConfig(skinId: DesktopSkinId.sunset);
      expect(sunset.isDarkSurface(Brightness.light), isTrue);
      expect(sunset.accentColor(true), const Color(0xFFFB923C));

      const classic = DesktopSkinConfig(skinId: DesktopSkinId.classic);
      expect(classic.isGlassActive, isFalse);
      expect(classic.resolveModernTheme(Brightness.light).canvasBg,
          ModernColors.lightCanvasBg);
      expect(classic.resolveModernTheme(Brightness.dark).canvasBg,
          ModernColors.darkCanvasBg);

      const custom = DesktopSkinConfig(
        skinId: DesktopSkinId.customColor,
        customColorHex: '#059669',
        darkGlass: true,
      );
      expect(custom.isDarkSurface(Brightness.light), isTrue);
      expect(custom.customPrimaryColor, const Color(0xFF059669));
      expect(DesktopSkinConfig.colorToHex(custom.customPrimaryColor), '#059669');
    });
  });

  group('Chinese lunar calendar, 24 solar terms & daily auto skin', () {
    test('accurately resolves Chinese traditional festivals across leap & normal years', () {
      // 2024 腊月三十除夕 & 春节 & 中秋
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2024, 2, 9)),
          'fest_chuxi');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2024, 2, 10)),
          'fest_spring');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2024, 9, 17)),
          'fest_mid_autumn');

      // 2025 含闰六月 + 腊月廿九除夕
      final leapSix = DesktopLunarCalendar.solarToLunar(DateTime(2025, 7, 25));
      expect(leapSix.isLeapMonth, isTrue);
      expect(leapSix.month, 6);
      expect(leapSix.day, 1);
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2025, 1, 28)),
          'fest_chuxi');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2025, 10, 6)),
          'fest_mid_autumn');

      // 2026 主要传统节日
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 2, 16)),
          'fest_chuxi');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 2, 17)),
          'fest_spring');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 3, 3)),
          'fest_lantern');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 3, 5)),
          'term_jingzhe');
      // 2026-03-20 同时为农历二月初二（龙抬头）与春分，传统节日优先
      expect(DesktopLunarCalendar.exactSolarTerm(DateTime(2026, 3, 20)),
          SolarTerm.chunfen);
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 3, 20)),
          'fest_longtaitou');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 4, 5)),
          'term_qingming');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 6, 19)),
          'fest_dragon_boat');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 8, 19)),
          'fest_qixi');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 9, 25)),
          'fest_mid_autumn');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 10, 18)),
          'fest_chongyang');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 12, 31)),
          'fest_new_years_eve');

      // 2027 腊八、小年、除夕、春节
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2027, 1, 1)),
          'fest_new_year');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2027, 1, 15)),
          'fest_laba');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2027, 1, 30)),
          'fest_xiaonian');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2027, 2, 5)),
          'fest_chuxi');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2027, 2, 6)),
          'fest_spring');
    });

    test('computes all 24 solar terms accurately for 2026 & 2027', () {
      final t2026 = DesktopLunarCalendar.solarTermsForYear(2026);
      expect(t2026.length, 24);
      expect(t2026[SolarTerm.xiaohan], DateTime(2026, 1, 5));
      expect(t2026[SolarTerm.lichun], DateTime(2026, 2, 4));
      expect(t2026[SolarTerm.qingming], DateTime(2026, 4, 5));
      expect(t2026[SolarTerm.xiazhi], DateTime(2026, 6, 21));
      expect(t2026[SolarTerm.qiufen], DateTime(2026, 9, 23));
      expect(t2026[SolarTerm.dongzhi], DateTime(2026, 12, 22));

      final t2027 = DesktopLunarCalendar.solarTermsForYear(2027);
      expect(t2027[SolarTerm.lichun], DateTime(2027, 2, 4));
      expect(t2027[SolarTerm.yushui], DateTime(2027, 2, 19));
      expect(t2027[SolarTerm.dongzhi], DateTime(2027, 12, 22));
    });

    test('includes only requested Western holidays (Valentine, Halloween, Thanksgiving, Christmas)', () {
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 2, 14)),
          'fest_valentine');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 10, 31)),
          'fest_halloween');
      expect(DesktopLunarCalendar.thanksgivingDate(2026), DateTime(2026, 11, 26));
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 11, 26)),
          'fest_thanksgiving');
      expect(DesktopLunarCalendar.thanksgivingDate(2027), DateTime(2027, 11, 25));
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 12, 24)),
          'fest_christmas_eve');
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 12, 25)),
          'fest_christmas');

      // 非指定西方节日（例如 4/1 愚人节、3/17 圣帕特里克节）不触发西方节日皮肤
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 4, 1)),
          isNull);
      expect(DesktopLunarCalendar.matchSpecialThemeId(DateTime(2026, 3, 17)),
          isNull);
    });

    test('daily rotation changes deterministically across consecutive ordinary days', () {
      final d1 = DesktopSeasonalThemes.resolveForDate(DateTime(2026, 3, 10));
      final d2 = DesktopSeasonalThemes.resolveForDate(DateTime(2026, 3, 11));
      final d3 = DesktopSeasonalThemes.resolveForDate(DateTime(2026, 3, 12));
      expect(d1.isSpecialDay, isFalse);
      expect(d1.theme.id, isNot(equals(d2.theme.id)));
      expect(d2.theme.id, isNot(equals(d3.theme.id)));

      final shuffled = DesktopSeasonalThemes.resolveForDate(
        DateTime(2026, 3, 10),
        shuffleOffset: 1,
      );
      expect(shuffled.isShuffled, isTrue);
      expect(shuffled.theme.id, isNot(equals(d1.theme.id)));
    });
  });

  group('selectBestLanIpv4 & SvcStatus', () {
    test('filters loopback, TUN 198.18.x, CGNAT 100.64.x and picks LAN IP', () {
      expect(
        selectBestLanIpv4([
          '127.0.0.1',
          '198.18.0.1',
          '100.94.193.7',
          '169.254.12.34',
          '192.168.2.20',
        ]),
        '192.168.2.20',
      );
      expect(
        selectBestLanIpv4(['198.18.0.1', '100.94.193.7', '10.0.1.55']),
        '10.0.1.55',
      );
      expect(
        selectBestLanIpv4(['127.0.0.1', '198.18.0.1', '100.94.193.7']),
        isNull,
      );
    });

    test('parseSvcStatusNum maps backend status codes to SvcStatus', () {
      expect(parseSvcStatusNum(1), SvcStatus.ready);
      expect(parseSvcStatusNum(0), SvcStatus.connecting);
      expect(parseSvcStatusNum(-1), SvcStatus.notReady);
      expect(parseSvcStatusNum(99), SvcStatus.notReady);
    });
  });

  group('DesktopSkinScope, Doodle banner & picker dialog widget checks', () {
    testWidgets('renders classic/custom tab and live switches skins & layouts',
        (tester) async {
      tester.view.physicalSize = const Size(920, 680);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      DesktopSkinController.instance.resetForTest(const DesktopSkinConfig(
        skinId: DesktopSkinId.auroraLight,
        homeLayout: DesktopHomeLayout.stackedOverview,
      ));

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light().copyWith(
            extensions: const [ModernThemeExtension.light],
          ),
          home: Scaffold(
            body: DesktopSkinScope(
              child: Column(
                children: const [
                  Align(
                    alignment: Alignment.centerRight,
                    child: DesktopSkinTitlebarButton(),
                  ),
                  DesktopGlassCard(
                    padding: EdgeInsets.all(16),
                    child: Text('glass-content'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('晴空极光'), findsOneWidget);
      expect(find.text('glass-content'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('desktop_skin_picker_btn')));
      await tester.pumpAndSettle();
      expect(find.text('外观皮肤与主页布局'), findsOneWidget);
      expect(find.text('上下通栏一屏总览'), findsOneWidget);
      expect(find.text('左右双浮卡一屏总览'), findsOneWidget);

      await tester.ensureVisible(find.text('左右双浮卡一屏总览'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('左右双浮卡一屏总览'));
      await tester.pumpAndSettle();
      expect(
        DesktopSkinController.instance.config.value.homeLayout,
        DesktopHomeLayout.splitOverview,
      );

      await DesktopSkinController.instance
          .setSkin(DesktopSkinId.auroraDark, syncThemeMode: false);
      await tester.pumpAndSettle();
      expect(
        DesktopSkinController.instance.config.value.skinId,
        DesktopSkinId.auroraDark,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders Auto Daily Doodle banner and switches festival & solar term previews cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(980, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      DesktopSkinController.instance.resetForTest(DesktopSkinConfig(
        skinId: DesktopSkinId.autoDaily,
        calendarDate: DateTime(2026, 2, 17), // 2026 春节
      ));

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark().copyWith(
            extensions: const [ModernThemeExtension.dark],
          ),
          home: Scaffold(
            body: DesktopSkinScope(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: const [
                    Align(
                      alignment: Alignment.centerRight,
                      child: DesktopSkinTitlebarButton(),
                    ),
                    DesktopDailyDoodleBanner(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('desktop_daily_doodle_banner')),
          findsOneWidget);
      expect(find.text('新春大吉'), findsOneWidget);
      expect(find.text('春节'), findsOneWidget);

      // 打开皮肤工坊图鉴，试看圣诞节与冬至
      await tester.tap(find.byKey(const ValueKey('doodle_gallery_btn')));
      await tester.pumpAndSettle();
      expect(find.text('精选西方节日 (5)'), findsOneWidget);
      await tester.tap(find.text('精选西方节日 (5)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('圣诞节'));
      await tester.pumpAndSettle();
      expect(
        DesktopSkinController.instance.config.value.autoPreviewThemeId,
        'fest_christmas',
      );

      // 切换至二十四节气并预览冬至
      await tester.tap(find.text('二十四节气 (24)'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('冬至'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('冬至'));
      await tester.pumpAndSettle();
      expect(
        DesktopSkinController.instance.config.value.autoPreviewThemeId,
        'term_dongzhi',
      );

      // 点击恢复今日自动
      await tester.ensureVisible(
          find.byKey(const ValueKey('skin_enable_auto_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('skin_enable_auto_btn')));
      await tester.pumpAndSettle();
      expect(
        DesktopSkinController.instance.config.value.autoPreviewThemeId,
        '',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders mobile portrait skin button, Doodle card & bottom sheet without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      DesktopSkinController.instance.resetForTest(DesktopSkinConfig(
        skinId: DesktopSkinId.autoDaily,
        calendarDate: DateTime(2026, 9, 25), // 2026 中秋节
      ));

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark().copyWith(
            extensions: const [ModernThemeExtension.dark],
          ),
          home: DesktopSkinScope(
            transparentScaffold: true,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                title: const Text('RustDesk'),
                actions: const [MobileSkinAppBarAction()],
              ),
              body: const Padding(
                padding: EdgeInsets.all(10),
                child: Column(
                  children: [
                    MobileDailyDoodleCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('mobile_daily_doodle_card')),
          findsOneWidget);
      expect(find.text('中秋团圆'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('mobile_skin_picker_btn')));
      await tester.pumpAndSettle();
      expect(find.text('外观皮肤工坊'), findsOneWidget);

      await tester.tap(find.text('西方精选 (5)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('万圣节'));
      await tester.pumpAndSettle();
      expect(
        DesktopSkinController.instance.config.value.autoPreviewThemeId,
        'fest_halloween',
      );

      await tester.tap(find.byKey(const ValueKey('mobile_skin_tab_classic')));
      await tester.pumpAndSettle();
      expect(find.text('从相册选择壁纸'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
