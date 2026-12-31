import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/widgets/animated_rotation_widget.dart';
import 'package:flutter_hbb/common/widgets/custom_password.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/connection_page.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/desktop/pages/desktop_tab_page.dart';
import 'package:flutter_hbb/desktop/theme/modern_theme.dart';
import 'package:flutter_hbb/desktop/widgets/desktop_home_overview.dart';
import 'package:flutter_hbb/desktop/widgets/update_progress.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:flutter_hbb/utils/multi_window_manager.dart';
import 'package:flutter_hbb/utils/platform_channel.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:window_manager/window_manager.dart';
import 'package:window_size/window_size.dart' as window_size;

class DesktopHomePage extends StatefulWidget {
  const DesktopHomePage({Key? key}) : super(key: key);

  @override
  State<DesktopHomePage> createState() => _DesktopHomePageState();
}

const borderColor = Color(0xFF2F65BA);
const _kOptionCollapseHomeSidebar = 'collapse-home-sidebar';
const _kSidebarExpandedWidth = 248.0;
const _kSidebarCollapsedWidth = 56.0;

class _DesktopHomePageState extends State<DesktopHomePage>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  final _leftPaneScrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;
  var systemError = '';
  StreamSubscription? _uniLinksSubscription;
  var svcStopped = false.obs;
  var watchIsCanScreenRecording = false;
  var watchIsProcessTrust = false;
  var watchIsInputMonitoring = false;
  var watchIsCanRecordAudio = false;
  Timer? _updateTimer;
  bool isCardClosed = false;

  final RxBool _editHover = false.obs;
  final RxBool _block = false.obs;
  final RxBool _obscurePassword = true.obs;
  bool _sidebarCollapsed = false;
  final RxBool _collapseBtnHover = false.obs;
  final RxBool _collapsedExpandHover = false.obs;
  final RxBool _collapsedCopyHover = false.obs;
  final RxBool _collapsedSettingsHover = false.obs;

  final GlobalKey _childKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final modern = ModernThemeExtension.of(context);
    final isIncomingOnly = bind.isIncomingOnly();
    final isOutgoingOnly = bind.isOutgoingOnly();
    if (!isIncomingOnly && !isOutgoingOnly) {
      return _buildBlock(
        child: DesktopHomeOverview(
          warningBannerBuilder: (ctx) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                buildPresetPasswordWarning(),
                Obx(() => buildHelpCards(stateGlobal.updateUrl.value)),
              ],
            );
          },
        ),
      );
    }
    return _buildBlock(
        child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        buildLeftPane(context),
        if (!isIncomingOnly)
          VerticalDivider(width: 1, thickness: 1, color: modern.border),
        if (!isIncomingOnly) Expanded(child: buildRightPane(context)),
      ],
    ));
  }

  Widget _buildBlock({required Widget child}) {
    return buildRemoteBlock(
        block: _block, mask: true, use: canBeBlocked, child: child);
  }

  void _toggleSidebar() {
    final next = !_sidebarCollapsed;
    setState(() {
      _sidebarCollapsed = next;
    });
    _collapseBtnHover.value = false;
    _collapsedExpandHover.value = false;
    _collapsedCopyHover.value = false;
    _collapsedSettingsHover.value = false;
    bind.mainSetLocalOption(
      key: _kOptionCollapseHomeSidebar,
      value: next ? 'Y' : defaultOptionNo,
    );
  }

  Widget _buildBrandHeader(BuildContext context) {
    final modern = ModernThemeExtension.of(context);
    final appName = bind.mainGetAppNameSync();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 12, 14),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: Center(
              child: loadIcon(26),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
                color: modern.textPrimary,
              ),
            ),
          ),
          if (!bind.isIncomingOnly())
            _sidebarIconButton(
              key: const ValueKey('home_sidebar_collapse_btn'),
              context: context,
              tooltip: translate('Collapse'),
              hover: _collapseBtnHover,
              onTap: _toggleSidebar,
              icon: Obx(() {
                final hovered = _collapseBtnHover.value;
                return Icon(
                  Icons.keyboard_double_arrow_left_rounded,
                  size: 17,
                  color: hovered ? modern.textPrimary : modern.textTertiary,
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _buildCollapsedRailButton({
    Key? key,
    required BuildContext context,
    required String tooltip,
    required IconData icon,
    required VoidCallback onTap,
    required RxBool hover,
    double iconSize = 17,
  }) {
    final modern = ModernThemeExtension.of(context);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(8),
        onHover: (v) => hover.value = v,
        onTap: onTap,
        child: Obx(() {
          final hovered = hover.value;
          return Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: hovered ? modern.surfaceHover : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: iconSize,
              color: hovered ? modern.textPrimary : modern.textSecondary,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCollapsedSidebarBody(
    BuildContext context, {
    required bool isOutgoingOnly,
  }) {
    final modern = ModernThemeExtension.of(context);
    final appName = bind.mainGetAppNameSync();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 15),
          Tooltip(
            message: appName,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: _toggleSidebar,
              child: SizedBox(
                width: 34,
                height: 34,
                child: Center(child: loadIcon(26)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildCollapsedRailButton(
            key: const ValueKey('home_sidebar_expand_btn'),
            context: context,
            tooltip: translate('Expand'),
            icon: Icons.keyboard_double_arrow_right_rounded,
            iconSize: 18,
            hover: _collapsedExpandHover,
            onTap: _toggleSidebar,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Container(
              width: 24,
              height: 1,
              color: modern.border,
            ),
          ),
          if (!isOutgoingOnly)
            Consumer<ServerModel>(
              builder: (context, model, _) {
                final id = model.serverId.text.trim();
                final tip = id.isNotEmpty
                    ? '${translate("Copy to clipboard")} (${translate("ID")}: $id)'
                    : translate("Copy to clipboard");
                return _buildCollapsedRailButton(
                  key: const ValueKey('home_sidebar_copy_id_btn'),
                  context: context,
                  tooltip: tip,
                  icon: Icons.copy_rounded,
                  hover: _collapsedCopyHover,
                  onTap: () {
                    if (model.serverId.text.isNotEmpty) {
                      Clipboard.setData(
                          ClipboardData(text: model.serverId.text));
                      showToast(translate("Copied"));
                    }
                  },
                );
              },
            ),
          if (!isOutgoingOnly && !bind.isDisableSettings())
            const SizedBox(height: 6),
          if (!bind.isDisableSettings())
            _buildCollapsedRailButton(
              key: const ValueKey('home_sidebar_settings_btn'),
              context: context,
              tooltip: translate('Settings'),
              icon: Icons.settings_outlined,
              hover: _collapsedSettingsHover,
              onTap: () {
                if (isOutgoingOnly) {
                  if (DesktopSettingPage.tabKeys.isNotEmpty) {
                    DesktopSettingPage.switch2page(
                        DesktopSettingPage.tabKeys[0]);
                  }
                } else {
                  DesktopTabPage.onAddSetting();
                }
              },
            ),
        ],
      ),
    );
  }

  Widget _buildDesktopInfoCard(BuildContext context) {
    final modern = ModernThemeExtension.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: modern.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: modern.border, width: 1),
        boxShadow: modern.isDark
            ? null
            : [
                BoxShadow(
                  color: modern.cardShadow,
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  translate("Your Desktop"),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: modern.textPrimary,
                  ),
                ),
              ),
              buildPopupMenu(context),
            ],
          ),
          const SizedBox(height: 12),
          buildIDBoard(context),
          Divider(height: 22, thickness: 1, color: modern.border),
          buildPasswordBoard(context),
        ],
      ),
    );
  }

  Widget buildLeftPane(BuildContext context) {
    final modern = ModernThemeExtension.of(context);
    final isIncomingOnly = bind.isIncomingOnly();
    final isOutgoingOnly = bind.isOutgoingOnly();
    final children = <Widget>[
      if (!isOutgoingOnly) buildPresetPasswordWarning(),
      if (bind.isCustomClient())
        Align(
          alignment: Alignment.center,
          child: loadPowered(context),
        ),
      _buildBrandHeader(context),
      if (!isOutgoingOnly) _buildDesktopInfoCard(context) else buildTip(context),
      FutureBuilder<Widget>(
        future: Future.value(
            Obx(() => buildHelpCards(stateGlobal.updateUrl.value))),
        builder: (_, data) {
          if (data.hasData) {
            if (isIncomingOnly) {
              if (isInHomePage()) {
                Future.delayed(Duration(milliseconds: 300), () {
                  _updateWindowSize();
                });
              }
            }
            return data.data!;
          } else {
            return const Offstage();
          }
        },
      ),
    ];
    if (isIncomingOnly) {
      children.addAll([
        Divider(height: 20, color: modern.border),
        OnlineStatusWidget(
          compact: true,
          onSvcStatusChanged: () {
            if (isInHomePage()) {
              Future.delayed(Duration(milliseconds: 300), () {
                _updateWindowSize();
              });
            }
          },
        ).marginOnly(left: 14, right: 14, bottom: 14)
      ]);
    }
    if (isIncomingOnly) {
      return ChangeNotifierProvider.value(
        value: gFFI.serverModel,
        child: Container(
          width: 280.0,
          color: modern.sidebarBg,
          child: SingleChildScrollView(
            controller: _leftPaneScrollController,
            child: Column(
              key: _childKey,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      );
    }

    final isCollapsed = _sidebarCollapsed;
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        width: isCollapsed ? _kSidebarCollapsedWidth : _kSidebarExpandedWidth,
        color: modern.sidebarBg,
        child: Column(
          children: [
            Expanded(
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    IgnorePointer(
                      ignoring: isCollapsed,
                      child: ExcludeFocus(
                        excluding: isCollapsed,
                        child: ExcludeSemantics(
                          excluding: isCollapsed,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 140),
                            opacity: isCollapsed ? 0.0 : 1.0,
                            child: OverflowBox(
                              alignment: Alignment.topLeft,
                              minWidth: _kSidebarExpandedWidth,
                              maxWidth: _kSidebarExpandedWidth,
                              child: SingleChildScrollView(
                                controller: _leftPaneScrollController,
                                child: Column(
                                  key: _childKey,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: children,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    IgnorePointer(
                      ignoring: !isCollapsed,
                      child: ExcludeFocus(
                        excluding: !isCollapsed,
                        child: ExcludeSemantics(
                          excluding: !isCollapsed,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 140),
                            opacity: isCollapsed ? 1.0 : 0.0,
                            child: OverflowBox(
                              alignment: Alignment.topLeft,
                              minWidth: _kSidebarCollapsedWidth,
                              maxWidth: _kSidebarCollapsedWidth,
                              child: _buildCollapsedSidebarBody(
                                context,
                                isOutgoingOnly: isOutgoingOnly,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!isOutgoingOnly)
              Padding(
                padding: isCollapsed
                    ? const EdgeInsets.fromLTRB(11, 8, 11, 14)
                    : const EdgeInsets.fromLTRB(14, 8, 14, 14),
                child: OnlineStatusWidget(
                  compact: true,
                  collapsed: isCollapsed,
                ),
              ),
            if (isOutgoingOnly)
              LayoutBuilder(
                builder: (context, constraints) {
                  if (isCollapsed || constraints.maxWidth < 96) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        child: Obx(
                          () => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: _editHover.value
                                  ? modern.surfaceHover
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.settings_outlined,
                                  color: _editHover.value
                                      ? modern.textPrimary
                                      : modern.textSecondary,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  translate('Settings'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _editHover.value
                                        ? modern.textPrimary
                                        : modern.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        onTap: () {
                          if (DesktopSettingPage.tabKeys.isNotEmpty) {
                            DesktopSettingPage.switch2page(
                                DesktopSettingPage.tabKeys[0]);
                          }
                        },
                        onHover: (value) => _editHover.value = value,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  buildRightPane(BuildContext context) {
    final modern = ModernThemeExtension.of(context);
    return Container(
      color: modern.canvasBg,
      child: ConnectionPage(),
    );
  }

  Widget _sidebarIconButton({
    Key? key,
    required BuildContext context,
    required String tooltip,
    required Widget icon,
    required VoidCallback onTap,
    required RxBool hover,
  }) {
    final modern = ModernThemeExtension.of(context);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(6),
        onHover: (v) => hover.value = v,
        onTap: onTap,
        child: Obx(() => Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: hover.value ? modern.surfaceHover : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: icon,
            )),
      ),
    );
  }

  buildIDBoard(BuildContext context) {
    final modern = ModernThemeExtension.of(context);
    final model = gFFI.serverModel;
    final copyHover = false.obs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          translate("ID"),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: modern.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: GestureDetector(
                onDoubleTap: () {
                  Clipboard.setData(ClipboardData(text: model.serverId.text));
                  showToast(translate("Copied"));
                },
                child: TextFormField(
                  controller: model.serverId,
                  readOnly: true,
                  decoration: const InputDecoration(
                    filled: false,
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 2),
                  ),
                  style: ModernTypography.monoStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: modern.textPrimary,
                    letterSpacing: 0.4,
                  ),
                ).workaroundFreezeLinuxMint(),
              ),
            ),
            const SizedBox(width: 4),
            _sidebarIconButton(
              context: context,
              tooltip: translate('Copy'),
              hover: copyHover,
              onTap: () {
                Clipboard.setData(ClipboardData(text: model.serverId.text));
                showToast(translate("Copied"));
              },
              icon: Obx(() => Icon(
                    Icons.copy_rounded,
                    size: 16,
                    color: copyHover.value
                        ? modern.textPrimary
                        : modern.textTertiary,
                  )),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildPopupMenu(BuildContext context) {
    final modern = ModernThemeExtension.of(context);
    final RxBool hover = false.obs;
    return _sidebarIconButton(
      context: context,
      tooltip: translate('Settings'),
      hover: hover,
      onTap: DesktopTabPage.onAddSetting,
      icon: Obx(() => Icon(
            Icons.more_horiz_rounded,
            size: 18,
            color: hover.value ? modern.textPrimary : modern.textTertiary,
          )),
    );
  }

  buildPasswordBoard(BuildContext context) {
    return ChangeNotifierProvider.value(
        value: gFFI.serverModel,
        child: Consumer<ServerModel>(
          builder: (context, model, child) {
            return buildPasswordBoard2(context, model);
          },
        ));
  }

  buildPasswordBoard2(BuildContext context, ServerModel model) {
    final modern = ModernThemeExtension.of(context);
    final RxBool eyeHover = false.obs;
    final RxBool refreshHover = false.obs;
    final RxBool editHover = false.obs;
    final showOneTime = model.approveMode != 'click' &&
        model.verificationMethod != kUsePermanentPassword;
    final hasPassword = showOneTime &&
        model.serverPasswd.text.isNotEmpty &&
        model.serverPasswd.text != '-';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AutoSizeText(
          translate("One-time Password"),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: modern.textSecondary,
          ),
          maxLines: 1,
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: GestureDetector(
                onDoubleTap: () {
                  if (showOneTime) {
                    Clipboard.setData(
                        ClipboardData(text: model.serverPasswd.text));
                    showToast(translate("Copied"));
                  }
                },
                child: Obx(() {
                  final obscure = _obscurePassword.value;
                  return TextFormField(
                    controller: model.serverPasswd,
                    readOnly: true,
                    obscureText: hasPassword && obscure,
                    obscuringCharacter: '•',
                    decoration: const InputDecoration(
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 2),
                    ),
                    style: ModernTypography.monoStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: modern.textPrimary,
                      letterSpacing: 0.8,
                    ),
                  ).workaroundFreezeLinuxMint();
                }),
              ),
            ),
            if (hasPassword)
              Obx(() => _sidebarIconButton(
                    context: context,
                    tooltip: _obscurePassword.value
                        ? translate('Show')
                        : translate('Hide'),
                    hover: eyeHover,
                    onTap: () =>
                        _obscurePassword.value = !_obscurePassword.value,
                    icon: Icon(
                      _obscurePassword.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 16,
                      color: eyeHover.value
                          ? modern.textPrimary
                          : modern.textTertiary,
                    ),
                  )),
            if (showOneTime)
              AnimatedRotationWidget(
                onPressed: () => bind.mainUpdateTemporaryPassword(),
                child: Tooltip(
                  message: translate('Refresh Password'),
                  child: Obx(() => Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: refreshHover.value
                              ? modern.surfaceHover
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: RotatedBox(
                          quarterTurns: 2,
                          child: Icon(
                            Icons.refresh_rounded,
                            color: refreshHover.value
                                ? modern.textPrimary
                                : modern.textTertiary,
                            size: 16,
                          ),
                        ),
                      )),
                ),
                onHover: (value) => refreshHover.value = value,
              ),
            if (!bind.isDisableSettings())
              _sidebarIconButton(
                context: context,
                tooltip: translate('Change Password'),
                hover: editHover,
                onTap: () =>
                    DesktopSettingPage.switch2page(SettingsTabKey.safety),
                icon: Obx(() => Icon(
                      Icons.edit_outlined,
                      size: 15,
                      color: editHover.value
                          ? modern.textPrimary
                          : modern.textTertiary,
                    )),
              ),
          ],
        ),
      ],
    );
  }

  buildTip(BuildContext context) {
    final isOutgoingOnly = bind.isOutgoingOnly();
    return Padding(
      padding:
          const EdgeInsets.only(left: 20.0, right: 16, top: 16.0, bottom: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              if (!isOutgoingOnly)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    translate("Your Desktop"),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
            ],
          ),
          SizedBox(
            height: 10.0,
          ),
          if (!isOutgoingOnly)
            Text(
              translate("desk_tip"),
              overflow: TextOverflow.clip,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (isOutgoingOnly)
            Text(
              translate("outgoing_only_desk_tip"),
              overflow: TextOverflow.clip,
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }

  Widget buildHelpCards(String updateUrl) {
    if (isWindows &&
        !bind.isDisableInstallation() &&
        bind.mainIsInstalled() &&
        !bind.isOutgoingOnly() &&
        !mainGetBoolOptionSync(kOptionStopService) &&
        !bind.mainIsInstalledDaemon(prompt: false)) {
      return buildInstallCard("", "install_daemon_tip", "Install", () async {
        await rustDeskWinManager.closeAllSubWindows();
        await start_service(true);
      });
    }
    if (!bind.isCustomClient() &&
        updateUrl.isNotEmpty &&
        !isCardClosed &&
        bind.mainUriPrefixSync().contains('rustdesk')) {
      final isToUpdate = (isWindows || isMacOS) && bind.mainIsInstalled();
      String btnText = isToUpdate ? 'Update' : 'Download';
      GestureTapCallback onPressed = () async {
        final Uri url = Uri.parse('https://rustdesk.com/download');
        await launchUrl(url);
      };
      if (isToUpdate) {
        onPressed = () {
          handleUpdate(updateUrl);
        };
      }
      return buildInstallCard(
          "Status",
          "${translate("new-version-of-{${bind.mainGetAppNameSync()}}-tip")} (${bind.mainGetNewVersion()}).",
          btnText,
          onPressed,
          closeButton: true,
          help: isToUpdate ? 'Changelog' : null,
          link: isToUpdate
              ? 'https://github.com/rustdesk/rustdesk/releases/tag/${bind.mainGetNewVersion()}'
              : null);
    }
    if (systemError.isNotEmpty) {
      return buildInstallCard("", systemError, "", () {});
    }

    if (isWindows && !bind.isDisableInstallation()) {
      if (!bind.mainIsInstalled()) {
        return buildInstallCard(
            "", bind.isOutgoingOnly() ? "" : "install_tip", "Install",
            () async {
          await rustDeskWinManager.closeAllSubWindows();
          bind.mainGotoInstall();
        });
      } else if (bind.mainIsInstalledLowerVersion()) {
        return buildInstallCard(
            "Status", "Your installation is lower version.", "Click to upgrade",
            () async {
          await rustDeskWinManager.closeAllSubWindows();
          bind.mainUpdateMe();
        });
      }
    } else if (isMacOS) {
      final isOutgoingOnly = bind.isOutgoingOnly();
      if (!(isOutgoingOnly || bind.mainIsCanScreenRecording(prompt: false))) {
        return buildInstallCard("Permissions", "config_screen", "Configure",
            () async {
          bind.mainIsCanScreenRecording(prompt: true);
          // macOS shows the request prompt only once per app, so later
          // presses would do nothing without opening the settings pane.
          launchUrl(Uri.parse(
              'x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture'));
          watchIsCanScreenRecording = true;
        }, help: 'Help', link: translate("doc_mac_permission"));
      } else if (!isOutgoingOnly && !bind.mainIsProcessTrusted(prompt: false)) {
        return buildInstallCard("Permissions", "config_acc", "Configure",
            () async {
          bind.mainIsProcessTrusted(prompt: true);
          watchIsProcessTrust = true;
        }, help: 'Help', link: translate("doc_mac_permission"));
      } else if (!bind.mainIsCanInputMonitoring(prompt: false)) {
        return buildInstallCard("Permissions", "config_input", "Configure",
            () async {
          bind.mainIsCanInputMonitoring(prompt: true);
          watchIsInputMonitoring = true;
        }, help: 'Help', link: translate("doc_mac_permission"));
      } else if (!isOutgoingOnly &&
          !svcStopped.value &&
          bind.mainIsInstalled() &&
          !bind.mainIsInstalledDaemon(prompt: false)) {
        return buildInstallCard("", "install_daemon_tip", "Install", () async {
          bind.mainIsInstalledDaemon(prompt: true);
        });
      }
      //// Disable microphone configuration for macOS. We will request the permission when needed.
      // else if ((await osxCanRecordAudio() !=
      //     PermissionAuthorizeType.authorized)) {
      //   return buildInstallCard("Permissions", "config_microphone", "Configure",
      //       () async {
      //     osxRequestAudio();
      //     watchIsCanRecordAudio = true;
      //   });
      // }
    } else if (isLinux) {
      if (bind.isOutgoingOnly()) {
        return Container();
      }
      final LinuxCards = <Widget>[];
      final drmSupported = bind.mainIsInstalled() &&
          bind.mainGetCommonSync(key: 'is-drm-capture-supported') == 'true';
      if (drmSupported && mainGetBoolOptionSync(kOptionAllowDrmCapture)) {
        // DRM capture reaches the session and the login screen: no warning.
      } else if (drmSupported &&
          !isOptionFixed(kOptionAllowDrmCapture) &&
          !bind.isDisableSettings()) {
        final currentIsWayland = bind.mainCurrentIsWayland();
        if (currentIsWayland || bind.mainIsLoginWayland()) {
          LinuxCards.add(buildInstallCard(
              "Warning",
              currentIsWayland ? "wayland-drm-tip" : "login-wayland-drm-tip",
              "Enable", () async {
            await mainSetBoolOption(kOptionAllowDrmCapture, true);
            setState(() {});
          },
              marginTop: LinuxCards.isEmpty ? 20.0 : 5.0,
              help: 'Help',
              link: currentIsWayland
                  ? 'https://rustdesk.com/docs/en/client/linux/#x11-required'
                  : 'https://rustdesk.com/docs/en/client/linux/#login-screen'));
        }
      } else if (bind.mainCurrentIsWayland()) {
        LinuxCards.add(buildInstallCard(
            "Warning", "wayland_experiment_tip", "", () async {},
            marginTop: LinuxCards.isEmpty ? 20.0 : 5.0,
            help: 'Help',
            link: 'https://rustdesk.com/docs/en/client/linux/#x11-required'));
      } else if (bind.mainIsLoginWayland()) {
        LinuxCards.add(buildInstallCard("Warning",
            "Login screen using Wayland is not supported", "", () async {},
            marginTop: LinuxCards.isEmpty ? 20.0 : 5.0,
            help: 'Help',
            link: 'https://rustdesk.com/docs/en/client/linux/#login-screen'));
      }
      if (LinuxCards.isNotEmpty) {
        return Column(
          children: LinuxCards,
        );
      }
    }
    if (bind.isIncomingOnly()) {
      final quitButtonText =
          bind.mainGetBuildinOption(key: kOptionQuitButtonText).trim();
      return Align(
        alignment: Alignment.centerRight,
        child: OutlinedButton(
          onPressed: () {
            SystemNavigator.pop(); // Close the application
            // https://github.com/flutter/flutter/issues/66631
            if (isWindows) {
              exit(0);
            }
          },
          child: Text(quitButtonText.isEmpty ? translate('Quit') : quitButtonText),
        ),
      ).marginAll(14);
    }
    return Container();
  }

  Widget buildInstallCard(String title, String content, String btnText,
      GestureTapCallback onPressed,
      {double marginTop = 20.0,
      String? help,
      String? link,
      bool? closeButton,
      String? closeOption}) {
    if (bind.mainGetBuildinOption(key: kOptionHideHelpCards) == 'Y' &&
        content != 'install_daemon_tip') {
      return const SizedBox();
    }
    void closeCard() async {
      if (closeOption != null) {
        await bind.mainSetLocalOption(key: closeOption, value: 'N');
        if (bind.mainGetLocalOption(key: closeOption) == 'N') {
          setState(() {
            isCardClosed = true;
          });
        }
      } else {
        setState(() {
          isCardClosed = true;
        });
      }
    }

    final modern = ModernThemeExtension.of(context);
    return Stack(
      children: [
        Container(
          margin: EdgeInsets.fromLTRB(
              14, marginTop, 14, bind.isIncomingOnly() ? marginTop : 0),
          decoration: BoxDecoration(
            color: modern.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: modern.borderStrong, width: 1),
            boxShadow: modern.isDark
                ? null
                : [
                    BoxShadow(
                      color: modern.cardShadow,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: (title.isNotEmpty
                      ? <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              translate(title),
                              style: TextStyle(
                                  color: modern.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13),
                            ),
                          ),
                        ]
                      : <Widget>[]) +
                  <Widget>[
                    if (content.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(
                            bottom: btnText.isNotEmpty ? 12 : 0),
                        child: Text(
                          translate(content),
                          style: TextStyle(
                              height: 1.45,
                              color: modern.textSecondary,
                              fontWeight: FontWeight.normal,
                              fontSize: 12),
                        ),
                      )
                  ] +
                  (btnText.isNotEmpty
                      ? <Widget>[
                          SizedBox(
                            width: double.infinity,
                            height: 32,
                            child: ElevatedButton(
                              onPressed: onPressed,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: modern.accent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                translate(btnText),
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                            ),
                          )
                        ]
                      : <Widget>[]) +
                  (help != null
                      ? <Widget>[
                          Center(
                              child: InkWell(
                                  onTap: () async =>
                                      await launchUrl(Uri.parse(link!)),
                                  child: Text(
                                    translate(help),
                                    style: TextStyle(
                                        decoration: TextDecoration.underline,
                                        color: modern.accent,
                                        fontSize: 12),
                                  )).marginOnly(top: 8)),
                        ]
                      : <Widget>[])),
        ),
        if (closeButton != null && closeButton == true)
          Positioned(
            top: marginTop + 2,
            right: 16,
            child: IconButton(
              splashRadius: 14,
              icon: Icon(
                Icons.close_rounded,
                color: modern.textTertiary,
                size: 16,
              ),
              onPressed: closeCard,
            ),
          ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    if (!bind.isIncomingOnly()) {
      _sidebarCollapsed =
          bind.mainGetLocalOption(key: _kOptionCollapseHomeSidebar) == 'Y';
    }
    _updateTimer = periodic_immediate(const Duration(seconds: 1), () async {
      await gFFI.serverModel.fetchID();
      final error = await bind.mainGetError();
      if (systemError != error) {
        systemError = error;
        setState(() {});
      }
      final v = await mainGetBoolOption(kOptionStopService);
      if (v != svcStopped.value) {
        svcStopped.value = v;
        setState(() {});
      }
      if (watchIsCanScreenRecording) {
        if (bind.mainIsCanScreenRecording(prompt: false)) {
          watchIsCanScreenRecording = false;
          setState(() {});
        }
      }
      if (watchIsProcessTrust) {
        if (bind.mainIsProcessTrusted(prompt: false)) {
          watchIsProcessTrust = false;
          setState(() {});
        }
      }
      if (watchIsInputMonitoring) {
        if (bind.mainIsCanInputMonitoring(prompt: false)) {
          watchIsInputMonitoring = false;
          // Do not notify for now.
          // Monitoring may not take effect until the process is restarted.
          // rustDeskWinManager.call(
          //     WindowType.RemoteDesktop, kWindowDisableGrabKeyboard, '');
          setState(() {});
        }
      }
      if (watchIsCanRecordAudio) {
        if (isMacOS) {
          Future.microtask(() async {
            if ((await osxCanRecordAudio() ==
                PermissionAuthorizeType.authorized)) {
              watchIsCanRecordAudio = false;
              setState(() {});
            }
          });
        } else {
          watchIsCanRecordAudio = false;
          setState(() {});
        }
      }
    });
    Get.put<RxBool>(svcStopped, tag: 'stop-service');
    rustDeskWinManager.registerActiveWindowListener(onActiveWindowChanged);

    screenToMap(window_size.Screen screen) => {
          'frame': {
            'l': screen.frame.left,
            't': screen.frame.top,
            'r': screen.frame.right,
            'b': screen.frame.bottom,
          },
          'visibleFrame': {
            'l': screen.visibleFrame.left,
            't': screen.visibleFrame.top,
            'r': screen.visibleFrame.right,
            'b': screen.visibleFrame.bottom,
          },
          'scaleFactor': screen.scaleFactor,
        };

    bool isChattyMethod(String methodName) {
      switch (methodName) {
        case kWindowBumpMouse: return true;
      }

      return false;
    }

    rustDeskWinManager.setMethodHandler((call, fromWindowId) async {
      if (!isChattyMethod(call.method)) {
        debugPrint(
          "[Main] call ${call.method} with args ${call.arguments} from window $fromWindowId");
      }
      if (call.method == kWindowMainWindowOnTop) {
        windowOnTop(null);
      } else if (call.method == kWindowRefreshCurrentUser) {
        gFFI.userModel.refreshCurrentUser();
      } else if (call.method == kWindowGetScreenList) {
        return jsonEncode(
            (await window_size.getScreenList()).map(screenToMap).toList());
      } else if (call.method == kWindowActionRebuild) {
        reloadCurrentWindow();
      } else if (call.method == kWindowEventShow) {
        await rustDeskWinManager.registerActiveWindow(call.arguments["id"]);
      } else if (call.method == kWindowEventHide) {
        await rustDeskWinManager.unregisterActiveWindow(call.arguments['id']);
      } else if (call.method == kWindowConnect) {
        await connectMainDesktop(
          call.arguments['id'],
          isFileTransfer: call.arguments['isFileTransfer'],
          isViewCamera: call.arguments['isViewCamera'],
          isTerminal: call.arguments['isTerminal'],
          isTcpTunneling: call.arguments['isTcpTunneling'],
          isRDP: call.arguments['isRDP'],
          password: call.arguments['password'],
          forceRelay: call.arguments['forceRelay'],
          connToken: call.arguments['connToken'],
          loginMethod: call.arguments['loginMethod'] ?? '',
        );
      } else if (call.method == kWindowBumpMouse) {
        return RdPlatformChannel.instance.bumpMouse(
          dx: call.arguments['dx'],
          dy: call.arguments['dy']);
      } else if (call.method == kWindowEventMoveTabToNewWindow) {
        final args = call.arguments.split(',');
        int? windowId;
        try {
          windowId = int.parse(args[0]);
        } catch (e) {
          debugPrint("Failed to parse window id '${call.arguments}': $e");
        }
        WindowType? windowType;
        try {
          windowType = WindowType.values.byName(args[3]);
        } catch (e) {
          debugPrint("Failed to parse window type '${call.arguments}': $e");
        }
        if (windowId != null && windowType != null) {
          await rustDeskWinManager.moveTabToNewWindow(
              windowId, args[1], args[2], windowType);
        }
      } else if (call.method == kWindowEventOpenMonitorSession) {
        final args = jsonDecode(call.arguments);
        final windowId = args['window_id'] as int;
        final peerId = args['peer_id'] as String;
        final display = args['display'] as int;
        final displayCount = args['display_count'] as int;
        final windowType = args['window_type'] as int;
        final screenRect = parseParamScreenRect(args);
        await rustDeskWinManager.openMonitorSession(
            windowId, peerId, display, displayCount, screenRect, windowType);
      } else if (call.method == kWindowEventRemoteWindowCoords) {
        final windowId = int.tryParse(call.arguments);
        if (windowId != null) {
          return jsonEncode(
              await rustDeskWinManager.getOtherRemoteWindowCoords(windowId));
        }
      }
    });
    _uniLinksSubscription = listenUniLinks();

    if (bind.isIncomingOnly()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _updateWindowSize();
      });
    }
    WidgetsBinding.instance.addObserver(this);
  }

  _updateWindowSize() {
    RenderObject? renderObject = _childKey.currentContext?.findRenderObject();
    if (renderObject == null) {
      return;
    }
    if (renderObject is RenderBox) {
      final size = renderObject.size;
      if (size != imcomingOnlyHomeSize) {
        imcomingOnlyHomeSize = size;
        windowManager.setSize(getIncomingOnlyHomeSize());
      }
    }
  }

  @override
  void dispose() {
    _uniLinksSubscription?.cancel();
    Get.delete<RxBool>(tag: 'stop-service');
    _updateTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      shouldBeBlocked(_block, canBeBlocked);
    }
  }
}

void setPasswordDialog({VoidCallback? notEmptyCallback}) async {
  final p0 = TextEditingController(text: "");
  final p1 = TextEditingController(text: "");
  var errMsg0 = "";
  var errMsg1 = "";
  final localPasswordSet =
      (await bind.mainGetCommon(key: "local-permanent-password-set")) == "true";
  final permanentPasswordSet =
      (await bind.mainGetCommon(key: "permanent-password-set")) == "true";
  final presetPassword = permanentPasswordSet && !localPasswordSet;
  var canSubmit = false;
  final RxString rxPass = "".obs;
  final rules = [
    DigitValidationRule(),
    UppercaseValidationRule(),
    LowercaseValidationRule(),
    // SpecialCharacterValidationRule(),
    MinCharactersValidationRule(8),
  ];
  final maxLength = bind.mainMaxEncryptLen();
  final statusTip = localPasswordSet
      ? translate('password-hidden-tip')
      : (presetPassword ? translate('preset-password-in-use-tip') : '');
  final showStatusTipOnMobile =
      statusTip.isNotEmpty && !isDesktop && !isWebDesktop;

  gFFI.dialogManager.show((setState, close, context) {
    updateCanSubmit() {
      canSubmit = p0.text.trim().isNotEmpty || p1.text.trim().isNotEmpty;
    }

    submit() async {
      if (!canSubmit) {
        return;
      }
      setState(() {
        errMsg0 = "";
        errMsg1 = "";
      });
      final pass = p0.text.trim();
      if (pass.isNotEmpty) {
        final Iterable violations = rules.where((r) => !r.validate(pass));
        if (violations.isNotEmpty) {
          setState(() {
            errMsg0 =
                '${translate('Prompt')}: ${violations.map((r) => r.name).join(', ')}';
          });
          return;
        }
      }
      if (p1.text.trim() != pass) {
        setState(() {
          errMsg1 =
              '${translate('Prompt')}: ${translate("The confirmation is not identical.")}';
        });
        return;
      }
      final ok = await bind.mainSetPermanentPasswordWithResult(password: pass);
      if (!ok) {
        setState(() {
          errMsg0 = '${translate('Prompt')}: ${translate("Failed")}';
        });
        return;
      }
      if (pass.isNotEmpty) {
        notEmptyCallback?.call();
      }
      close();
    }

    return CustomAlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.key, color: MyTheme.accent),
          Text(translate("Set Password")).paddingOnly(left: 10),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 500),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: showStatusTipOnMobile ? 0.0 : 6.0,
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    obscureText: true,
                    decoration: InputDecoration(
                        labelText: translate('Password'),
                        errorText: errMsg0.isNotEmpty ? errMsg0 : null),
                    controller: p0,
                    autofocus: true,
                    onChanged: (value) {
                      rxPass.value = value.trim();
                      setState(() {
                        errMsg0 = '';
                        updateCanSubmit();
                      });
                    },
                    maxLength: maxLength,
                  ).workaroundFreezeLinuxMint(),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(child: PasswordStrengthIndicator(password: rxPass)),
              ],
            ).marginOnly(top: 2, bottom: showStatusTipOnMobile ? 2 : 8),
            SizedBox(
              height: showStatusTipOnMobile ? 0.0 : 8.0,
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    obscureText: true,
                    decoration: InputDecoration(
                        labelText: translate('Confirmation'),
                        errorText: errMsg1.isNotEmpty ? errMsg1 : null),
                    controller: p1,
                    onChanged: (value) {
                      setState(() {
                        errMsg1 = '';
                        updateCanSubmit();
                      });
                    },
                    maxLength: maxLength,
                  ).workaroundFreezeLinuxMint(),
                ),
              ],
            ),
            if (statusTip.isNotEmpty)
              Row(
                children: [
                  Icon(Icons.info, color: Colors.amber, size: 18)
                      .marginOnly(right: 6),
                  Expanded(
                      child: Text(
                    statusTip,
                    style: const TextStyle(fontSize: 13, height: 1.1),
                  ))
                ],
              ).marginOnly(top: 6, bottom: 2),
            SizedBox(
              height: showStatusTipOnMobile ? 0.0 : 8.0,
            ),
            Obx(() => Wrap(
                  runSpacing: showStatusTipOnMobile ? 2.0 : 8.0,
                  spacing: 4,
                  children: rules.map((e) {
                    var checked = e.validate(rxPass.value.trim());
                    return Chip(
                        label: Text(
                          e.name,
                          style: TextStyle(
                              color: checked
                                  ? const Color(0xFF0A9471)
                                  : Color.fromARGB(255, 198, 86, 157)),
                        ),
                        backgroundColor: checked
                            ? const Color(0xFFD0F7ED)
                            : Color.fromARGB(255, 247, 205, 232));
                  }).toList(),
                ))
          ],
        ),
      ),
      actions: (() {
        final cancelButton = dialogButton(
          "Cancel",
          icon: Icon(Icons.close_rounded),
          onPressed: close,
          isOutline: true,
        );
        final removeButton = dialogButton(
          "Remove",
          icon: Icon(Icons.delete_outline_rounded),
          onPressed: () async {
            setState(() {
              errMsg0 = "";
              errMsg1 = "";
            });
            final ok =
                await bind.mainSetPermanentPasswordWithResult(password: "");
            if (!ok) {
              setState(() {
                errMsg0 = '${translate('Prompt')}: ${translate("Failed")}';
              });
              return;
            }
            close();
          },
          buttonStyle: ButtonStyle(
              backgroundColor: MaterialStatePropertyAll(Colors.red)),
        );
        final okButton = dialogButton(
          "OK",
          icon: Icon(Icons.done_rounded),
          onPressed: canSubmit ? submit : null,
        );
        if (!isDesktop && !isWebDesktop && localPasswordSet) {
          return [
            Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    cancelButton,
                    const SizedBox(width: 4),
                    removeButton,
                    const SizedBox(width: 4),
                    okButton,
                  ],
                ),
              ),
            ),
          ];
        }
        return [
          cancelButton,
          if (localPasswordSet) removeButton,
          okButton,
        ];
      })(),
      onSubmit: canSubmit ? submit : null,
      onCancel: close,
    );
  });
}
