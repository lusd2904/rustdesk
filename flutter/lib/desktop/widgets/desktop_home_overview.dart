import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/widgets/animated_rotation_widget.dart';
import 'package:flutter_hbb/common/widgets/peer_tab_page.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/connection_page.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/desktop/theme/desktop_skin.dart';
import 'package:flutter_hbb/desktop/theme/modern_theme.dart';
import 'package:flutter_hbb/models/peer_tab_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

/// 从本机所有 IPv4 地址中挑选最适合同 Wi-Fi 直连的真实局域网 IP：
/// 过滤回环 (127.x)、链路本地 (169.254.x)、代理 TUN 虚拟段 (198.18-19.x) 及 CGNAT/Tailscale (100.64-127.x)。
String? selectBestLanIpv4(Iterable<String> candidates) {
  String? best;
  int bestRank = 999;

  for (final raw in candidates) {
    final ip = raw.trim();
    final parts = ip.split('.');
    if (parts.length != 4) continue;
    final o0 = int.tryParse(parts[0]);
    final o1 = int.tryParse(parts[1]);
    final o2 = int.tryParse(parts[2]);
    final o3 = int.tryParse(parts[3]);
    if (o0 == null || o1 == null || o2 == null || o3 == null) continue;
    if (o0 < 0 || o0 > 255 || o1 < 0 || o1 > 255 || o2 < 0 || o2 > 255 || o3 < 0 || o3 > 255) {
      continue;
    }

    if (o0 == 127 || o0 == 0) continue;
    if (o0 == 169 && o1 == 254) continue;
    if (o0 == 198 && (o1 == 18 || o1 == 19)) continue;
    if (o0 == 100 && o1 >= 64 && o1 <= 127) continue;

    int rank;
    if (o0 == 192 && o1 == 168) {
      rank = 0;
    } else if (o0 == 10) {
      rank = 1;
    } else if (o0 == 172 && o1 >= 16 && o1 <= 31) {
      rank = 2;
    } else {
      rank = 3;
    }

    if (rank < bestRank) {
      bestRank = rank;
      best = ip;
      if (rank == 0) break;
    }
  }
  return best;
}

Future<String?> resolveLocalLanIpv4() async {
  try {
    final interfaces = await NetworkInterface.list(
      includeLoopback: false,
      type: InternetAddressType.IPv4,
    );
    final ips = <String>[];
    for (final iface in interfaces) {
      final name = iface.name.toLowerCase();
      if (name.startsWith('utun') ||
          name.startsWith('tun') ||
          name.startsWith('tap') ||
          name.startsWith('lo') ||
          name.startsWith('bridge') ||
          name.startsWith('awdl') ||
          name.startsWith('llw')) {
        continue;
      }
      for (final addr in iface.addresses) {
        ips.add(addr.address);
      }
    }
    return selectBestLanIpv4(ips);
  } catch (_) {
    return null;
  }
}

SvcStatus parseSvcStatusNum(int statusNum) {
  if (statusNum == 0) return SvcStatus.connecting;
  if (statusNum == 1) return SvcStatus.ready;
  return SvcStatus.notReady;
}

class DesktopHomeOverview extends StatefulWidget {
  final Widget Function(BuildContext context)? warningBannerBuilder;

  const DesktopHomeOverview({
    Key? key,
    this.warningBannerBuilder,
  }) : super(key: key);

  @override
  State<DesktopHomeOverview> createState() => _DesktopHomeOverviewState();
}

class _DesktopHomeOverviewState extends State<DesktopHomeOverview> {
  final RxBool _obscurePassword = true.obs;
  final RxString _lanIp = ''.obs;
  final RxBool _directIpEnabled = false.obs;
  final RxString _customServer = ''.obs;
  Timer? _refreshTimer;
  Timer? _statusTimer;

