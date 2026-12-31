// main window right pane

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common/widgets/connection_page_title.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/theme/desktop_skin.dart';
import 'package:flutter_hbb/desktop/theme/modern_theme.dart';
import 'package:flutter_hbb/desktop/widgets/popup_menu.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter_hbb/models/peer_model.dart';

import '../../common.dart';
import '../../common/formatter/id_formatter.dart';
import '../../common/widgets/peer_tab_page.dart';
import '../../common/widgets/autocomplete.dart';
import '../../models/platform_model.dart';
import '../../desktop/widgets/material_mod_popup_menu.dart' as mod_menu;

class OnlineStatusWidget extends StatefulWidget {
  const OnlineStatusWidget({
    Key? key,
    this.onSvcStatusChanged,
    this.compact = false,
    this.collapsed = false,
  }) : super(key: key);

  final VoidCallback? onSvcStatusChanged;
  final bool compact;
  final bool collapsed;

  @override
  State<OnlineStatusWidget> createState() => _OnlineStatusWidgetState();
}

/// State for the connection page.
class _OnlineStatusWidgetState extends State<OnlineStatusWidget> {
  final _svcStopped = Get.find<RxBool>(tag: 'stop-service');
  final _svcIsUsingPublicServer = true.obs;
  Timer? _updateTimer;

  double get em => 14.0;
  double? get height => bind.isIncomingOnly() ? null : em * 3;

  void onUsePublicServerGuide() {
    const url = "https://rustdesk.com/pricing";
    canLaunchUrlString(url).then((can) {
      if (can) {
        launchUrlString(url);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _updateTimer = periodic_immediate(Duration(seconds: 1), () async {
      updateStatus();
    });
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isIncomingOnly = bind.isIncomingOnly();
    final modern = ModernThemeExtension.of(context);
    if (widget.compact) {
      return Obx(() {
        final stopped = _svcStopped.value;
        final status = stateGlobal.svcStatus.value;
        final isReady = !stopped && status == SvcStatus.ready;
        final isWarn = stopped || status == SvcStatus.connecting;
        final dotColor = isReady
            ? modern.online
            : (isWarn ? modern.warn : modern.danger);
        final bgColor = isReady
            ? modern.onlineBg
            : (isWarn ? modern.warnBg : modern.dangerBg);
        final textColor = isReady
            ? modern.onlineText
            : (isWarn ? modern.warnText : modern.danger);
        final statusText = stopped
            ? translate("Service is not running")
            : status == SvcStatus.connecting
                ? translate("connecting_status")
                : status == SvcStatus.notReady
                    ? translate("not_ready_status")
                    : translate('Ready');
        widget.onSvcStatusChanged?.call();
        final isUsingPublic = _svcIsUsingPublicServer.value;
        final showPublicTip = isReady && isUsingPublic;
        return LayoutBuilder(builder: (context, constraints) {
          if (widget.collapsed || constraints.maxWidth < 96) {
            final dotPill = Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: dotColor.withOpacity(0.28), width: 1),
              ),
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                ),
              ),
            );
            final tipMessage = stopped
                ? '$statusText · ${translate("Start service")}'
                : statusText;
            final VoidCallback? onTap = stopped
                ? () async {
                    await start_service(true);
                  }
                : (showPublicTip ? onUsePublicServerGuide : null);
            return Center(
              child: Tooltip(
                message: tipMessage,
                child: onTap != null
                    ? InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: onTap,
                        child: dotPill,
                      )
                    : dotPill,
              ),
            );
          }
          final pill = Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: dotColor.withOpacity(0.28), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    statusText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                ),
                if (stopped)
                  InkWell(
                    onTap: () async {
                      await start_service(true);
                    },
                    child: Text(
                      translate("Start service"),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
              ],
            ),
          );
          if (showPublicTip) {
            return Tooltip(
              message: translate('setup_server_tip'),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onUsePublicServerGuide,
                child: pill,
              ),
            );
          }
          return pill;
        });
      });
    }

    startServiceWidget() => Offstage(
          offstage: !_svcStopped.value,
          child: InkWell(
                  onTap: () async {
                    await start_service(true);
                  },
                  child: Text(translate("Start service"),
                      style: TextStyle(
                          decoration: TextDecoration.underline, fontSize: em)))
              .marginOnly(left: em),
        );

    setupServerWidget() => Flexible(
          child: Offstage(
            offstage: !(!_svcStopped.value &&
                stateGlobal.svcStatus.value == SvcStatus.ready &&
                _svcIsUsingPublicServer.value),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(', ', style: TextStyle(fontSize: em)),
                Flexible(
                  child: InkWell(
                    onTap: onUsePublicServerGuide,
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            translate('setup_server_tip'),
                            style: TextStyle(
                                decoration: TextDecoration.underline,
                                fontSize: em),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        );

    basicWidget() => Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 8,
              width: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: _svcStopped.value ||
                        stateGlobal.svcStatus.value == SvcStatus.connecting
                    ? kColorWarn
                    : (stateGlobal.svcStatus.value == SvcStatus.ready
                        ? Color.fromARGB(255, 50, 190, 166)
                        : Color.fromARGB(255, 224, 79, 95)),
              ),
            ).marginSymmetric(horizontal: em),
            Container(
              width: isIncomingOnly ? 226 : null,
              child: _buildConnStatusMsg(),
            ),
            // stop
            if (!isIncomingOnly) startServiceWidget(),
            // ready && public
            // No need to show the guide if is custom client.
            if (!isIncomingOnly) setupServerWidget(),
          ],
        );

    return Container(
      height: height,
      child: Obx(() => isIncomingOnly
          ? Column(
              children: [
                basicWidget(),
                Align(
                        child: startServiceWidget(),
                        alignment: Alignment.centerLeft)
                    .marginOnly(top: 2.0, left: 22.0),
              ],
            )
          : basicWidget()),
    ).paddingOnly(right: isIncomingOnly ? 8 : 0);
  }

  _buildConnStatusMsg() {
    widget.onSvcStatusChanged?.call();
    return Text(
      _svcStopped.value
          ? translate("Service is not running")
          : stateGlobal.svcStatus.value == SvcStatus.connecting
              ? translate("connecting_status")
              : stateGlobal.svcStatus.value == SvcStatus.notReady
                  ? translate("not_ready_status")
                  : translate('Ready'),
      style: TextStyle(fontSize: em),
    );
  }

  updateStatus() async {
    final status =
        jsonDecode(await bind.mainGetConnectStatus()) as Map<String, dynamic>;
    final statusNum = status['status_num'] as int;
    if (statusNum == 0) {
      stateGlobal.svcStatus.value = SvcStatus.connecting;
    } else if (statusNum == -1) {
      stateGlobal.svcStatus.value = SvcStatus.notReady;
    } else if (statusNum == 1) {
      stateGlobal.svcStatus.value = SvcStatus.ready;
    } else {
      stateGlobal.svcStatus.value = SvcStatus.notReady;
    }
    _svcIsUsingPublicServer.value = await bind.mainIsUsingPublicServer();
    try {
      stateGlobal.videoConnCount.value = status['video_conn_count'] as int;
    } catch (_) {}
  }
}

