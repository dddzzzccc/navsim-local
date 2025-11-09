#!/bin/bash
# 一键解决 SDL2 版本问题

set -e

PROJECT_DIR="/home/ubuntu/Project/C++_Project/navsim-local"
cd "${PROJECT_DIR}"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  SDL2 版本问题一键解决方案"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 检查当前版本
echo "📌 当前 SDL2 版本检查:"
CURRENT_VERSION=""
if command -v sdl2-config &> /dev/null; then
    CURRENT_VERSION=$(sdl2-config --version 2>/dev/null || echo "未知")
    echo "   系统版本: ${CURRENT_VERSION}"
elif command -v pkg-config &> /dev/null; then
    CURRENT_VERSION=$(pkg-config --modversion sdl2 2>/dev/null || echo "未安装")
    echo "   系统版本: ${CURRENT_VERSION}"
else
    echo "   ❌ 未安装 SDL2"
fi

# 判断是否需要升级
NEED_UPGRADE=false
if [[ "${CURRENT_VERSION}" == "未安装" ]] || [[ "${CURRENT_VERSION}" == "未知" ]]; then
    NEED_UPGRADE=true
    echo "   ⚠️  需要安装 SDL2"
elif [[ "${CURRENT_VERSION}" < "2.0.17" ]]; then
    NEED_UPGRADE=true
    echo "   ⚠️  版本过低 (需要 >= 2.0.17)"
else
    echo "   ✅ 版本满足要求"
fi

echo ""

if [ "${NEED_UPGRADE}" = true ]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "选择解决方案:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "1) 自动编译安装 SDL2 2.0.22 (推荐, 需要 10-15 分钟)"
    echo "2) 卸载系统旧版本 + 编译安装新版本 (最彻底)"
    echo "3) 仅配置环境变量 (如果已手动安装)"
    echo "4) 取消"
    echo ""
    read -p "请选择 [1-4]: " -n 1 -r choice
    echo ""
    echo ""
    
    case $choice in
        1)
            echo "🚀 开始编译安装 SDL2 2.0.22..."
            bash scripts/install_sdl2.sh
            
            echo ""
            echo "🔧 配置环境变量..."
            export PKG_CONFIG_PATH="/usr/local/lib/pkgconfig:${PKG_CONFIG_PATH}"
            export LD_LIBRARY_PATH="/usr/local/lib:${LD_LIBRARY_PATH}"
            export PATH="/usr/local/bin:${PATH}"
            
            echo ""
            echo "🧹 清理旧编译文件..."
            rm -rf build
            
            echo ""
            read -p "是否立即重新编译项目? (y/n): " -n 1 -r compile_now
            echo ""
            if [[ $compile_now =~ ^[Yy]$ ]]; then
                echo "🔨 开始编译项目..."
                ./build.sh local
            else
                echo ""
                echo "⚠️  请手动运行编译命令:"
                echo "   export PKG_CONFIG_PATH=\"/usr/local/lib/pkgconfig:\$PKG_CONFIG_PATH\""
                echo "   export LD_LIBRARY_PATH=\"/usr/local/lib:\$LD_LIBRARY_PATH\""
                echo "   ./build.sh local"
            fi
            ;;
        2)
            echo "🗑️  卸载系统旧版本..."
            sudo apt remove -y libsdl2-dev libsdl2-2.0-0 || true
            sudo apt autoremove -y
            sudo ldconfig
            
            echo ""
            echo "🚀 开始编译安装 SDL2 2.0.22..."
            bash scripts/install_sdl2.sh
            
            echo ""
            echo "🧹 清理旧编译文件..."
            rm -rf build
            
            echo ""
            read -p "是否立即重新编译项目? (y/n): " -n 1 -r compile_now
            echo ""
            if [[ $compile_now =~ ^[Yy]$ ]]; then
                echo "🔨 开始编译项目..."
                ./build.sh local
            fi
            ;;
        3)
            echo "🔧 运行配置脚本..."
            bash scripts/configure_sdl2_path.sh
            ;;
        4)
            echo "已取消"
            exit 0
            ;;
        *)
            echo "❌ 无效选择"
            exit 1
            ;;
    esac
else
    echo "✅ SDL2 版本满足要求,无需升级"
    echo ""
    echo "如果编译仍然失败,可能是 CMake 缓存问题,请运行:"
    echo "  rm -rf build && ./build.sh local"
fi

echo ""
echo "✨ 完成!"
