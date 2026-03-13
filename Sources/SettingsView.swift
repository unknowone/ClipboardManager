//
//  SettingsView.swift
//  快捷键和存储设置界面
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var monitor = ClipboardMonitor.shared
    @State private var maxHistoryCount: Int
    @State private var retentionDays: Int
    @State private var showSuccessAlert = false
    @State private var alertMessage = ""
    
    let hotKeyManager = HotKeyManager.shared
    
    // 历史条数预设
    let historyCountPresets = [10, 20, 50, 100, 200, 500, 1000]
    
    // 保留天数预设
    let retentionDaysPresets = [1, 3, 7, 14, 30, 60, 90, 365]
    
    init() {
        let monitor = ClipboardMonitor.shared
        _maxHistoryCount = State(initialValue: monitor.maxHistoryCount)
        _retentionDays = State(initialValue: monitor.retentionDays)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // 标题
            Text("ClipboardManager 设置")
                .font(.title2)
                .fontWeight(.bold)
            
            ScrollView {
                VStack(spacing: 24) {
                    // 快捷键设置
                    GroupBox(label: Label("快捷键", systemImage: "keyboard")) {
                        VStack(spacing: 12) {
                            // 当前快捷键
                            HStack {
                                Text("当前快捷键")
                                    .font(.headline)
                                Spacer()
                                Text(hotKeyManager.currentConfig.displayString)
                                    .font(.system(size: 24, weight: .medium))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.accentColor.opacity(0.15))
                                    .cornerRadius(6)
                            }
                            
                            Divider()
                            
                            Text("快速选择")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            // 预设方案
                            ForEach(Array(HotKeyManager.presets.enumerated()), id: \.offset) { index, preset in
                                Button(action: {
                                    applyHotKeyPreset(preset.config)
                                }) {
                                    HStack {
                                        Text(preset.name)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        Spacer()
                                        Text(preset.config.displayString)
                                            .foregroundColor(.secondary)
                                            .font(.system(.body, design: .monospaced))
                                    }
                                    .padding(10)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(hotKeyManager.currentConfig.displayString == preset.config.displayString 
                                                  ? Color.accentColor.opacity(0.2) 
                                                  : Color(NSColor.controlBackgroundColor))
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(12)
                    }
                    
                    // 历史记录设置
                    GroupBox(label: Label("历史记录", systemImage: "clock.arrow.circlepath")) {
                        VStack(spacing: 16) {
                            // 最大条数
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("最大历史条数")
                                        .font(.headline)
                                    Spacer()
                                    TextField("", value: $maxHistoryCount, format: .number)
                                        .frame(width: 80)
                                        .textFieldStyle(.roundedBorder)
                                        .multilineTextAlignment(.center)
                                }
                                
                                Text("推荐值:")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 8) {
                                    ForEach(historyCountPresets, id: \.self) { count in
                                        Button("\(count)") {
                                            maxHistoryCount = count
                                        }
                                        .buttonStyle(.bordered)
                                        .controlSize(.small)
                                        .tint(maxHistoryCount == count ? .accentColor : .gray)
                                    }
                                }
                                
                                Text("• 条数越多占用内存越大")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                Text("• 建议范围: 50-200")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            
                            Divider()
                            
                            // 保留天数
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("保留天数")
                                        .font(.headline)
                                    Spacer()
                                    TextField("", value: $retentionDays, format: .number)
                                        .frame(width: 80)
                                        .textFieldStyle(.roundedBorder)
                                        .multilineTextAlignment(.center)
                                }
                                
                                Text("推荐值:")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 8) {
                                    ForEach(retentionDaysPresets, id: \.self) { days in
                                        Button(days == 365 ? "1年" : "\(days)天") {
                                            retentionDays = days
                                        }
                                        .buttonStyle(.bordered)
                                        .controlSize(.small)
                                        .tint(retentionDays == days ? .accentColor : .gray)
                                    }
                                }
                                
                                Text("• 超过时间的记录会自动清理")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                Text("• 建议范围: 7-30 天")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(12)
                    }
                    
                    // 当前状态
                    GroupBox(label: Label("当前状态", systemImage: "info.circle")) {
                        VStack(spacing: 8) {
                            HStack {
                                Text("已记录条目")
                                Spacer()
                                Text("\(monitor.history.count) 条")
                                    .foregroundColor(.secondary)
                            }
                            
                            HStack {
                                Text("内存占用 (估算)")
                                Spacer()
                                Text(estimatedMemoryUsage())
                                    .foregroundColor(.secondary)
                            }
                            
                            if !monitor.history.isEmpty {
                                HStack {
                                    Text("最早记录")
                                    Spacer()
                                    Text(oldestItemAge())
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding(12)
                    }
                }
                .padding(.horizontal)
            }
            
            Divider()
            
            // 按钮区域
            HStack(spacing: 12) {
                Button("恢复默认") {
                    maxHistoryCount = 50
                    retentionDays = 7
                    alertMessage = "已恢复默认设置 (50条/7天)"
                    showSuccessAlert = true
                }
                .keyboardShortcut(.defaultAction)
                
                Spacer()
                
                Button("取消") {
                    NSApplication.shared.keyWindow?.close()
                }
                .keyboardShortcut(.cancelAction)
                
                Button("保存") {
                    saveSettings()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.return)
            }
            .padding(.horizontal)
        }
        .padding(20)
        .frame(width: 500, height: 700)
        .alert(alertMessage, isPresented: $showSuccessAlert) {
            Button("确定", role: .cancel) {
                if alertMessage.contains("快捷键") {
                    // 快捷键修改需要重启
                } else {
                    // 存储设置立即生效
                    NSApplication.shared.keyWindow?.close()
                }
            }
        }
    }
    
    private func applyHotKeyPreset(_ config: HotKeyManager.HotKeyConfig) {
        hotKeyManager.currentConfig = config
        alertMessage = "快捷键已设置为 \(config.displayString)\n重启应用后生效"
        showSuccessAlert = true
    }
    
    private func saveSettings() {
        // 验证输入
        guard maxHistoryCount > 0 && maxHistoryCount <= 10000 else {
            alertMessage = "历史条数必须在 1-10000 之间"
            showSuccessAlert = true
            return
        }
        
        guard retentionDays > 0 && retentionDays <= 3650 else {
            alertMessage = "保留天数必须在 1-3650 之间"
            showSuccessAlert = true
            return
        }
        
        // 保存设置
        monitor.maxHistoryCount = maxHistoryCount
        monitor.retentionDays = retentionDays
        
        // 如果当前历史超过限制，立即裁剪
        if monitor.history.count > maxHistoryCount {
            monitor.history = Array(monitor.history.prefix(maxHistoryCount))
            monitor.cleanExpiredItems()
        }
        
        alertMessage = "设置已保存\n最大条数: \(maxHistoryCount)\n保留天数: \(retentionDays)"
        showSuccessAlert = true
    }
    
    private func estimatedMemoryUsage() -> String {
        let avgSize = monitor.history.reduce(0) { $0 + $1.content.utf8.count } / max(monitor.history.count, 1)
        let totalBytes = avgSize * monitor.history.count
        
        if totalBytes < 1024 {
            return "\(totalBytes) B"
        } else if totalBytes < 1024 * 1024 {
            return String(format: "%.1f KB", Double(totalBytes) / 1024)
        } else {
            return String(format: "%.1f MB", Double(totalBytes) / 1024 / 1024)
        }
    }
    
    private func oldestItemAge() -> String {
        guard let oldest = monitor.history.last else { return "无" }
        let days = Calendar.current.dateComponents([.day], from: oldest.timestamp, to: Date()).day ?? 0
        return "\(days) 天前"
    }
}

#Preview {
    SettingsView()
}
