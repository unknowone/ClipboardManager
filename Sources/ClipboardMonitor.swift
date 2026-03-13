//
//  ClipboardMonitor.swift
//  监听系统剪贴板变化并存储历史记录
//

import AppKit
import Combine
import SwiftUI

class ClipboardMonitor: ObservableObject {
    static let shared = ClipboardMonitor()
    
    @Published var history: [ClipboardItem] = []
    
    // 可配置参数 (通过 UserDefaults)
    var maxHistoryCount: Int {
        get { UserDefaults.standard.integer(forKey: "maxHistoryCount") == 0 ? 50 : UserDefaults.standard.integer(forKey: "maxHistoryCount") }
        set { UserDefaults.standard.set(newValue, forKey: "maxHistoryCount") }
    }
    
    var retentionDays: Int {
        get { UserDefaults.standard.integer(forKey: "retentionDays") == 0 ? 7 : UserDefaults.standard.integer(forKey: "retentionDays") }
        set { UserDefaults.standard.set(newValue, forKey: "retentionDays") }
    }
    
    private var timer: Timer?
    private var lastChangeCount: Int = 0
    private let pasteboard = NSPasteboard.general
    
    private init() {
        loadHistory()
        cleanExpiredItems()
    }
    
    func startMonitoring() {
        lastChangeCount = pasteboard.changeCount
        
        // 每 0.5 秒检查一次剪贴板
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkPasteboard()
        }
    }
    
    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
    
    private func checkPasteboard() {
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount
        
        // 读取文本内容
        guard let content = pasteboard.string(forType: .string), !content.isEmpty else { return }
        
        // 避免重复添加相同内容
        if let lastItem = history.first, lastItem.content == content {
            return
        }
        
        // 添加到历史记录
        let item = ClipboardItem(content: content)
        history.insert(item, at: 0)
        
        // 限制历史记录数量
        if history.count > maxHistoryCount {
            history = Array(history.prefix(maxHistoryCount))
        }
        
        saveHistory()
    }
    
    func pasteItem(_ item: ClipboardItem) {
        // 将选中项写入剪贴板
        pasteboard.clearContents()
        pasteboard.setString(item.content, forType: .string)
        lastChangeCount = pasteboard.changeCount
        
        // 模拟 Cmd+V 粘贴操作
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let source = CGEventSource(stateID: .hidSystemState)
            
            // 按下 Cmd+V
            let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true)
            keyDown?.flags = .maskCommand
            keyDown?.post(tap: .cghidEventTap)
            
            // 释放 Cmd+V
            let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false)
            keyUp?.flags = .maskCommand
            keyUp?.post(tap: .cghidEventTap)
        }
    }
    
    func deleteItem(_ item: ClipboardItem) {
        history.removeAll { $0.id == item.id }
        saveHistory()
    }
    
    func clearHistory() {
        history.removeAll()
        saveHistory()
    }
    
    // MARK: - 持久化
    
    private func saveHistory() {
        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: "clipboardHistory")
        }
    }
    
    private func loadHistory() {
        guard let data = UserDefaults.standard.data(forKey: "clipboardHistory"),
              let decoded = try? JSONDecoder().decode([ClipboardItem].self, from: data) else {
            return
        }
        history = decoded
    }
    
    private func cleanExpiredItems() {
        let expirationDate = Calendar.current.date(byAdding: .day, value: -retentionDays, to: Date())!
        history.removeAll { $0.timestamp < expirationDate }
        saveHistory()
    }
}
