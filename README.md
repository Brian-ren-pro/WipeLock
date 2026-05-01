# WipeLock

WipeLock 是一个用于清洁 Mac 屏幕和键盘的极简工具。它会在清洁模式中让屏幕保持黑色、拦截键盘输入，并且只允许通过长按中央圆环五秒来解锁。

## 当前状态

这是一个早期可下载版本，可以生成原生 `WipeLock.app` 和 `WipeLock.dmg`。构建脚本会对 app 签名，方便 macOS 正确识别辅助功能授权；当前版本还没有 Apple Developer ID 签名和公证。

WipeLock 包含：

- 极简中文主界面。
- 菜单栏快捷入口。
- 主显示器全屏黑色清洁层。
- 中央白色细线解锁圆环。
- 五秒长按进度反馈。
- 完成后圆环变绿并退出清洁模式。
- 通过 Quartz event tap 拦截键盘输入。
- 进入清洁模式前检查辅助功能权限。
- 开发版本 120 秒安全超时。

## 环境要求

- macOS
- Apple Command Line Tools 中的 Swift Package Manager
- 测试键盘拦截时需要授予辅助功能权限

WipeLock 不联网，不上传数据，不记录按键内容。

## 验证核心逻辑

```bash
swift run WipeLockCoreHarness
```

预期：全部核心 harness 测试通过。

## 构建

```bash
swift build
```

预期：构建通过且没有错误。

## 构建 App 和 DMG

```bash
scripts/build-dmg.sh
```

预期生成：

- `build/WipeLock.app`
- `build/WipeLock.dmg`

如果本机有 Developer ID 或其他代码签名证书，可以这样构建：

```bash
CODESIGN_IDENTITY="Developer ID Application: Your Name" scripts/build-dmg.sh
```

开发机可以先创建一个稳定的本地签名身份：

```bash
scripts/ensure-local-codesign-identity.sh
scripts/build-dmg.sh
```

如果找到 `WipeLock Local Code Signing`，构建脚本会默认使用它。这样每次重新构建后签名身份保持稳定，辅助功能权限不会因为二进制 hash 改变而失效。

如果没有任何证书，脚本会退回本地 ad-hoc 签名。ad-hoc 签名只适合临时测试，每次重新构建都可能需要重新授予辅助功能权限。

## 开发运行

```bash
swift run WipeLockPrototype
```

App 会打开 WipeLock 主窗口，并保留菜单栏快捷入口。点击中心圆环进入清洁模式。

如果缺少辅助功能权限，WipeLock 只显示自己的中文提示，不再触发重复的 macOS 原生授权提醒。授权后回到 WipeLock，界面会自动刷新权限状态；如果 macOS 仍没有把新权限返回给当前进程，WipeLock 会自动重启一次来读取新授权。

如果反复构建开发版本后系统设置里显示已授权、App 内仍显示未授权，请在辅助功能列表中移除旧的 WipeLock 条目，再重新添加最新构建的 `WipeLock.app`。

## 键盘拦截诊断

WipeLock 只输出聚合诊断，不记录按键内容：

```text
WipeLock: keyboard interceptor started
WipeLock: keyboard interceptor stopped; suppressed keyboard events: N
```

如果清洁模式中按过键盘且退出后 `N` 大于 0，说明键盘事件已被拦截。

## 安全

开发版本有 120 秒自动退出。如果解锁交互异常，等待超时即可退出。

正常使用时不要依赖键盘快捷键解锁；唯一设计解锁方式是长按中央圆环。

## 未公证版本提示

早期 GitHub 版本尚未公证。macOS 首次启动时可能提示“无法验证开发者”。请右键点击 `WipeLock.app`，选择“打开”，然后确认。

## Release 文案

GitHub Release 草稿在 `docs/github-release-notes-v0.1.0.md`。
