# RustDesk 桌面端（Windows / macOS）现代 UI 改造与打包说明

基于 `rustdesk/rustdesk` 稳定版 **v1.5.5**（commit `c8fcee54fa301850cbe22190e0c2dc38ba4f67bf`），仅改造 **Windows / macOS 桌面端 Flutter 表现层**，零改动 Rust 底层通信/编解码逻辑与 Android / iOS 手机端界面，协议与官方客户端 100% 互通。

## 一、UI 改造清单

1. **统一桌面端设计系统**（[modern_theme.dart](flutter/lib/desktop/theme/modern_theme.dart)）
   - 落地浅色（Apple 极简风：`#FFFFFF` 画布 / `#F6F7FB` 侧栏 / `#4F46E5` Indigo 主色）与深色（Linear 风格：`#0D0F14` 画布 / `#181C26` 卡片 / `#6366F1` 主色）双色板。
   - Windows 端使用 `Segoe UI` / `微软雅黑 UI` + `Cascadia Mono` 等宽数字；macOS 端使用 `PingFang SC` + `SF Mono` 等宽数字。
2. **全局桌面主题接入**（[common.dart](flutter/lib/common.dart)）
   - 通过 `isDesktop` 守卫隔离，仅对桌面端生效，手机端保持原样。
   - 统一输入框、主次按钮、开关、单选/复选框、弹窗与弹出菜单的圆角与细描边。
   - 完整保留 `.github/patches/apply_flutter_3.44_source_patches.sh` 所需全部补丁锚点。
3. **一体化顶部标签栏与窗口控制条**（[tabbar_widget.dart](flutter/lib/desktop/widgets/tabbar_widget.dart)、[desktop_tab_page.dart](flutter/lib/desktop/pages/desktop_tab_page.dart)）
   - 保留 `kDesktopRemoteTabBarHeight` 不变（保障 macOS 红黄绿交通灯垂直居中）。
   - Windows 端保留右上角最小化/最大化/关闭按钮（关闭按钮悬停 `#E81123`）。
   - 主窗口标签栏改为圆角胶囊标签，常驻显示「首页」标签；右上角新增 **浅色/深色一键切换按钮** 与现代设置图标。
4. **主界面左侧栏与连接输入栏**（[desktop_home_page.dart](flutter/lib/desktop/pages/desktop_home_page.dart)、[connection_page.dart](flutter/lib/desktop/pages/connection_page.dart)、[connection_page_title.dart](flutter/lib/common/widgets/connection_page_title.dart)）
   - 左侧栏改为 `248px` 淡灰/深色边栏，合并「本机桌面」信息卡片（大号等宽 ID + 一键复制、一次性密码默认隐藏并支持眼睛显隐切换/刷新/修改）。
   - 底部固定 `OnlineStatusWidget(compact: true)` 圆角状态胶囊（翡翠绿就绪 / 琥珀连接中 / 珊瑚红未就绪）。
   - 右侧主画布改为一体式宽条连接输入框（聚焦 Indigo 边框与微光投影 + 内嵌「连接」主按钮与连接方式菜单按钮）。
5. **设备分类标签条与设备卡片网格**（[peer_tab_page.dart](flutter/lib/common/widgets/peer_tab_page.dart)、[peers_view.dart](flutter/lib/common/widgets/peers_view.dart)、[peer_card.dart](flutter/lib/common/widgets/peer_card.dart)）
   - 全部通过 `isDesktop` 隔离，不影响手机端。
   - 分类标签栏升级为清晰文字标签（浅色下划线 / 深色分段轨道胶囊），保留拖拽排序与右键显隐菜单。
   - 设备卡片去除高饱和随机背景色，升级为柔和预览画布 + 悬停 Indigo 描边与快捷「连接」胶囊按钮 + 实心/空心在线圆点 + 等宽 ID。
6. **远程会话悬浮毛玻璃胶囊工具条**（[remote_toolbar.dart](flutter/lib/desktop/widgets/remote_toolbar.dart)）
   - 使用 `BackdropFilter` 高斯模糊与 `999px` 胶囊圆角重构悬浮工具条，保留多边缘停靠、拖拽吸附、自动隐藏与全部控制功能。
   - 功能图标自动适配浅/深色，断开按钮前添加极细分隔线并保留珊瑚红突出态。
7. **桌面设置页分组卡片**（[desktop_setting_page.dart](flutter/lib/desktop/pages/desktop_setting_page.dart)）
   - 左侧 `224px` 导航栏新增轻量分类搜索框与柔和 Indigo 胶囊选中态。
   - 右侧内容区统一升级为 `14px` 圆角分组卡片（最大宽度 `640px`），网络页标题栏新增实时连接状态徽章。

## 二、通过 GitHub Actions 云端一键打包 Windows + macOS

仓库已内置精简工作流 [`.github/workflows/build-desktop-ui.yml`](.github/workflows/build-desktop-ui.yml)，剥离了官方签名密钥步骤，可直接产出未签名安装包：

1. 在 GitHub 上将 `rustdesk/rustdesk` Fork 到你的账号（例如 `lusd2904/rustdesk`）。
2. 将本地 `modern-desktop-ui` 分支推送到你的 Fork：
   ```bash
   git remote add myfork https://github.com/<你的用户名>/rustdesk.git
   git push -u myfork modern-desktop-ui
   ```
3. 打开你的 Fork 仓库 → **Actions** → 选择 **Build Desktop UI (Windows & macOS)** → **Run workflow**：
   - 默认勾选 `build_windows_x64` 与 `build_macos_arm64`（可选开启 Intel Mac / ARM64 Windows）。
   - 若勾选 `create_release`（或推送 `v1.5.5-ui` Tag），构建完成后会自动把 `.exe` 与 `.dmg` 汇总发布到 Release 页面。
4. 构建完成后，在运行记录底部的 **Artifacts** 中下载：
   - `rustdesk-windows-x86_64-exe` → `rustdesk-1.5.5-ui-x86_64.exe`
   - `rustdesk-macos-aarch64-dmg` → `rustdesk-1.5.5-ui-aarch64.dmg`

## 三、macOS 未签名安装包首次打开

由于 Fork 编译的 `.dmg` 未使用苹果开发者证书签名/公证，将 `RustDesk.app` 拖入「应用程序」后，若提示「已损坏或无法验证开发者」，在终端执行一次即可：

```bash
xattr -cr /Applications/RustDesk.app
```

Windows 端如弹出 SmartScreen 提示，点击「更多信息」→「仍要运行」即可。

## 四、可选：内置私有 ID / 中继服务器与 Key

若希望打包出来的客户端安装后自动填入私有服务器，只需在你的 Fork 中配置对应的构建环境变量或修改 `libs/hbb_common/src/config.rs` 中的默认配置（本次改造严格保持 Rust 底层零改动，如需定制可按需单独提交分支）。

## 五、开源协议提示

RustDesk 遵循 AGPL-3.0 协议。个人自用修改无需额外操作；若公开发布魔改安装包，请同时公开修改后的源代码并遵守相应协议条款。
