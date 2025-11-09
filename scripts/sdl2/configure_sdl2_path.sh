#!/bin/bash
# 配置环境变量,确保 CMake 找到新编译的 SDL2

set -e

SDL2_PREFIX="/usr/local"

echo "=== 配置 SDL2 路径 ==="
echo ""

# 检查 SDL2 是否安装在指定位置
if [ -f "${SDL2_PREFIX}/lib/libSDL2.so" ] || [ -f "${SDL2_PREFIX}/lib/libSDL2.dylib" ]; then
    echo "✓ 找到 SDL2 库: ${SDL2_PREFIX}/lib/"
else
    echo "❌ 未在 ${SDL2_PREFIX} 找到 SDL2"
    echo "   请先运行: bash scripts/install_sdl2.sh"
    exit 1
fi

# 检查版本
if [ -f "${SDL2_PREFIX}/bin/sdl2-config" ]; then
    VERSION=$(${SDL2_PREFIX}/bin/sdl2-config --version)
    echo "✓ SDL2 版本: ${VERSION}"
else
    echo "⚠️  未找到 sdl2-config"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔧 配置方法 (选择其一):"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 方法 1: 临时环境变量
echo "【方法 1】临时设置环境变量 (仅当前终端有效):"
echo ""
echo "  export PKG_CONFIG_PATH=\"${SDL2_PREFIX}/lib/pkgconfig:\$PKG_CONFIG_PATH\""
echo "  export LD_LIBRARY_PATH=\"${SDL2_PREFIX}/lib:\$LD_LIBRARY_PATH\""
echo "  export PATH=\"${SDL2_PREFIX}/bin:\$PATH\""
echo ""
echo "  然后运行:"
echo "  rm -rf build && ./build.sh local"
echo ""

# 方法 2: 永久配置
echo "【方法 2】永久配置 (推荐):"
echo ""
echo "  在 ~/.bashrc 或 ~/.zshrc 中添加:"
echo ""
echo "  export PKG_CONFIG_PATH=\"${SDL2_PREFIX}/lib/pkgconfig:\$PKG_CONFIG_PATH\""
echo "  export LD_LIBRARY_PATH=\"${SDL2_PREFIX}/lib:\$LD_LIBRARY_PATH\""
echo "  export PATH=\"${SDL2_PREFIX}/bin:\$PATH\""
echo ""
echo "  然后运行:"
echo "  source ~/.zshrc  # 或 source ~/.bashrc"
echo "  rm -rf build && ./build.sh local"
echo ""

# 方法 3: CMake 直接指定
echo "【方法 3】CMake 直接指定路径:"
echo ""
echo "  rm -rf build && mkdir build && cd build"
echo "  cmake .. \\"
echo "    -DCMAKE_PREFIX_PATH=\"${SDL2_PREFIX}\" \\"
echo "    -DSDL2_DIR=\"${SDL2_PREFIX}/lib/cmake/SDL2\" \\"
echo "    -DENABLE_VISUALIZATION=ON"
echo "  make -j\$(nproc)"
echo ""

# 方法 4: 卸载系统旧版本
echo "【方法 4】卸载系统旧版本 (最彻底):"
echo ""
echo "  sudo apt remove libsdl2-dev libsdl2-2.0-0"
echo "  sudo apt autoremove"
echo "  sudo ldconfig"
echo ""
echo "  然后重新编译项目"
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 交互式选择
read -p "是否自动设置当前终端环境变量? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    export PKG_CONFIG_PATH="${SDL2_PREFIX}/lib/pkgconfig:${PKG_CONFIG_PATH}"
    export LD_LIBRARY_PATH="${SDL2_PREFIX}/lib:${LD_LIBRARY_PATH}"
    export PATH="${SDL2_PREFIX}/bin:${PATH}"
    
    echo "✅ 环境变量已设置 (仅当前终端有效)"
    echo ""
    echo "现在可以运行:"
    echo "  rm -rf build && ./build.sh local"
    echo ""
    echo "⚠️  新终端需要重新设置,建议添加到 ~/.zshrc"
fi
