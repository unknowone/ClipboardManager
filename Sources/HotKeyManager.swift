//
//  HotKeyManager.swift
//  管理全局快捷键配置
//

import Foundation
import AppKit
import Carbon

class HotKeyManager {
    static let shared = HotKeyManager()
    
    // 默认快捷键配置
    struct HotKeyConfig: Codable {
        var modifiers: [String]  // ["command", "shift", "option", "control"]
        var key: String          // 单个字符
        
        static let `default` = HotKeyConfig(modifiers: ["command"], key: "v")
        
        var displayString: String {
            let symbols: [String: String] = [
                "command": "⌘",
                "shift": "⇧",
                "option": "⌥",
                "control": "⌃"
            ]
            let modifierString = modifiers.compactMap { symbols[$0] }.joined()
            return "\(modifierString)\(key.uppercased())"
        }
    }
    
    private let configKey = "hotKeyConfig"
    
    var currentConfig: HotKeyConfig {
        get {
            guard let data = UserDefaults.standard.data(forKey: configKey),
                  let config = try? JSONDecoder().decode(HotKeyConfig.self, from: data) else {
                return .default
            }
            return config
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: configKey)
                NotificationCenter.default.post(name: .hotKeyConfigChanged, object: nil)
            }
        }
    }
    
    func matches(event: NSEvent) -> Bool {
        let config = currentConfig
        let key = event.charactersIgnoringModifiers?.lowercased() ?? ""
        
        guard key == config.key.lowercased() else { return false }
        
        let flags = event.modifierFlags
        
        let hasCommand = config.modifiers.contains("command")
        let hasShift = config.modifiers.contains("shift")
        let hasOption = config.modifiers.contains("option")
        let hasControl = config.modifiers.contains("control")
        
        return flags.contains(.command) == hasCommand &&
               flags.contains(.shift) == hasShift &&
               flags.contains(.option) == hasOption &&
               flags.contains(.control) == hasControl
    }
    
    // 预设快捷键方案
    static let presets: [(name: String, config: HotKeyConfig)] = [
        ("默认 (⌘V)", HotKeyConfig(modifiers: ["command"], key: "v")),
        ("经典 (⌘⇧V)", HotKeyConfig(modifiers: ["command", "shift"], key: "v")),
        ("快速 (⌘⌥V)", HotKeyConfig(modifiers: ["command", "option"], key: "v")),
        ("Paste 风格 (⌘⇧⌥V)", HotKeyConfig(modifiers: ["command", "shift", "option"], key: "v")),
        ("自定义 C (⌘C)", HotKeyConfig(modifiers: ["command"], key: "c")),
        ("自定义 H (⌘⇧H)", HotKeyConfig(modifiers: ["command", "shift"], key: "h")),
    ]
}

extension Notification.Name {
    static let hotKeyConfigChanged = Notification.Name("hotKeyConfigChanged")
}
