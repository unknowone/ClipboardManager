//
//  SettingsView.swift
//  快捷键设置界面
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var monitor = ClipboardMonitor.shared
    @State private var selectedPreset = 0
    @State private var customModifiers: Set<String> = ["command"]
    @State private var customKey = "v"
    @State private var showSuccessAlert = false
    
    let hotKeyManager = HotKeyManager.shared
    
    var body: some View {
        VStack(spacing: 20) {
            // 标题
            Text("快捷键设置")
                .font(.title2)
                .fontWeight(.bold)
            
            Divider()
            
            // 当前快捷键
            VStack(spacing: 8) {
                Text("当前快捷键")
                    .font(.headline)
                Text(hotKeyManager.currentConfig.displayString)
                    .font(.system(size: 36, weight: .light))
                    .padding()
                    .background(Color.accentColor.opacity(0.1))
                    .cornerRadius(8)
            }
            
            Divider()
            
            // 预设方案
            VStack(alignment: .leading, spacing: 12) {
                Text("快速选择")
                    .font(.headline)
                
                ForEach(Array(HotKeyManager.presets.enumerated()), id: \.offset) { index, preset in
                    Button(action: {
                        applyPreset(preset.config)
                    }) {
                        HStack {
                            Text(preset.name)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Spacer()
                            Text(preset.config.displayString)
                                .foregroundColor(.secondary)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(NSColor.controlBackgroundColor))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Divider()
            
            // 存储设置
            VStack(alignment: .leading, spacing: 12) {
                Text("存储设置")
                    .font(.headline)
                
                HStack {
                    Text("最大历史条数")
                    Spacer()
                    TextField("", value: Binding(
                        get: { monitor.maxHistoryCount },
                        set: { monitor.maxHistoryCount = $0 }
                    ), format: .number)
                    .frame(width: 60)
                    .textFieldStyle(.roundedBorder)
                }
                
                HStack {
                    Text("保留天数")
                    Spacer()
                    TextField("", value: Binding(
                        get: { monitor.retentionDays },
                        set: { monitor.retentionDays = $0 }
                    ), format: .number)
                    .frame(width: 60)
                    .textFieldStyle(.roundedBorder)
                }
            }
            
            Spacer()
            
            // 提示信息
            Text("修改快捷键后需要重启应用生效")
                .font(.caption)
                .foregroundColor(.secondary)
            
            // 按钮
            HStack {
                Button("关闭") {
                    NSApplication.shared.keyWindow?.close()
                }
                .keyboardShortcut(.cancelAction)
            }
        }
        .padding(24)
        .frame(width: 450, height: 600)
        .alert("设置已保存", isPresented: $showSuccessAlert) {
            Button("确定", role: .cancel) { }
        } message: {
            Text("快捷键将在重启应用后生效")
        }
    }
    
    private func applyPreset(_ config: HotKeyManager.HotKeyConfig) {
        hotKeyManager.currentConfig = config
        showSuccessAlert = true
    }
}

#Preview {
    SettingsView()
}
