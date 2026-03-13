//
//  HistoryView.swift
//  剪贴板历史列表界面
//

import SwiftUI

struct HistoryView: View {
    @ObservedObject var monitor = ClipboardMonitor.shared
    @State private var searchText = ""
    @State private var selectedItem: ClipboardItem?
    @Environment(\.dismiss) var dismiss
    
    var filteredHistory: [ClipboardItem] {
        if searchText.isEmpty {
            return monitor.history
        }
        return monitor.history.filter { $0.content.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // 搜索栏
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("搜索历史...", text: $searchText)
                    .textFieldStyle(.plain)
                
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(10)
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // 历史列表
            if filteredHistory.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text(searchText.isEmpty ? "暂无复制历史" : "未找到匹配项")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 1) {
                        ForEach(filteredHistory) { item in
                            HistoryItemRow(item: item, isSelected: selectedItem?.id == item.id)
                                .onTapGesture {
                                    selectedItem = item
                                    monitor.pasteItem(item)
                                    // 延迟关闭窗口,确保粘贴完成
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                        NSApp.hide(nil)
                                    }
                                }
                                .contextMenu {
                                    Button("复制") {
                                        NSPasteboard.general.clearContents()
                                        NSPasteboard.general.setString(item.content, forType: .string)
                                    }
                                    Button("删除", role: .destructive) {
                                        monitor.deleteItem(item)
                                    }
                                }
                        }
                    }
                }
            }
            
            Divider()
            
            // 底部工具栏
            HStack {
                Text("\(monitor.history.count) 项")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button("清空历史") {
                    monitor.clearHistory()
                }
                .buttonStyle(.plain)
                .foregroundColor(.red)
                .font(.caption)
                
                Button("设置") {
                    openSettings()
                }
                .buttonStyle(.plain)
                .font(.caption)
            }
            .padding(8)
            .background(Color(NSColor.controlBackgroundColor))
        }
        .frame(width: 400, height: 500)
    }
    
    private func openSettings() {
        let alert = NSAlert()
        alert.messageText = "设置"
        alert.informativeText = """
        当前配置：
        • 最大历史条数：\(monitor.maxHistoryCount)
        • 保留天数：\(monitor.retentionDays)
        
        可通过 UserDefaults 修改：
        defaults write com.yourcompany.ClipboardManager maxHistoryCount -int 100
        defaults write com.yourcompany.ClipboardManager retentionDays -int 30
        """
        alert.addButton(withTitle: "确定")
        alert.runModal()
    }
}

struct HistoryItemRow: View {
    let item: ClipboardItem
    let isSelected: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "doc.text")
                .foregroundColor(.secondary)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.preview)
                    .font(.system(size: 13))
                    .lineLimit(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Text(item.timeAgo)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isSelected ? Color.accentColor.opacity(0.15) : Color.clear)
        .contentShape(Rectangle())
    }
}

#Preview {
    HistoryView()
}
