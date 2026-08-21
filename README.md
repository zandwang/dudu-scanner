# 肚肚扫描仪

一个离线运行的 Flutter Android 家庭娱乐应用。首次打开时配置宝宝名称，随后可选择宝宝或家庭成员并播放预置扫描视频。

> 仅供家庭娱乐，不作医学诊断。

## 功能

- 首次启动配置宝宝名称，名称仅保存在本机。
- 支持修改宝宝名称，角色列表立即同步更新。
- 支持删除宝宝资料；确认后清除名称和所有自定义头像并回到首次设置页。
- 动态生成宝宝、爷爷、奶奶、姥姥、姥爷、爸爸和妈妈 7 个角色。
- 角色按宝宝、爸爸、妈妈、爷爷、奶奶、姥姥、姥爷排列；每个角色都可从系统相册设置、更换或恢复默认头像。
- 宝宝角色播放 `bugs-found.mp4`，成人角色播放 `all-clear.mp4`。
- 宝宝扫描页右下角连续点击 5 次后，切换为 `all-clear.mp4` 复检影像。
- 隐藏区域每次有效点击会提供轻微震动与低调波纹，第 5 次使用更明显的触觉反馈。
- 配置和选角使用竖屏，扫描页自动切换为横屏沉浸式播放，返回后恢复竖屏。
- 视频支持自动播放、暂停、继续、完成后重播以及失败重试。
- 名称和角色照片只保存在 App 私有目录；无需网络，不申请摄像头、定位或宽泛的外部存储权限。
- Android 图标使用与扫描主题一致的青绿/珊瑚色设计，第三方图形来源见 `THIRD_PARTY_NOTICES.md`。

## 项目结构

```text
lib/
  data/       宝宝名称与角色头像本机存储
  domain/     家庭成员和视频映射规则
  screens/    名称配置、角色选择和扫描页面
  theme/      应用主题
  services/   系统照片选择
  widgets/    视频播放器
assets/icon/
  app_icon.svg
assets/videos/
  bugs-found.mp4
  all-clear.mp4
test/
  family_member_test.dart
  widget_test.dart
```

详细产品需求见 [`docs/requirements.md`](docs/requirements.md)，第三方素材与视频说明见
[`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。

## 环境要求

- Flutter 3.44.5 或兼容的稳定版本
- Dart 3.12.2 或兼容版本
- Android SDK 及可用模拟器或 Android 设备
- Java 17

安装 Android SDK 后执行：

```bash
flutter doctor -v
flutter pub get
```

若 Android SDK 位于自定义目录：

```bash
flutter config --android-sdk /path/to/android-sdk
```

## 开发与验证

格式化、静态分析和测试：

```bash
dart format lib test
flutter analyze
flutter test
```

连接 Android 设备或启动模拟器后运行：

```bash
flutter devices
flutter run
```

构建 debug APK：

```bash
flutter build apk --debug
```

默认产物路径：

```text
build/app/outputs/flutter-apk/app-debug.apk
```

## 当前验证状态

- `flutter analyze`：通过，无问题。
- `flutter test`：15 项全部通过。
- 两个 MP4 均可被 macOS Quick Look 解码并生成 480 x 270 缩略图。
- Android debug APK：构建成功，位于 `build/app/outputs/flutter-apk/app-debug.apk`。
- APK 已验证包名、应用名及 SDK 版本；debug 包包含调试运行时，不代表最终 release 包大小。
- 已在 Android 16/API 36 ARM64 模拟器验证首次配置、角色选择和成人视频播放。
- 扫描页会切换为横屏沉浸式播放并占满屏幕高度，退出后恢复竖屏。
- 名称修改、应用重启后的名称持久化，以及宝宝角色第 5 次隐藏点击复检均已通过模拟器验收。
- 最新版本已在小米真机完成核心流程、资料删除、自定义头像和新图标验证。

Command-line Tools 23 已取消旧的 `--licenses` 参数；部分 Flutter 版本可能显示许可证状态未知，但这不影响已验证的构建与运行流程。

## 素材声明

`assets/videos/bugs-found.mp4` 和 `assets/videos/all-clear.mp4` 来源于网络，仅用于本项目的家庭娱乐演示。由于暂未找到可核实的原始作者及授权信息，视频不包含在本项目的 MIT 开源授权范围内。如相关素材侵犯了您的合法权益，请通过 GitHub Issue 联系，确认后将及时删除或替换。

应用图标使用的第三方图形及其授权信息见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。

## 开源许可

项目代码及项目原创内容采用 [MIT License](LICENSE) 开源。该许可不涵盖两个网络视频，也不改变第三方素材原有的许可和权利归属。
