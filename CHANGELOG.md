# Changelog

All notable changes to **BMVP Marker** are documented in this file. Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).  
所有对 **BMVP Marker** 的重要变更均记录在本文件中，格式遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.0.0/) 规范。

## [Unreleased]

## [v0.1.6] - 2026-12-02

### Fixed / 修复
- **EN**: Fixed blank white desktop shortcut icons after installation caused by relative `+4` jumps crossing the multi-instruction `SetLnkAppUserModelId` macro in `src-tauri/windows/hooks.nsi`; switched to `LogicLib` `${If} ${FileExists}`, deployed a versioned standalone `app-icon-${VERSION}.ico` for shortcuts and registry `DisplayIcon`, and triggered `SHChangeNotify` on install/uninstall to flush Windows Shell icon caches.
- **中文**：修复 `src-tauri/windows/hooks.nsi` 中 `IfFileExists ... 0 +4` 相对跳转越过 `SetLnkAppUserModelId` 多指令宏导致的安装后桌面快捷方式白图标问题；改用 `LogicLib` 的 `${If} ${FileExists}` 条件判断，释放独立版本化图标 `app-icon-${VERSION}.ico` 并更新桌面/开始菜单快捷方式及注册表 `DisplayIcon`，安装与卸载后调用 `SHChangeNotify` 刷新 Windows Shell 图标缓存。

### Docs / 文档
- **EN**: Added bilingual release changelog [CHANGELOG.md](./CHANGELOG.md), made English [README.md](./README.md) the default repository landing page, and moved the Chinese documentation to [README.zh-CN.md](./README.zh-CN.md).
- **中文**：新增中英双语更新日志 [CHANGELOG.md](./CHANGELOG.md)，将默认首页 [README.md](./README.md) 设为英文版并将中文说明迁移至 [README.zh-CN.md](./README.zh-CN.md)。

## [v0.1.5] - 2026-12-01

### Changed / 变更
- **EN**: Redesigned a minimalist app icon featuring a 45° crisp white marker and coral-orange highlight stroke on a deep charcoal-navy tile (removing noisy decorative layers), updating `src-tauri/icons/icon.svg`, `public/favicon.svg`, PNG assets, and the 7-layer hybrid `icon.ico`.
- **中文**：重新设计极简「45° 纯白马克笔 + 珊瑚橙红高亮笔迹」应用图标（移除繁杂装饰元素），同步更新 `src-tauri/icons/icon.svg`、`public/favicon.svg` 与 7 层混合编码 `icon.ico`。

## [v0.1.4] - 2026-12-01

### Fixed / 修复
- **EN**: Removed `DWMNCRP_DISABLED` from the transparent toolbar window to eliminate the black rectangular artifact when opening Settings; increased toolbar outer (`rounded-xl`) and inner button (`rounded-lg`) corner radii.
- **中文**：移除悬浮工具条透明窗口的 `DWMNCRP_DISABLED` 设置，解决打开设置中心时工具条外圈出现矩形黑框的问题；增大工具条外框圆角（`rounded-xl`）与按钮圆角（`rounded-lg`）。
- **EN**: Upgraded `icon.ico` to Microsoft's standard hybrid format (uncompressed 32-bit BGRA DIB for `16–128px`, PNG for `256px`), configured NSIS `installerIcon` / `uninstallerIcon` / `installerHooks`, and added icon dependency tracking in `src-tauri/build.rs`.
- **中文**：将 `icon.ico` 升级为微软标准混合编码（`16–128px` 未压缩 32-bit BGRA DIB + `256px` PNG），补齐 NSIS `installerIcon` / `uninstallerIcon` / `installerHooks` 与 `build.rs` 图标依赖监听。

## [v0.1.3] - 2026-12-01

### Added / 新增
- **EN**: Added a global Light / Dark theme toggle in Settings header, syncing the floating toolbar, Settings UI, native Win32 titlebar (`DWMWA_USE_IMMERSIVE_DARK_MODE`), and persistent config.
- **中文**：设置中心右上角新增「白天 / 黑夜」全局主题一键切换按钮（同步悬浮工具条、设置页全组件及 Windows 原生标题栏深浅色，并持久化到本地配置）。

### Improved / 优化
- **EN**: Removed toolbar outer shadow halo and backdrop blur, tightened transparent HWND margins, and adopted 100% opaque high-contrast surfaces with sharp 1px borders.
- **中文**：移除悬浮工具条外圈扩散阴影与模糊，收紧透明窗口边距并改用 100% 不透明实底 + 高对比 1px 实线描边。

## [v0.1.2] - 2026-12-01

### Changed / 变更
- **EN**: Redesigned crisp multi-resolution high-DPI app icons (`16–256px` ICO, PNG, and SVG) wired into windows, system tray, and frontend favicon.
- **中文**：重绘多分辨率高 DPI 应用图标（16–256px ICO、PNG 与 SVG），并同步接入窗口、托盘与前端 favicon。

## [v0.1.1] - 2026-12-01

### Changed / 变更
- **EN**: Unified all package, config, and documentation identifiers from `bmvp-maker` to `bmvp-marker`; added `README.md`, `LICENSE` (MIT), and `AGENTS.md`.
- **中文**：统一项目内所有包名、配置与文档标识从 `bmvp-maker` 规范为 `bmvp-marker`；新增 `README.md`、`LICENSE`（MIT）与 `AGENTS.md`。

## [v0.1.0] - 2026-12-01

### Added / 新增
- **EN**: Initial complete M1–M4 release of BMVP Marker:
  - **M1**: Direct2D/D3D11 fullscreen transparent annotation overlay (pen, highlighter, line, arrow, rect, ellipse, object eraser, `Shift` constraints, undo/redo, and genuine click-through).
  - **M2**: Single-window 60fps DXGI GPU sub-pixel zoom (local lens / fullscreen smooth zoom / freeze / cursor & box-selected spotlight).
  - **M3**: Bandicam-style region frame, single-window binding, opaque live composite output window (`DXGI_SWAP_EFFECT_FLIP_DISCARD`), and one-click annotated screenshot (`CF_DIB` + WIC PNG).
  - **M4**: Persistent JSON configuration, Windows startup toggle, 14 customizable global hotkeys with conflict detection, and GitHub Actions CI/Release workflows.
- **中文**：BMVP Marker M1–M4 首个完整发行版：
  - **M1**：Direct2D/D3D11 全屏透明标注叠加层（画笔、荧光笔、直线、箭头、矩形、椭圆、橡皮擦、Shift 约束、撤销/重做与真鼠标穿透）。
  - **M2**：DXGI Desktop Duplication 60fps 单窗丝滑缩放（局部放大镜 / 全屏平滑缩放 / 画面定格 / 聚光灯聚焦与框选）。
  - **M3**：Bandicam 区域画框与单应用窗口绑定直播共享输出窗、一键带标注截图（同步剪贴板与图片目录）。
  - **M4**：JSON 本地配置持久化、Windows 开机自启、14 项全局快捷键自定义及冲突检测、GitHub Actions CI/Release 自动构建工作流。
