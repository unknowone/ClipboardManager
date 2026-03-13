//
//  ClipboardManagerApp.swift
//  ClipboardManager - 剪贴板历史管理器
//
//  拦截 ⌘+V 显示历史列表
//

import SwiftUI
import AppKit
import Carbon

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
    var localEventMonitor: Any?
    var globalEventMonitor: Any?
    var settingsWindow: NSWindow?
    
    let hotKeyManager = HotKeyManager.shared
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        print("🚀 ClipboardManager 启动中...")
        
        // 创建菜单栏图标
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Clipboard Manager")
            button.action = #selector(togglePopover)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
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
        
        // 注册 ⌘+V 拦截
        registerPasteInterceptor()
        
        // 监听弹窗关闭事件
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(popoverWillClose),
            name: NSPopover.willCloseNotification,
            object: popover
        )
        
        print("🎉 ClipboardManager 启动完成!")
        print("💡 使用方法:")
        print("   • 按 \(hotKeyManager.currentConfig.displayString) 显示历史列表")
        print("   • 点击菜单栏图标查看历史")
        print("   • 右键菜单可以设置快捷键")
    }
    
    func registerPasteInterceptor() {
        let config = hotKeyManager.currentConfig
        print("🔑 正在注册快捷键: \(config.displayString)...")
        
        // 全局事件监听 (其他应用)
        globalEventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleKeyEvent(event)
        }
        
        // 本地事件监听 (本应用)
        localEventMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if self?.handleKeyEvent(event) == true {
                return nil // 拦截事件
            }
            return event // 允许事件继续传递
        }
        
        if globalEventMonitor != nil && localEventMonitor != nil {
            print("✅ 快捷键 \(config.displayString) 注册成功")
            print("⚠️  如果快捷键无效，请检查辅助功能权限")
        } else {
            print("❌ 快捷键注册失败")
        }
    }
    
    @discardableResult
    func handleKeyEvent(_ event: NSEvent) -> Bool {
        // 使用快捷键管理器匹配
        if hotKeyManager.matches(event: event) {
            // 只拦截粘贴操作，不拦截其他操作
            if monitor.history.isEmpty {
                print("📋 历史为空，不拦截")
                return false // 不拦截，让系统处理
            }
            
            let config = hotKeyManager.currentConfig
            print("✅ 拦截快捷键 \(config.displayString)，显示历史列表")
            DispatchQueue.main.async { [weak self] in
                self?.showPopover()
            }
            return true // 拦截事件
        }
        
        return false
    }
    
    func showPopover() {
        if let button = statusItem.button {
            if !popover.isShown {
                print("📥 打开历史列表")
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }
    
    @objc func togglePopover() {
        guard let event = NSApp.currentEvent else { return }
        
        // 右键点击显示菜单
        if event.type == .rightMouseUp {
            statusItem.menu = createMenu()
            statusItem.button?.performClick(nil)
            return
        }
        
        // 左键点击切换弹窗
        if let button = statusItem.button {
            if popover.isShown {
                print("📤 关闭弹窗")
                popover.performClose(nil)
            } else {
                showPopover()
            }
        }
    }
    
    @objc func popoverWillClose() {
        // 清理菜单
        statusItem.menu = nil
    }
    
    func createMenu() -> NSMenu {
        let menu = NSMenu()
        
        menu.addItem(NSMenuItem(title: "打开历史", action: #selector(showHistory), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        
        let hotKeyItem = NSMenuItem(
            title: "快捷键设置... (\(hotKeyManager.currentConfig.displayString))",
            action: #selector(openSettings),
            keyEquivalent: ","
        )
        menu.addItem(hotKeyItem)
        
        menu.addItem(NSMenuItem(title: "清空历史", action: #selector(clearAllHistory), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        
        let countItem = NSMenuItem(title: "已记录 \(monitor.history.count) 项", action: nil, keyEquivalent: "")
        countItem.isEnabled = false
        menu.addItem(countItem)
        
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "退出 ClipboardManager", action: #selector(quitApp), keyEquivalent: "q"))
        
        return menu
    }
    
    @objc func showHistory() {
        statusItem.menu = nil
        showPopover()
    }
    
    @objc func openSettings() {
        statusItem.menu = nil
        
        if settingsWindow == nil {
            let settingsView = SettingsView()
            let hostingController = NSHostingController(rootView: settingsView)
            
            let window = NSWindow(contentViewController: hostingController)
            window.title = "ClipboardManager 设置"
            window.styleMask = [.titled, .closable]
            window.center()
            
            settingsWindow = window
        }
        
        settingsWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    @objc func clearAllHistory() {
        let alert = NSAlert()
        alert.messageText = "清空历史记录"
        alert.informativeText = "确定要删除所有 \(monitor.history.count) 条历史记录吗？此操作不可恢复。"
        alert.alertStyle = .warning
        alert.addButton(withTitle: "清空")
        alert.addButton(withTitle: "取消")
        
        if alert.runModal() == .alertFirstButtonReturn {
            monitor.clearHistory()
            print("🗑️ 已清空历史记录")
        }
    }
    
    @objc func quitApp() {
        print("👋 ClipboardManager 正在退出...")
        NSApplication.shared.terminate(nil)
    }
}
