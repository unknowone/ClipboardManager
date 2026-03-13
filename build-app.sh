#!/bin/bash
# 构建 ClipboardManager.app 独立应用
# 使用方法: ./build-app.sh

set -e

echo "🔨 开始构建 ClipboardManager.app..."
echo ""

# 1. 编译 Release 版本
echo "📦 编译 Release 二进制..."
swift build -c release

# 2. 创建 App Bundle 结构
echo "🏗️  创建 App Bundle 结构..."
APP_DIR="build/ClipboardManager.app"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

# 3. 复制可执行文件
echo "📋 复制可执行文件..."
cp .build/release/ClipboardManager "$APP_DIR/Contents/MacOS/"

# 4. 创建 Info.plist
echo "⚙️  生成 Info.plist..."
cat > "$APP_DIR/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh_CN</string>
    <key>CFBundleDisplayName</key>
    <string>剪贴板管理器</string>
    <key>CFBundleExecutable</key>
    <string>ClipboardManager</string>
    <key>CFBundleIdentifier</key>
    <string>com.yourcompany.ClipboardManager</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>ClipboardManager</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSAppleEventsUsageDescription</key>
    <string>需要权限以模拟粘贴快捷键</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

# 5. 创建 PkgInfo (可选)
echo "APPL????" > "$APP_DIR/Contents/PkgInfo"

# 6. 设置可执行权限
chmod +x "$APP_DIR/Contents/MacOS/ClipboardManager"

echo ""
echo "✅ 构建完成!"
echo ""
echo "📍 应用位置: $APP_DIR"
echo ""
echo "🚀 运行方式:"
echo "   1. 双击 $APP_DIR"
echo "   2. 或拖到 /Applications 文件夹"
echo "   3. 或命令行: open $APP_DIR"
echo ""
echo "⚠️  首次运行需授予「辅助功能」权限:"
echo "   系统设置 → 隐私与安全性 → 辅助功能 → 勾选 ClipboardManager"
echo ""

# 7. 可选: 打包为 .zip
read -p "是否打包为 .zip 分发? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "📦 打包中..."
    cd build
    zip -r ClipboardManager.zip ClipboardManager.app -x "*.DS_Store"
    cd ..
    echo "✅ 已生成 build/ClipboardManager.zip"
fi

echo ""
echo "🎉 全部完成!"
