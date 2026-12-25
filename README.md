# 倒计日（super_countdown）

一个面向 Android 的简洁倒计日应用：管理多个倒计时事件，支持常驻悬浮窗与桌面小组件，并在启动时通过 Magisk 兼容的 `su` 申请 root 权限。

## 主要功能

- **事件管理**：添加多个事件、删除（二次确认）、一键「重置」（把开始时间设为当前时间，保持原倒计时长不变）
- **灵活的添加方式**：可指定事件名称、开始时间（默认当前时间，可选过去或未来）与倒计时长（天 / 小时 / 分，使用滚轮选择器），并实时预览结束时间
- **主界面展示**：剩余天数、开始时间、倒计时长、目标时间与剩余时分；30 秒刷新一次，切回前台立即刷新，低资源占用
- **本地持久化**：事件与设置保存在应用 SharedPreferences 中，重启后自动恢复
- **设置页面**（右上角齿轮）：
  - 悬浮窗开关、出现时间（剩余 ≤ N 天开始显示）、初始 / 最高不透明度（随剩余天数线性变化）
  - 悬浮窗位置（水平 / 垂直对齐、水平 / 垂直偏移）与样式（配色、字号、内边距、圆角、粗体）
  - 进入设置即以示例文字实时预览悬浮窗效果，退出后恢复真实倒计时
- **常驻悬浮窗**：半透明、点击穿透、不随界面切换消失，逐行展示「名称 · 剩 N 天」
- **桌面小组件**：固定样式，显示最近最多 3 条未到期事件，点击打开应用，每 30 分钟系统自动刷新，事件变化时即时刷新
- **开机自启**：`directBootAware` 接收 `LOCKED_BOOT_COMPLETED`，开机后自动拉起悬浮窗服务，无需解锁或打开应用

## 环境与构建

开发环境：Flutter 3.38.7 / Dart 3.10.7，Android SDK（`D:\flutter\SDK`），Gradle 8.14。

```bash
# 离线获取依赖（使用本机 Pub 缓存）
flutter pub get --offline

# 分析 & 测试
flutter analyze --no-pub
flutter test --no-pub

# 构建 Debug APK（避免联网检查 Pub）
flutter build apk --debug --no-pub

# 安装到真机
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

> 当前 `android/gradle.properties` 配置了本机 `127.0.0.1:12231` 的 SOCKS5 代理以便 Gradle 下载依赖；若关闭代理导致构建失败，删除 `-DsocksProxyHost=127.0.0.1 -DsocksProxyPort=12231` 两个参数即可。

## 使用说明

1. 点右下角 `+`：输入名称，选择开始时间与倒计时长（滚轮），确认添加。
2. 事件卡片上的「重置」按原时长从当前时间重新开始；「删除」需确认。
3. 右上角设置中调整悬浮窗，进入设置即会显示示例文字预览。
4. 长按桌面空白处添加「倒计日」小组件。

## Root 与悬浮窗机制

- 应用启动时后台执行 `su -c id`，向 Magisk（及兼容的 APatch / KernelSU）申请 root；无 root 时应用其余功能照常可用。
- 通过 root 授予 `SYSTEM_ALERT_WINDOW`、`POST_NOTIFICATIONS` 权限，并将应用加入 Doze 白名单与 active standby bucket。
- 悬浮窗由应用前台服务 `OverlayService` 绘制（`TYPE_APPLICATION_OVERLAY` + `FLAG_NOT_TOUCHABLE | FLAG_SHOW_WHEN_LOCKED`）。Android 8+ 要求前台服务显示通知，本应用使用透明小图标与紧凑单行标题以最小化打扰；部分 ROM 仍可能显示系统自带的「正在显示在其他应用上层」提示。
- Android 对 `FLAG_NOT_TOUCHABLE` 窗口强制最高 0.8 的窗口 alpha，应用已做补偿，使不透明度在 0.05–0.8 区间按设置线性呈现。
- 开机自启由 `BootReceiver` 监听 `LOCKED_BOOT_COMPLETED`（直接启动阶段）实现，无需 root 脚本；服务在解锁瞬间通过 `ACTION_USER_UNLOCKED` 刷新事件数据。

## 主要代码结构

| 路径 | 说明 |
|---|---|
| `lib/main.dart` | 应用入口、主页列表与事件增删改 |
| `lib/models/countdown_event.dart` | 事件模型（开始时间 + 时长、重置、JSON，兼容旧版 `targetAt` 数据） |
| `lib/models/overlay_settings.dart` | 悬浮窗配置模型 |
| `lib/services/event_storage.dart` / `settings_storage.dart` | 事件与设置持久化 |
| `lib/services/root_request.dart` / `root_overlay.dart` | root 申请、悬浮窗服务控制与预览桥接 |
| `lib/services/widget_bridge.dart` | 小组件刷新 MethodChannel |
| `lib/widgets/add_event_dialog.dart` | 添加事件对话框与时长滚轮 |
| `lib/widgets/settings_page.dart` | 设置页面与实时预览 |
| `android/.../OverlayService.kt` | 悬浮窗前台服务（渲染、位置与样式、透明度计算） |
| `android/.../BootReceiver.kt` | 开机自启接收器 |
| `android/.../CountdownWidgetProvider.kt` | 桌面小组件 |

## 许可

仅用于个人学习与使用。
