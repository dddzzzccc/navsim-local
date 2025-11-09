#!/bin/bash
# 自动下载并编译安装 SDL2 2.0.22 (或更高版本)

set -e

SDL_VERSION="2.0.22"
SDL_DIR="SDL2-${SDL_VERSION}"
SDL_TAR="SDL2-${SDL_VERSION}.tar.gz"
INSTALL_PREFIX="/usr/local"

echo "=== 开始安装 SDL2 ${SDL_VERSION} ==="
echo ""

# 显示当前 SDL2 版本
echo "📌 当前系统 SDL2 版本:"
if command -v sdl2-config &> /dev/null; then
    sdl2-config --version
elif command -v pkg-config &> /dev/null; then
    pkg-config --modversion sdl2 2>/dev/null || echo "  未安装"
else
    echo "  未找到"
fi
echo ""

# 创建临时目录
TMP_DIR="/tmp/sdl2_build_$$"
mkdir -p "${TMP_DIR}"
cd "${TMP_DIR}"

# 1. 下载 SDL2
if [ ! -f "${SDL_TAR}" ]; then
    echo "⬇️  下载 SDL2 ${SDL_VERSION}..."
    wget "https://www.libsdl.org/release/${SDL_TAR}" || {
        echo "❌ 下载失败! 请检查网络连接或手动下载:"
        echo "   https://www.libsdl.org/release/${SDL_TAR}"
        exit 1
    }
else
    echo "✅ SDL2 压缩包已存在,跳过下载"
fi

# 2. 解压
if [ ! -d "${SDL_DIR}" ]; then
    echo "📦 解压 SDL2..."
    tar -xzf "${SDL_TAR}"
else
    echo "✅ SDL2 目录已存在,跳过解压"
fi

# 3. 编译安装
cd "${SDL_DIR}"
echo ""
echo "⚙️  配置编译选项 (安装到 ${INSTALL_PREFIX})..."
./configure --prefix="${INSTALL_PREFIX}"

echo ""
echo "🔨 开始编译 (这可能需要几分钟)..."
make -j$(nproc)

echo ""
echo "📥 安装 SDL2 (需要 sudo 权限)..."
sudo make install

# 4. 更新链接库缓存和 pkg-config 路径
echo ""
echo "🔄 更新系统库缓存..."
sudo ldconfig

# 确保 pkg-config 能找到新版本
if [ ! -f "/usr/lib/pkgconfig/sdl2.pc" ] || [ "${INSTALL_PREFIX}" != "/usr" ]; then
    echo "🔗 配置 pkg-config 路径..."
    export PKG_CONFIG_PATH="${INSTALL_PREFIX}/lib/pkgconfig:${PKG_CONFIG_PATH}"
    echo "   已添加: ${INSTALL_PREFIX}/lib/pkgconfig"
fi

# 5. 验证安装
echo ""
echo "✅ SDL2 安装完成!"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 验证安装:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if command -v sdl2-config &> /dev/null; then
    NEW_VERSION=$(sdl2-config --version)
    echo "✓ sdl2-config 版本: ${NEW_VERSION}"
    echo "✓ 安装位置: $(which sdl2-config)"
else
    echo "⚠️  警告: sdl2-config 未在 PATH 中"
fi

if command -v pkg-config &> /dev/null; then
    PKG_VERSION=$(PKG_CONFIG_PATH="${INSTALL_PREFIX}/lib/pkgconfig:${PKG_CONFIG_PATH}" pkg-config --modversion sdl2 2>/dev/null || echo "未找到")
    echo "✓ pkg-config SDL2 版本: ${PKG_VERSION}"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📝 后续步骤:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "1. 清理旧的编译缓存:"
echo "   cd /home/ubuntu/Project/C++_Project/navsim-local"
echo "   rm -rf build && mkdir build"
echo ""
echo "2. 如果 CMake 还是找到旧版本,设置环境变量:"
echo "   export PKG_CONFIG_PATH=\"${INSTALL_PREFIX}/lib/pkgconfig:\$PKG_CONFIG_PATH\""
echo "   export LD_LIBRARY_PATH=\"${INSTALL_PREFIX}/lib:\$LD_LIBRARY_PATH\""
echo ""
echo "3. 重新编译项目:"
echo "   ./build.sh local"
echo ""
echo "4. (可选) 如果系统还有旧版 SDL2,可以卸载:"
echo "   sudo apt remove libsdl2-dev"
echo ""

# 清理临时文件
cd /
echo "🧹 清理临时文件..."
rm -rf "${TMP_DIR}"

echo "✨ 完成!"
