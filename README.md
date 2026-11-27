# 假期星球 · OffDay

用杂志般的节日卡片，看看今天正在庆祝什么、下一个节日还有多久。

> A Flutter holiday magazine with localized holiday cards and live countdowns.

## 功能

- 全屏节日卡片，可左右滑动浏览。
- 实时倒计时，显示即将到来、正在进行或已经过去。
- 支持中文、英文界面，并适配浅色和深色主题。
- Flutter 跨平台工程：包含 Android、iOS、Web、Windows、macOS 和 Linux 配置。

## 运行

需要 Flutter SDK；项目约束 Dart SDK `^3.8.1`。

```bash
flutter pub get
flutter run
```

例如：

```bash
flutter run -d chrome
flutter run -d windows
```

运行测试：

```bash
flutter test
```

## 项目结构

- `lib/views/`：页面与界面组件
- `lib/providers/`：节日、页面和主题状态
- `lib/l10n/`：中文、英文界面文案
- `assets/images/`：应用图片资源

## 参与改进

欢迎提交 Issue 或 Pull Request。新增节日内容或界面语言时，请同时检查不同屏幕尺寸下的文字和卡片布局。

## 许可与图片

提交前请确认新增代码、文案和图片具备合适的使用授权。仓库尚未声明项目许可证；在添加 LICENSE 文件前，请不要默认认为代码可自由再分发。
