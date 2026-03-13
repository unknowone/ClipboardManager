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
        // 创建菜单栏图标
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Clipboard Manager")
            button.action = #selector(togglePopover)
        }
        
        // 初始化剪贴板监听器
        monitor = ClipboardMonitor.shared
        monitor.startMonitoring()
        
        // 创建弹窗
        popover = NSPopover()
        popover.contentSize = NSSize(width: 400, height: 500)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: HistoryView())
        
        // 注册全局快捷键 (Cmd+Shift+V)
        registerHotKey()
        
        // 监听弹窗关闭事件
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(popoverWillClose),
            name: NSPopover.willCloseNotification,
            object: popover
        )
    }
    
    @objc func togglePopover() {
        if let button = statusItem.button {
            if popover.isShown {
                popover.performClose(nil)
            } else {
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
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            // Cmd(⌘) = 1048576, Shift(⇧) = 131072
            if event.modifierFlags.contains([.command, .shift]) && event.charactersIgnoringModifiers == "v" {
                DispatchQueue.main.async {
                    self?.togglePopover()
                }
            }
        }
    }
}