  @override
  void initState() {
    super.initState();
    _refreshLocalMeta();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 12),
      (_) => _refreshLocalMeta(),
    );
    _statusTimer = periodic_immediate(
      const Duration(seconds: 1),
      _pollConnectStatus,
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _statusTimer?.cancel();
    super.dispose();
  }

  Future<void> _pollConnectStatus() async {
    try {
      final raw = await bind.mainGetConnectStatus();
      if (!mounted || raw.isEmpty) return;
      final status = jsonDecode(raw) as Map<String, dynamic>;
      final statusNum = status['status_num'] as int?;
      if (statusNum != null) {
        stateGlobal.svcStatus.value = parseSvcStatusNum(statusNum);
      }
      final videoConnCount = status['video_conn_count'];
      if (videoConnCount is int) {
        stateGlobal.videoConnCount.value = videoConnCount;
      }
    } catch (_) {}
  }

  Future<void> _refreshLocalMeta() async {
    try {
      _customServer.value =
          bind.mainGetOptionSync(key: 'custom-rendezvous-server').trim();
    } catch (_) {}

    try {
      _directIpEnabled.value = option2bool(
        kOptionDirectServer,
        bind.mainGetOptionSync(key: kOptionDirectServer),
      );
    } catch (_) {}

    final ip = await resolveLocalLanIpv4();
    if (mounted && ip != null) {
      _lanIp.value = ip;
    }
  }

  Future<void> _toggleDirectIp(bool next) async {
    if (isOptionFixed(kOptionDirectServer)) return;
    _directIpEnabled.value = next;
    try {
      await bind.mainSetOption(
        key: kOptionDirectServer,
        value: bool2option(kOptionDirectServer, next),
      );
      showToast(next ? '已开启允许 IP 直连' : '已关闭允许 IP 直连');
    } catch (_) {}
  }

  bool _arePermissionsReady() {
    if (!isMacOS) return true;
    try {
      return bind.mainIsCanScreenRecording(prompt: false) &&
          bind.mainIsProcessTrusted(prompt: false) &&
          bind.mainIsCanInputMonitoring(prompt: false);
    } catch (_) {
      return true;
    }
  }

  Future<void> _openQuickAddFavoriteDialog(BuildContext context) async {
    final idCtrl = TextEditingController();
    final aliasCtrl = TextEditingController();
    final modern = ModernThemeExtension.of(context);
    final isDark = modern.isDark;
    final dialogBg =
        isDark ? const Color(0xFF141925) : const Color(0xFFFFFFFF);
    final borderCol =
        isDark ? Colors.white.withOpacity(0.12) : const Color(0xFFE5E7EB);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: borderCol),
        ),
        title: Text(
          '预存常用设备',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: modern.textPrimary,
          ),
        ),
        content: SizedBox(
          width: 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: idCtrl,
                autofocus: true,
                style: ModernTypography.monoStyle(
                  fontSize: 14,
                  color: modern.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: '设备 ID 或局域网 IP',
                  hintText: '例如 196282730 或 192.168.2.30',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: aliasCtrl,
                style: TextStyle(fontSize: 14, color: modern.textPrimary),
                decoration: InputDecoration(
                  labelText: '备注名称（可选）',
                  hintText: '例如 家里的电脑',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  isDense: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(translate('Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: modern.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('存入收藏'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final rawId = idCtrl.text.replaceAll(' ', '').trim();
      final alias = aliasCtrl.text.trim();
      if (rawId.isNotEmpty) {
        try {
          await bind.mainSetPeerAlias(id: rawId, alias: alias);
          final favs = (await bind.mainGetFav()).toList();
          if (!favs.contains(rawId)) {
            favs.add(rawId);
            await bind.mainStoreFav(favs: favs);
          }
          await bind.mainLoadFavPeers();
          gFFI.peerTabModel.setCurrentTab(PeerTabIndex.fav.index);
          showToast('已添加到收藏');
        } catch (e) {
          debugPrint('quick add favorite failed: $e');
        }
      }
    }
    idCtrl.dispose();
    aliasCtrl.dispose();
  }

  void _triggerLanDiscovery() {
    try {
      gFFI.peerTabModel.setCurrentTab(PeerTabIndex.lan.index);
      bind.mainDiscover();
      showToast('正在扫描局域网设备…');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    DesktopSkinController.instance.ensureLoaded();
    return Obx(() {
      final cfg = DesktopSkinController.instance.config.value;
      final isStacked = cfg.homeLayout == DesktopHomeLayout.stackedOverview;
      final warningWidget = widget.warningBannerBuilder?.call(context);

      return LayoutBuilder(
        builder: (context, constraints) {
          final isTightHeight = constraints.maxHeight < 480;
          final isNarrowWidth = constraints.maxWidth < 640;

          const connectBar = ConnectionPage(headerOnly: true);

          final body = isStacked
              ? _buildStackedLayout(
                  context,
                  isNarrow: isNarrowWidth,
                  isTightHeight: isTightHeight,
                )
              : _buildSplitLayout(
                  context,
                  isNarrow: isNarrowWidth,
                  isTightHeight: isTightHeight,
                );

          final column = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              connectBar,
              if (warningWidget != null) warningWidget,
              if (!isTightHeight) const DesktopDailyDoodleBanner(),
              const SizedBox(height: 12),
              if (isTightHeight)
                body
              else
                Expanded(child: body),
            ],
          );

          final content = Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: column,
          );

          if (isTightHeight) {
            return SingleChildScrollView(child: content);
          }
          return content;
        },
      );
    });
  }

  /// 构图 1：上下通栏一屏总览（上：本机名片 + 网络与快捷状态，下：通栏设备区）
  Widget _buildStackedLayout(
    BuildContext context, {
    required bool isNarrow,
    required bool isTightHeight,
  }) {
    final topSection = isNarrow
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildIdentityCard(context),
              const SizedBox(height: 12),
              _buildNetworkQuickCard(context),
            ],
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 11, child: _buildIdentityCard(context)),
                const SizedBox(width: 12),
                Expanded(flex: 10, child: _buildNetworkQuickCard(context)),
              ],
            ),
          );

    final devicesCard = _buildDevicesGlassPanel(
      context,
      minHeight: isTightHeight ? 176 : null,
    );

    return Column(
      key: const ValueKey('home_layout_stacked'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        topSection,
        const SizedBox(height: 12),
        if (isTightHeight)
          devicesCard
        else
          Expanded(child: devicesCard),
      ],
    );
  }

  /// 构图 2：左右双浮卡一屏总览（左：悬浮本机信息与快捷状态卡，右：悬浮设备卡）
  Widget _buildSplitLayout(
    BuildContext context, {
    required bool isNarrow,
    required bool isTightHeight,
  }) {
    if (isNarrow) {
      return _buildStackedLayout(
        context,
        isNarrow: true,
        isTightHeight: isTightHeight,
      );
    }

    final leftFloatingCard = DesktopGlassCard(
      padding: const EdgeInsets.all(15),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildIdentityInner(context, compact: true),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Divider(
                height: 1,
                thickness: 1,
                color: ModernThemeExtension.of(context).borderStrong,
              ),
            ),
            _buildNetworkQuickInner(context, compact: true),
          ],
        ),
      ),
    );

    final rightDevicesCard = _buildDevicesGlassPanel(
      context,
      minHeight: isTightHeight ? 240 : null,
    );

    return Row(
      key: const ValueKey('home_layout_split'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: 274, child: leftFloatingCard),
        const SizedBox(width: 12),
        Expanded(child: rightDevicesCard),
      ],
    );
  }

  Widget _buildIdentityCard(BuildContext context) {
    return DesktopGlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: _buildIdentityInner(context, compact: false),
    );
  }

  Widget _buildIdentityInner(BuildContext context, {required bool compact}) {
    final modern = ModernThemeExtension.of(context);
    final cfg = DesktopSkinController.instance.config.value;
    final isDark = cfg.isDarkSurface(Theme.of(context).brightness);

    return ChangeNotifierProvider<ServerModel>.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(
        builder: (context, model, _) {
          final showOneTime = model.approveMode != 'click' &&
              model.verificationMethod != kUsePermanentPassword;
          final hasPassword = showOneTime &&
              model.serverPasswd.text.isNotEmpty &&
              model.serverPasswd.text != '-';
          final idText = model.serverId.text.trim();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      compact
                          ? translate('Your Desktop')
                          : '${translate('Your Desktop')} · 本机名片',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: modern.textPrimary,
                      ),
                    ),
                  ),
                  _buildInlineReadyTag(context),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: compact ? 8 : 10,
                ),
                decoration: BoxDecoration(
                  color: cfg.glassFillStrong(isDark),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: modern.borderStrong, width: 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '远程 ID',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: modern.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          GestureDetector(
                            onDoubleTap: () {
                              if (idText.isNotEmpty) {
                                Clipboard.setData(ClipboardData(text: idText));
                                showToast(translate('Copied'));
                              }
                            },
                            child: Text(
                              idText.isEmpty ? '-' : idText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ModernTypography.monoStyle(
                                fontSize: compact ? 18 : 20,
                                fontWeight: FontWeight.w700,
                                color: modern.textPrimary,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _CopyChipButton(
                      label: compact ? '复制' : '复制 ID',
                      onTap: () {
                        if (idText.isNotEmpty) {
                          Clipboard.setData(ClipboardData(text: idText));
                          showToast(translate('Copied'));
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 9),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: cfg.glassFillSoft(isDark),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: modern.borderStrong, width: 1),
                ),
                child: Row(
                  children: [
                    Text(
                      showOneTime ? translate('One-time Password') : '固定密码',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: modern.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Obx(() {
                        final obscure = _obscurePassword.value;
                        final display = !showOneTime
                            ? '已启用'
                            : (!hasPassword
                                ? '-'
                                : (obscure ? '••••••' : model.serverPasswd.text));
                        return GestureDetector(
                          onDoubleTap: () {
                            if (hasPassword) {
                              Clipboard.setData(ClipboardData(
                                  text: model.serverPasswd.text));
                              showToast(translate('Copied'));
                            }
                          },
                          child: Text(
                            display,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ModernTypography.monoStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: modern.textPrimary,
                              letterSpacing: obscure && hasPassword ? 1.8 : 0.6,
                            ),
                          ),
                        );
                      }),
                    ),
                    if (hasPassword)
                      Obx(() {
                        final obscure = _obscurePassword.value;
                        return _TinyIconBtn(
                          tooltip: obscure
                              ? translate('Show')
                              : translate('Hide'),
                          icon: obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          onTap: () => _obscurePassword.value = !obscure,
                        );
                      }),
                    if (showOneTime)
                      AnimatedRotationWidget(
                        onPressed: () => bind.mainUpdateTemporaryPassword(),
                        child: Tooltip(
                          message: translate('Refresh Password'),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.refresh_rounded,
                              size: 15,
                              color: modern.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    if (!bind.isDisableSettings())
                      _TinyIconBtn(
                        tooltip: translate('Change Password'),
                        icon: Icons.edit_outlined,
                        onTap: () => DesktopSettingPage.switch2page(
                            SettingsTabKey.safety),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInlineReadyTag(BuildContext context) {
    final modern = ModernThemeExtension.of(context);
    return Obx(() {
      final status = stateGlobal.svcStatus.value;
      final stopped = Get.isRegistered<RxBool>(tag: 'stop-service')
          ? Get.find<RxBool>(tag: 'stop-service').value
          : false;
      final isReady = !stopped && status == SvcStatus.ready;
      final dotColor = isReady
          ? modern.online
          : (stopped || status == SvcStatus.connecting
              ? modern.warn
              : modern.danger);
      final textColor = isReady
          ? modern.onlineText
          : (stopped || status == SvcStatus.connecting
              ? modern.warnText
              : modern.danger);
      final text = stopped
          ? translate('Service is not running')
          : status == SvcStatus.connecting
              ? translate('connecting_status')
              : status == SvcStatus.notReady
                  ? translate('not_ready_status')
                  : '随时可连';

      final pill = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: dotColor.withOpacity(0.14),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dotColor,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              text,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      );
      if (stopped) {
        return Tooltip(
          message: translate('Start service'),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => start_service(true),
            child: pill,
          ),
        );
      }
      return pill;
    });
  }

  Widget _buildNetworkQuickCard(BuildContext context) {
    return DesktopGlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: _buildNetworkQuickInner(context, compact: false),
    );
  }

  Widget _buildNetworkQuickInner(BuildContext context,
      {required bool compact}) {
    final modern = ModernThemeExtension.of(context);
    return Obx(() {
      final ip = _lanIp.value;
      final server = _customServer.value;
      final directEnabled = _directIpEnabled.value;
      final permReady = _arePermissionsReady();
      final dividerColor = modern.borderStrong;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '网络与快捷状态',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: modern.textPrimary,
                  ),
                ),
              ),
              if (!bind.isDisableSettings())
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () =>
                      DesktopSettingPage.switch2page(SettingsTabKey.network),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Text(
                      '网络设置 →',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: modern.accent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          _kvRow(
            label: compact ? '局域网 IP' : '局域网直连（同 Wi-Fi）',
            modern: modern,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ip.isEmpty ? '获取中…' : ip,
                  style: ModernTypography.monoStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: modern.textPrimary,
                  ),
                ),
                if (ip.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  _CopyChipButton(
                    label: '复制',
                    compact: true,
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: ip));
                      showToast(translate('Copied'));
                    },
                  ),
                ],
              ],
            ),
          ),
          Divider(height: 1, color: dividerColor),
          _kvRow(
            label: '私有中继',
            modern: modern,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: compact ? 130 : 170),
                  child: Text(
                    server.isEmpty ? '公共服务器' : server,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ModernTypography.monoStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: modern.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: dividerColor),
          _kvRow(
            label: '允许 IP 直连',
            modern: modern,
            trailing: SizedBox(
              height: 22,
              child: Transform.scale(
                scale: 0.72,
                alignment: Alignment.centerRight,
                child: Switch(
                  value: directEnabled,
                  activeColor: Colors.white,
                  activeTrackColor: modern.online,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: modern.borderStrong,
                  onChanged: isOptionFixed(kOptionDirectServer)
                      ? null
                      : _toggleDirectIp,
                ),
              ),
            ),
          ),
          Divider(height: 1, color: dividerColor),
          _kvRow(
            label: isMacOS ? '系统远控权限' : '服务状态',
            modern: modern,
            trailing: Text(
              permReady
                  ? (isMacOS ? '录屏 · 控制 · 输入 ✓' : '服务运行正常 ✓')
                  : '待补全授权',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: permReady ? modern.onlineText : modern.warnText,
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _kvRow({
    required String label,
    required ModernThemeExtension modern,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: modern.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: trailing,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDevicesGlassPanel(BuildContext context, {double? minHeight}) {
    final child = PeerTabPage(
      embeddedOverview: true,
      onAddFavorite: () => _openQuickAddFavoriteDialog(context),
      onScanLan: _triggerLanDiscovery,
    );

    final panel = DesktopGlassCard(
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
      child: child,
    );

    if (minHeight != null) {
      return SizedBox(height: minHeight, child: panel);
    }
    return panel;
  }
}

class _CopyChipButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool compact;

  const _CopyChipButton({
    required this.label,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final modern = ModernThemeExtension.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 9,
          vertical: compact ? 2 : 4,
        ),
        decoration: BoxDecoration(
          color: modern.accentSoft,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: compact ? 10.5 : 11,
            fontWeight: FontWeight.w600,
            color: modern.accent,
          ),
        ),
      ),
    );
  }
}

class _TinyIconBtn extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  const _TinyIconBtn({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final modern = ModernThemeExtension.of(context);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 15, color: modern.textSecondary),
        ),
      ),
    );
  }
}
