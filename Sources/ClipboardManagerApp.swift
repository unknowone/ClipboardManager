//
//  ClipboardManagerApp.swift
//  ClipboardManager - 剪贴板历史管理器
//
//  最小可用实现：监听剪贴板,快捷键唤起历史列表
//

import SwiftUI
import AppKit

@main
struct ClipboardManagerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    var monitor: ClipboardMonitor!
    var eventMonitor: Any?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        print("🚀 ClipboardManager 启动中...")
        
        // 创建菜单栏图标
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Clipboard Manager")
            button.action = #selector(togglePopover)
            print("✅ 菜单栏图标创建成功")
        }
        
        // 初始化剪贴板监听器
        monitor = ClipboardMonitor.shared
        monitor.startMonitoring()
        print("✅ 剪贴板监听器启动成功")
        
        // 创建弹窗
        popover = NSPopover()
        popover.contentSize = NSSize(width: 400, height: 500)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: HistoryView())
        print("✅ 弹窗界面初始化成功")
        
        // 注册全局快捷键 (Cmd+Shift+V)
        registerHotKey()
        
        // 监听弹窗关闭事件
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(popoverWillClose),
            name: NSPopover.willCloseNotification,
            object: popover
        )
        
        print("🎉 ClipboardManager 启动完成!")
        print("💡 使用方法:")
        print("   • 点击菜单栏图标打开历史")
        print("   • 按 ⌘+⇧+V 唤起历史列表")
        print("   • 复制内容会自动记录")
    }
    
    @objc func togglePopover() {
        if let button = statusItem.button {
            if popover.isShown {
                print("📤 关闭弹窗")
                popover.performClose(nil)
            } else {
                print("📥 打开弹窗")
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                // 激活窗口以便立即接收键盘输入
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }
    
    @objc func popoverWillClose() {
        // 弹窗关闭时可以做清理工作
    }
    
    func registerHotKey() {
        // 注册 Cmd+Shift+V 快捷键
        print("🔑 正在注册全局快捷键 (⌘+⇧+V)...")
        
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            // 调试: 打印所有按键 (可选，正式版可注释掉)
            // print("⌨️ 按键: \(event.charactersIgnoringModifiers ?? "nil"), 修饰键: \(event.modifierFlags)")
            
            // Cmd(⌘) = 1048576, Shift(⇧) = 131072
            if event.modifierFlags.contains([.command, .shift]) && event.charactersIgnoringModifiers == "v" {
                print("✅ 检测到快捷键 ⌘+⇧+V，切换弹窗...")
                DispatchQueue.main.async {
                    self?.togglePopover()
                }
            }
        }
        
        if eventMonitor != nil {
            print("✅ 全局快捷键注册成功")
            print("⚠️  如果按键无响应，请检查:")
            print("   1. 系统设置 → 隐私与安全性 → 辅助功能")
            print("   2. 确认 ClipboardManager 已勾选")
            print("   3. 重启应用")
        } else {
            print("❌ 全局快捷键注册失败")
            print("   请授予辅助功能权限后重启应用")
        }
    }
}
