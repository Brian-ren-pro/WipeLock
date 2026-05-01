# WipeLock

<p align="center">
  <img src="Assets/WipeLockIcon.png" alt="WipeLock logo" width="144">
</p>

WipeLock 是一个用于清洁 Mac 屏幕和键盘的极简工具。启动清洁模式后，屏幕会变黑，键盘输入会被临时拦截；清洁完成后，用触控板或鼠标长按中央圆环约 3 秒即可解锁。

WipeLock 不联网、不上传数据、不记录按键内容。

## 为什么做这个工具

Mac 很容易留下指纹、灰尘和水印，但擦拭它并不总是顺手。

- 直接擦屏幕时，手指和布料常常会误触触控板、键盘、媒体键或快捷键。
- 打开文档、聊天窗口或浏览器时清洁键盘，可能会意外输入、发送内容或触发快捷操作。
- 为了清洁而关机也不总是理想：有些 Mac 合盖、开盖、接电、按键或触控板动作会唤醒或启动，清洁过程仍可能被打断。
- 用锁屏代替清洁模式也不够干净，键盘和触控板仍可能触发系统界面。

WipeLock 的目标很简单：给 Mac 一个专门的清洁状态。屏幕尽量安静，键盘暂时锁住，只保留触控板和鼠标用来退出。

## 安装

1. 下载 `WipeLock.dmg`。
2. 打开 DMG。
3. 将 `WipeLock.app` 拖入“应用程序”。
4. 启动 WipeLock。

当前测试版尚未经过 Apple Developer ID 公证。首次打开时，macOS 可能提示无法验证开发者。可以右键点击 `WipeLock.app`，选择“打开”，再确认一次。

## 首次授权

WipeLock 需要“辅助功能”权限，才能在清洁模式中拦截键盘输入。

1. 打开 WipeLock。
2. 点击底部“辅助功能未授权，点击前往系统设置”。
3. 在“系统设置 > 隐私与安全性 > 辅助功能”中允许 WipeLock。
4. 回到 WipeLock。

授权后，WipeLock 会自动刷新状态；如果 macOS 没有立刻把权限返回给当前进程，WipeLock 会自动重启一次来读取新授权。

如果你安装了新的测试版后仍看到未授权提示，请在辅助功能列表中移除旧的 WipeLock 条目，再重新添加当前版本。

## 使用方法

1. 打开 WipeLock。
2. 点击中央圆环里的“开始”。
3. 屏幕进入黑色清洁层，键盘输入被拦截。
4. 清洁完成后，长按屏幕中央的白色圆环约 3 秒。
5. 圆环变绿后，WipeLock 会退出清洁模式并恢复正常屏幕。

清洁模式中，触控板和鼠标仍然可用；设计上唯一的解锁方式是长按中央圆环。

如果只是关闭了 WipeLock 主窗口，App 仍会留在 Dock 中；再次点击 Dock 图标即可重新打开主窗口。

## 工作机制

- 屏幕保护：WipeLock 创建一个全屏黑色覆盖层，降低清洁时的视觉干扰。
- 键盘锁定：WipeLock 使用 macOS Quartz event tap 拦截键盘事件。
- 指针保留：鼠标和触控板事件不会被拦截，用于移动指针和长按解锁圆环。
- 解锁确认：长按圆环约 3 秒才会退出，避免擦拭时误触解锁。
- 权限识别：开发构建使用稳定的本地签名身份，减少每次重新构建后辅助功能授权失效的问题。

## 安全保护

WipeLock 不能承诺“绝对安全”。如果 macOS、硬件或其他系统组件本身卡死，任何普通 App 都无法保证一定能恢复。但 WipeLock 目前有几层冗余：

- 不拦截触控板和鼠标，始终保留圆环解锁路径。
- 清洁模式有 120 秒自动退出超时。
- 如果 WipeLock 进程退出或崩溃，键盘拦截会随进程结束而释放。
- 可以在“系统设置 > 隐私与安全性 > 辅助功能”中随时关闭 WipeLock 权限。

如果遇到系统级卡死，请使用 macOS 自身的强制退出、锁屏、电源键或重启流程。

## 隐私

WipeLock 只判断键盘事件类型是否需要拦截，不读取、不保存、不上传按键内容。应用不需要网络连接。

## 开发与构建

运行核心测试：

```bash
swift run WipeLockCoreHarness
```

构建 App 和 DMG：

```bash
scripts/ensure-local-codesign-identity.sh
scripts/build-dmg.sh
```

生成文件：

- `build/WipeLock.app`
- `build/WipeLock.dmg`

如果有 Developer ID 证书，可以用正式证书构建：

```bash
CODESIGN_IDENTITY="Developer ID Application: Your Name" scripts/build-dmg.sh
```

## 发布状态

当前版本可以作为 GitHub 测试版发布，建议标注为 `v0.1.0-beta`。正式面向大众发布前，建议完成 Apple Developer ID 签名和公证，否则用户首次打开会遇到更明显的 macOS 安全提示。