/// Connection page for connecting to a remote peer.
class ConnectionPage extends StatefulWidget {
  final bool headerOnly;
  const ConnectionPage({Key? key, this.headerOnly = false}) : super(key: key);

  @override
  State<ConnectionPage> createState() => _ConnectionPageState();
}

/// State for the connection page.
class _ConnectionPageState extends State<ConnectionPage>
    with SingleTickerProviderStateMixin, WindowListener {
  /// Controller for the id input bar.
  final _idController = IDTextEditingController();

  final RxBool _idInputFocused = false.obs;
  final FocusNode _idFocusNode = FocusNode();
  final TextEditingController _idEditingController = TextEditingController();

  String selectedConnectionType = 'Connect';

  bool isWindowMinimized = false;

  final AllPeersLoader _allPeersLoader = AllPeersLoader();

  // https://github.com/flutter/flutter/issues/157244
  Iterable<Peer> _autocompleteOpts = [];

  final _menuOpen = false.obs;

  @override
  void initState() {
    super.initState();
    _allPeersLoader.init(setState);
    _idFocusNode.addListener(onFocusChanged);
    if (_idController.text.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final lastRemoteId = await bind.mainGetLastRemoteId();
        if (lastRemoteId != _idController.id) {
          setState(() {
            _idController.id = lastRemoteId;
          });
        }
      });
    }
    Get.put<TextEditingController>(_idEditingController);
    Get.put<IDTextEditingController>(_idController);
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    _idController.dispose();
    windowManager.removeListener(this);
    _allPeersLoader.clear();
    _idFocusNode.removeListener(onFocusChanged);
    _idFocusNode.dispose();
    _idEditingController.dispose();
    if (Get.isRegistered<IDTextEditingController>()) {
      Get.delete<IDTextEditingController>();
    }
    if (Get.isRegistered<TextEditingController>()) {
      Get.delete<TextEditingController>();
    }
    super.dispose();
  }

  @override
  void onWindowEvent(String eventName) {
    super.onWindowEvent(eventName);
    if (eventName == 'minimize') {
      isWindowMinimized = true;
    } else if (eventName == 'maximize' || eventName == 'restore') {
      if (isWindowMinimized && isWindows) {
        // windows can't update when minimized.
        Get.forceAppUpdate();
      }
      isWindowMinimized = false;
    }
  }

  @override
  void onWindowEnterFullScreen() {
    // Remove edge border by setting the value to zero.
    stateGlobal.resizeEdgeSize.value = 0;
  }

  @override
  void onWindowLeaveFullScreen() {
    // Restore edge border to default edge size.
    stateGlobal.resizeEdgeSize.value = stateGlobal.isMaximized.isTrue
        ? kMaximizeEdgeSize
        : windowResizeEdgeSize;
  }

  @override
  void onWindowClose() {
    super.onWindowClose();
    bind.mainOnMainWindowClose();
  }

  void onFocusChanged() {
    _idInputFocused.value = _idFocusNode.hasFocus;
    if (_idFocusNode.hasFocus) {
      if (_allPeersLoader.needLoad) {
        _allPeersLoader.getAllPeers();
      }

      final textLength = _idEditingController.value.text.length;
      // Select all to facilitate removing text, just following the behavior of address input of chrome.
      _idEditingController.selection =
          TextSelection(baseOffset: 0, extentOffset: textLength);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.headerOnly) {
      return _buildRemoteIDTextField(context, compactOverview: true);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 22, 28, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _buildRemoteIDTextField(context),
          ),
          const SizedBox(height: 18),
          const Expanded(child: PeerTabPage()),
        ],
      ),
    );
  }

  /// Callback for the connect button.
  /// Connects to the selected peer.
  void onConnect(
      {bool isFileTransfer = false,
      bool isViewCamera = false,
      bool isTerminal = false,
      bool isTcpTunneling = false}) {
    var id = _idController.id;
    connect(context, id,
        isFileTransfer: isFileTransfer,
        isViewCamera: isViewCamera,
        isTerminal: isTerminal,
        isTcpTunneling: isTcpTunneling);
  }

  MenuEntrySubMenu<String> _requestApprovalMenu(BuildContext context) {
    MenuEntryButton<String> action(String title,
            {bool isFileTransfer = false,
            bool isViewCamera = false,
            bool isTerminal = false,
            bool isTcpTunneling = false}) =>
        MenuEntryButton<String>(
          childBuilder: (style) => Text(translate(title), style: style),
          proc: () => connect(context, _idController.id,
              loginMethod: 'request-approval',
              isFileTransfer: isFileTransfer,
              isViewCamera: isViewCamera,
              isTerminal: isTerminal,
              isTcpTunneling: isTcpTunneling),
          padding: EdgeInsets.symmetric(horizontal: kDesktopMenuPadding.left),
          dismissOnClicked: true,
        );

    return MenuEntrySubMenu<String>(
      text: translate('Request approval'),
      dismissParentOnCanceled: true,
      padding: EdgeInsets.symmetric(horizontal: kDesktopMenuPadding.left),
      arrowScale: MenuConfig.iconScale,
      entries: [
        action('Connect'),
        action('Transfer file', isFileTransfer: true),
        if (!isViewCameraMenuHidden()) action('View camera', isViewCamera: true),
        if (!isTerminalMenuHidden())
          action('${translate('Terminal')} (beta)', isTerminal: true),
        if (isDesktop && !isTcpTunnelingMenuHidden())
          action('TCP tunneling', isTcpTunneling: true),
      ],
    );
  }

  /// UI for the remote ID TextField.
  /// Search for a peer.
  Widget _buildRemoteIDTextField(BuildContext context,
      {bool compactOverview = false}) {
    final modern = ModernThemeExtension.of(context);
    final inputBox = Obx(() {
      final focused = _idInputFocused.value;
      final cfg = DesktopSkinController.instance.config.value;
      final isDark = cfg.isDarkSurface(Theme.of(context).brightness);
      final barBg = compactOverview
          ? cfg.glassFillStrong(isDark)
          : (modern.isDark ? modern.surfaceSubtle : modern.surface);
      return AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: compactOverview ? 48 : 50,
        padding: EdgeInsets.only(left: compactOverview ? 14 : 16, right: 6),
        decoration: BoxDecoration(
          color: barBg,
          borderRadius: BorderRadius.circular(compactOverview ? 13 : 12),
          border: Border.all(
            color: focused
                ? modern.accent
                : (compactOverview
                    ? cfg.glassBorder(isDark)
                    : modern.borderStrong),
            width: focused ? 1.5 : 1,
          ),
          boxShadow: focused
              ? [
                  BoxShadow(
                    color: modern.accent.withOpacity(0.16),
                    blurRadius: 12,
                    spreadRadius: 0,
                  ),
                ]
              : (modern.isDark && !cfg.isGlassActive
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black
                            .withOpacity(cfg.isGlassActive ? 0.08 : 0.05),
                        blurRadius: compactOverview ? 14 : 8,
                        offset: const Offset(0, 3),
                      ),
                    ]),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (compactOverview) ...[
              Icon(
                Icons.desktop_windows_rounded,
                size: 17,
                color: modern.accent,
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
                child: RawAutocomplete<Peer>(
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text == '') {
                        _autocompleteOpts = const Iterable<Peer>.empty();
                      } else if (_allPeersLoader.peers.isEmpty &&
                          !_allPeersLoader.isPeersLoaded) {
                        Peer emptyPeer = Peer(
                          id: '',
                          username: '',
                          hostname: '',
                          alias: '',
                          platform: '',
                          tags: [],
                          hash: '',
                          password: '',
                          forceAlwaysRelay: false,
                          rdpPort: '',
                          rdpUsername: '',
                          loginName: '',
                          device_group_name: '',
                          note: '',
                        );
                        _autocompleteOpts = [emptyPeer];
                      } else {
                        String textWithoutSpaces =
                            textEditingValue.text.replaceAll(" ", "");
                        if (int.tryParse(textWithoutSpaces) != null) {
                          textEditingValue = TextEditingValue(
                            text: textWithoutSpaces,
                            selection: textEditingValue.selection,
                          );
                        }
                        String textToFind = textEditingValue.text.toLowerCase();
                        _autocompleteOpts = _allPeersLoader.peers
                            .where((peer) =>
                                peer.id.toLowerCase().contains(textToFind) ||
                                peer.username
                                    .toLowerCase()
                                    .contains(textToFind) ||
                                peer.hostname
                                    .toLowerCase()
                                    .contains(textToFind) ||
                                peer.alias.toLowerCase().contains(textToFind))
                            .toList();
                        _allPeersLoader.queryOnlines(_autocompleteOpts);
                      }
                      return _autocompleteOpts;
                    },
                    focusNode: _idFocusNode,
                    textEditingController: _idEditingController,
                    fieldViewBuilder: (
                      BuildContext context,
                      TextEditingController fieldTextEditingController,
                      FocusNode fieldFocusNode,
                      VoidCallback onFieldSubmitted,
                    ) {
                      updateTextAndPreserveSelection(
                          fieldTextEditingController, _idController.text);
                      return Obx(() => TextField(
                            autocorrect: false,
                            enableSuggestions: false,
                            keyboardType: TextInputType.visiblePassword,
                            focusNode: fieldFocusNode,
                            style: ModernTypography.monoStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: modern.textPrimary,
                              letterSpacing: 0.4,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            cursorColor: modern.accent,
                            decoration: InputDecoration(
                              filled: false,
                              isDense: true,
                              counterText: '',
                              hintText: _idInputFocused.value
                                  ? null
                                  : translate('Enter Remote ID'),
                              hintStyle: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: modern.textTertiary,
                                letterSpacing: 0,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 10),
                            ),
                            controller: fieldTextEditingController,
                            inputFormatters: [IDTextInputFormatter()],
                            onChanged: (v) {
                              _idController.id = v;
                            },
                            onSubmitted: (_) {
                              onConnect();
                            },
                          ).workaroundFreezeLinuxMint());
                    },
                    onSelected: (option) {
                      setState(() {
                        _idController.id = option.id;
                        FocusScope.of(context).unfocus();
                      });
                    },
                    optionsViewBuilder: (BuildContext context,
                        AutocompleteOnSelected<Peer> onSelected,
                        Iterable<Peer> options) {
                      options = _autocompleteOpts;
                      double maxHeight = options.length * 50;
                      if (options.length == 1) {
                        maxHeight = 52;
                      } else if (options.length == 3) {
                        maxHeight = 146;
                      } else if (options.length == 4) {
                        maxHeight = 193;
                      }
                      maxHeight = maxHeight.clamp(0, 220);

                      return Align(
                        alignment: Alignment.topLeft,
                        child: Container(
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              color: modern.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: modern.borderStrong, width: 1),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withOpacity(modern.isDark ? 0.38 : 0.10),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Material(
                                  color: modern.surface,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxHeight: maxHeight,
                                      maxWidth: 420,
                                    ),
                                    child: _allPeersLoader.peers.isEmpty &&
                                            !_allPeersLoader.isPeersLoaded
                                        ? Container(
                                            height: 80,
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ))
                                        : Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4),
                                            child: ListView(
                                              children: options
                                                  .map((peer) =>
                                                      AutocompletePeerTile(
                                                          onSelect: () =>
                                                              onSelected(peer),
                                                          peer: peer))
                                                  .toList(),
                                            ),
                                          ),
                                  ),
                                ))),
                      );
                    },
                  )),
                  const SizedBox(width: 10),
                  Container(
                    height: 36.0,
                    decoration: BoxDecoration(
                      gradient: cfg.accentGradient(isDark),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        onConnect();
                      },
                      child: Text(
                        translate("Connect"),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    height: 36.0,
                    width: 36.0,
                    decoration: BoxDecoration(
                      color: modern.isDark
                          ? modern.surface
                          : modern.surfaceSubtle,
                      border: Border.all(color: modern.border),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: StatefulBuilder(
                        builder: (context, setState) {
                          var offset = const Offset(0, 0);
                          return Obx(() => InkWell(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: Center(
                                    child: _menuOpen.value
                                        ? Transform.rotate(
                                            angle: pi,
                                            child: Icon(
                                              Icons.tune_rounded,
                                              size: 16,
                                              color: modern.textPrimary,
                                            ),
                                          )
                                        : Icon(
                                            Icons.tune_rounded,
                                            size: 16,
                                            color: modern.textSecondary,
                                          ),
                                  ),
                                ),
                                onTapDown: (e) {
                                  offset = e.globalPosition;
                                },
                                onTap: () async {
                                  _menuOpen.value = true;
                                  final x = offset.dx;
                                  final y = offset.dy;
                                  await mod_menu
                                      .showMenu(
                                    context: context,
                                    position:
                                        RelativeRect.fromLTRB(x, y, x, y),
                                    items: [
                                      (
                                        'Transfer file',
                                        () => onConnect(isFileTransfer: true)
                                      ),
                                      if (!isViewCameraMenuHidden())
                                        (
                                          'View camera',
                                          () => onConnect(isViewCamera: true)
                                        ),
                                      if (!isTerminalMenuHidden())
                                        (
                                          '${translate('Terminal')} (beta)',
                                          () => onConnect(isTerminal: true)
                                        ),
                                      // `connect` routes this through the
                                      // desktop path only; the peer card gates
                                      // it the same way.
                                      if (isDesktop &&
                                          !isTcpTunnelingMenuHidden())
                                        (
                                          'TCP tunneling',
                                          () => onConnect(isTcpTunneling: true)
                                        ),
                                    ]
                                        .map<MenuEntryBase<String>>(
                                            (e) => MenuEntryButton<String>(
                                                  childBuilder:
                                                      (TextStyle? style) =>
                                                          Text(
                                                    translate(e.$1),
                                                    style: style,
                                                  ),
                                                  proc: () => e.$2(),
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal:
                                                          kDesktopMenuPadding
                                                              .left),
                                                  dismissOnClicked: true,
                                                ))
                                        .followedBy([
                                          MenuEntryDivider<String>(),
                                          _requestApprovalMenu(context),
                                        ])
                                        .map((e) => e.build(
                                            context,
                                            const MenuConfig(
                                                commonColor:
                                                    CustomPopupMenuTheme
                                                        .commonColor,
                                                height:
                                                    CustomPopupMenuTheme.height,
                                                dividerHeight:
                                                    CustomPopupMenuTheme
                                                        .dividerHeight)))
                                        .expand((i) => i)
                                        .toList(),
                                    elevation: 8,
                                  )
                                      .then((_) {
                                    _menuOpen.value = false;
                                  });
                                },
                              ));
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
    });
    if (compactOverview) {
      return inputBox;
    }
    final w = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        getConnectionPageTitle(context, false).marginOnly(bottom: 12),
        inputBox,
      ],
    );
    return Container(
        constraints: const BoxConstraints(maxWidth: 780), child: w);
  }
}
