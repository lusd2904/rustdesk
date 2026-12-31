import 'package:flutter/material.dart';
import 'package:flutter_hbb/desktop/theme/desktop_skin.dart';
import 'package:flutter_hbb/desktop/theme/modern_theme.dart';
import 'package:flutter_hbb/desktop/widgets/desktop_home_overview.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DesktopSkinConfig serialization & palette', () {
    test('round-trips all skin ids and home layouts cleanly', () {
      for (final id in DesktopSkinId.values) {
        final raw = DesktopSkinConfig.skinIdToStorage(id);
        expect(DesktopSkinConfig.parseSkinId(raw), id);
      }
      expect(DesktopSkinConfig.parseSkinId('unknown'), DesktopSkinId.sunrise);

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

  group('selectBestLanIpv4', () {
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

  group('DesktopSkinScope & picker dialog widget checks', () {
    testWidgets('renders skin scope, glass cards, and live switches skins & layouts',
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
  });
}
