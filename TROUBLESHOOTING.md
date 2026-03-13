# ClipboardManager 故障排查指南

## 问题: 按 ⌘+⇧+V 没有弹窗

### 解决步骤

#### 1️⃣ 检查应用是否在运行
```bash
# 查看进程
ps aux | grep ClipboardManager

# 应该能看到菜单栏的剪贴板图标 📋
```

#### 2️⃣ 授予辅助功能权限 (最常见原因)

**方法 1: 系统设置**
1. 打开 **系统设置** (System Settings)
2. 进入 **隐私与安全性** (Privacy & Security)
3. 点击 **辅助功能** (Accessibility)
4. 找到 **ClipboardManager** 并勾选 ✅
5. 如果没有看到，点击 `+` 按钮手动添加应用

**方法 2: 命令行 (需要管理员权限)**
```bash
# 查看当前权限状态
tccutil list Accessibility

# 重置权限 (会弹出系统权限请求)
tccutil reset Accessibility com.yourcompany.ClipboardManager
```

#### 3️⃣ 重启应用
授予权限后，需要重启应用才能生效:
```bash
# 强制退出
killall ClipboardManager

# 重新打开
open build/ClipboardManager.app
```

#### 4️⃣ 检查快捷键冲突
按 ⌘+⇧+V 可能被其他应用占用了:

**检查系统快捷键:**
- 系统设置 → 键盘 → 键盘快捷键
- 查看是否有冲突的快捷键

**常见冲突应用:**
- Paste (剪贴板管理器)
- Alfred
- LaunchBar
- 自定义快捷键

**临时测试:**
点击菜单栏的剪贴板图标 📋，看看弹窗是否能正常显示。

#### 5️⃣ 查看日志
```bash
# 实时查看应用日志
log stream --predicate 'subsystem contains "ClipboardManager"' --level debug

# 或者查看控制台
# 打开 Console.app，搜索 "ClipboardManager"
```

#### 6️⃣ 测试步骤
1. **复制一些文本** (⌘+C)
2. **点击菜单栏图标** 📋 (应该能看到历史列表)
3. **如果菜单栏能弹窗**，说明应用本身没问题，是快捷键权限问题
4. **再按 ⌘+⇧+V** 测试全局快捷键

---

## 调试版本 (带日志输出)

如果问题依然存在，我可以给你一个带日志输出的版本，帮助定位问题。

### 手动添加调试日志

编辑 `Sources/ClipboardManagerApp.swift`，在 `registerHotKey()` 函数中添加日志:

```swift
func registerHotKey() {
    print("🔑 注册全局快捷键...")
    
    eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
        print("⌨️ 检测到按键: \(event.charactersIgnoringModifiers ?? "nil")")
        print("🎯 修饰键: \(event.modifierFlags)")
        
        if event.modifierFlags.contains([.command, .shift]) && event.charactersIgnoringModifiers == "v" {
            print("✅ 快捷键匹配! 切换弹窗...")
            DispatchQueue.main.async {
                self?.togglePopover()
            }
        }
    }
    
    if eventMonitor != nil {
        print("✅ 全局快捷键注册成功")
    } else {
        print("❌ 全局快捷键注册失败 - 请检查辅助功能权限")
    }
}
```

然后重新编译:
```bash
swift build -c release
./build-app.sh
```

运行后在终端查看日志:
```bash
# 在一个终端运行应用
./build/ClipboardManager.app/Contents/MacOS/ClipboardManager

# 按 ⌘+⇧+V，观察日志输出
```

---

## 常见问题

### Q1: 菜单栏图标点击有效，但快捷键无效?
**原因:** 没有辅助功能权限  
**解决:** 按上面步骤 2 授予权限

### Q2: 完全没有菜单栏图标?
**原因:** 应用崩溃或未启动  
**解决:** 在终端运行查看错误信息

### Q3: 授予权限后仍然无效?
**原因:** 应用未重启  
**解决:** 完全退出并重新打开

### Q4: 快捷键被其他应用占用?
**解决:** 可以修改快捷键，编辑 `ClipboardManagerApp.swift`:
```swift
// 改为 Cmd+Shift+C
if event.modifierFlags.contains([.command, .shift]) && event.charactersIgnoringModifiers == "c" {
```

---

## 快速验证清单

- [ ] 应用在运行 (菜单栏有图标)
- [ ] 点击菜单栏图标能弹窗
- [ ] 已授予辅助功能权限
- [ ] 重启过应用
- [ ] 没有其他应用占用 ⌘+⇧+V
- [ ] 复制过一些文本 (历史列表不为空)

如果以上都确认了还是不行，请提供:
1. macOS 版本
2. 终端运行的日志输出
3. 系统设置 → 隐私与安全性 → 辅助功能 的截图
