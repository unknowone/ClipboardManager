# ClipboardManager - macOS 剪贴板历史管理器

<p align="center">
  <img src="https://img.shields.io/badge/Platform-macOS%2013+-blue" />
  <img src="https://img.shields.io/badge/Swift-5.9-orange" />
  <img src="https://img.shields.io/badge/License-MIT-green" />
</p>

一个轻量级的 macOS 剪贴板历史管理工具,支持实时监听、快捷键唤起、一键粘贴。

<p align="center">
  <img src="https://via.placeholder.com/800x500/1a1a1a/ffffff?text=ClipboardManager+Screenshot" alt="Screenshot" />
</p>

## ✨ 功能特性

- ✅ **实时监听** - 自动记录所有复制操作
- ⌨️ **全局快捷键** - `⌘ + ⇧ + V` 快速唤起历史列表
- 🔍 **智能搜索** - 快速过滤历史记录
- 📋 **一键粘贴** - 点击即自动粘贴到当前应用
- 🎯 **右键菜单** - 单独复制或删除某条记录
- 🗑️ **自动清理** - 可配置保留天数和最大条数
- 💾 **持久化存储** - 历史记录本地保存
- 🎨 **原生界面** - SwiftUI 原生 macOS 设计

## 🚀 快速开始

### 方式 1: 源码编译 (推荐)

```bash
# 1. 克隆仓库
git clone https://github.com/你的用户名/ClipboardManager.git
cd ClipboardManager

# 2. 使用 Swift Package Manager 编译
swift build -c release

# 3. 运行应用
.build/release/ClipboardManager

# 或者使用 Xcode
xed .
# 然后在 Xcode 中点击 Run (⌘+R)
```

### 方式 2: 打包为独立 App

```bash
# 编译并打包
./build-app.sh

# 应用会生成在 ./build/ClipboardManager.app
# 双击运行或拖到 Applications 文件夹
```

### 首次运行

**重要**: 应用需要「辅助功能」权限才能使用全局快捷键和自动粘贴功能。

1. 运行应用后,系统会弹出权限请求
2. 或手动授予: **系统设置** → **隐私与安全性** → **辅助功能** → 勾选 `ClipboardManager`

## 📖 使用方法

### 基本操作

1. **复制内容** - 正常使用 `⌘+C` 复制,应用会自动记录
2. **查看历史** - 按 `⌘+⇧+V` 或点击菜单栏图标
3. **粘贴记录** - 在历史列表中点击任意条目
4. **搜索过滤** - 在顶部搜索框输入关键词

### 快捷键

| 快捷键 | 功能 |
|--------|------|
| `⌘ + ⇧ + V` | 唤起/隐藏历史列表 |
| `⌘ + C` | 复制 (系统原生,会自动记录) |
| `⌘ + V` | 粘贴 (系统原生) |
| `Esc` | 关闭历史列表 |

### 右键菜单

在历史列表中右键点击任意条目:
- **复制** - 仅复制到剪贴板,不自动粘贴
- **删除** - 从历史中移除该条目

## ⚙️ 配置选项

通过 Terminal 修改配置 (需重启应用):

```bash
# 设置最大历史条数 (默认 50)
defaults write com.yourcompany.ClipboardManager maxHistoryCount -int 100

# 设置保留天数 (默认 7 天)
defaults write com.yourcompany.ClipboardManager retentionDays -int 30

# 查看当前配置
defaults read com.yourcompany.ClipboardManager
```

## 🛠️ 技术实现

### 架构

```
ClipboardManager/
├── Package.swift                    # Swift Package 配置
├── Sources/
│   ├── ClipboardManagerApp.swift   # 应用入口 + 菜单栏管理
│   ├── ClipboardMonitor.swift      # 剪贴板监听 + 历史管理
│   ├── ClipboardItem.swift         # 数据模型
│   └── HistoryView.swift           # SwiftUI 界面
└── README.md
```

### 核心技术

- **剪贴板监听**: `NSPasteboard.changeCount` 轮询检测 (0.5s 间隔)
- **全局快捷键**: `NSEvent.addGlobalMonitorForEvents` 监听键盘事件
- **自动粘贴**: `CGEvent` 模拟系统级 `⌘+V` 按键
- **数据持久化**: `UserDefaults` 存储 JSON 编码历史
- **界面**: SwiftUI + `NSPopover` + `NSStatusBar`

### 系统要求

- macOS 13.0 (Ventura) 或更高版本
- Swift 5.9+
- Xcode 15+ (如果使用 Xcode 编译)

## 🔒 隐私与安全

- ✅ **本地存储** - 所有数据保存在本地 `UserDefaults`
- ✅ **无网络请求** - 不上传任何用户数据
- ✅ **开源透明** - 完整源码可审计
- ⚠️ **辅助功能权限** - 仅用于全局快捷键和自动粘贴
- ⚠️ **剪贴板访问** - 读取系统剪贴板内容 (macOS 自动授予)

## 📦 构建脚本

项目包含 `build-app.sh` 脚本用于打包独立 App:

```bash
#!/bin/bash
swift build -c release
mkdir -p build/ClipboardManager.app/Contents/MacOS
cp .build/release/ClipboardManager build/ClipboardManager.app/Contents/MacOS/
# ... 创建 Info.plist 等
```

## 🐛 常见问题

<details>
<summary><b>Q1: 快捷键不生效?</b></summary>

检查「系统设置 → 隐私与安全性 → 辅助功能」是否已勾选 ClipboardManager。
</details>

<details>
<summary><b>Q2: 自动粘贴失败?</b></summary>

某些应用 (如密码管理器) 会阻止自动粘贴,请使用右键菜单「复制」后手动 `⌘+V`。
</details>

<details>
<summary><b>Q3: 历史记录丢失?</b></summary>

确保应用正常退出 (`⌘+Q`),异常崩溃可能导致未保存。
</details>

<details>
<summary><b>Q4: 如何卸载?</b></summary>

删除应用后,可选择手动清理配置:
```bash
defaults delete com.yourcompany.ClipboardManager
```
</details>

## 🎯 路线图

- [ ] 支持图片/文件历史
- [ ] 自定义快捷键
- [ ] Snippet 模板管理
- [ ] iCloud 同步
- [ ] 智能分类标签
- [ ] OCR 文字识别

## 📄 开源协议

本项目采用 [MIT License](LICENSE) 开源。

## 🙏 致谢

- SwiftUI 框架
- macOS AppKit
- 社区反馈和建议

---

<p align="center">
  Made with ❤️ by <a href="https://github.com/你的用户名">你的用户名</a>
</p>

<p align="center">
  <a href="https://github.com/你的用户名/ClipboardManager/issues">报告问题</a> •
  <a href="https://github.com/你的用户名/ClipboardManager/discussions">讨论区</a> •
  <a href="https://github.com/你的用户名/ClipboardManager/wiki">Wiki</a>
</p>
