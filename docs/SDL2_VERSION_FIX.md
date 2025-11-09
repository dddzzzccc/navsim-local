# SDL2 版本问题解决方案

## 问题描述

编译时遇到错误:
```
error: #error This backend requires SDL 2.0.17+ because of SDL_RenderGeometry() function
```

**原因**: 系统的 SDL2 版本过低 (如 2.0.10),而 ImGui 的 SDL_Renderer 后端需要 2.0.17+。

---

## 🚀 快速解决 (推荐)

### 方案一: 一键修复脚本

直接运行自动化脚本:

```bash
bash scripts/fix_sdl2.sh
```

脚本会自动:
1. 检测当前 SDL2 版本
2. 提供多种解决方案选择
3. 自动编译安装新版本
4. 配置环境变量
5. 重新编译项目

---

## 📋 手动解决步骤

### 步骤 1: 编译安装 SDL2 2.0.22

```bash
# 运行安装脚本
bash scripts/install_sdl2.sh
```

脚本会将 SDL2 安装到 `/usr/local`

### 步骤 2: 配置环境变量

**临时配置 (当前终端):**
```bash
export PKG_CONFIG_PATH="/usr/local/lib/pkgconfig:$PKG_CONFIG_PATH"
export LD_LIBRARY_PATH="/usr/local/lib:$LD_LIBRARY_PATH"
export PATH="/usr/local/bin:$PATH"
```

**永久配置 (推荐):**

在 `~/.zshrc` 或 `~/.bashrc` 末尾添加:
```bash
# SDL2 2.0.22
export PKG_CONFIG_PATH="/usr/local/lib/pkgconfig:$PKG_CONFIG_PATH"
export LD_LIBRARY_PATH="/usr/local/lib:$LD_LIBRARY_PATH"
export PATH="/usr/local/bin:$PATH"
```

然后执行:
```bash
source ~/.zshrc  # 或 source ~/.bashrc
```

### 步骤 3: 清理并重新编译

```bash
rm -rf build
./build.sh local
```

---

## 🔍 验证安装

检查 SDL2 版本:
```bash
sdl2-config --version          # 应显示 2.0.22
pkg-config --modversion sdl2   # 应显示 2.0.22
```

检查库文件位置:
```bash
ldconfig -p | grep SDL2        # 应包含 /usr/local/lib 路径
```

---

## ⚙️ 其他解决方案

### 方案 A: CMake 直接指定路径

如果环境变量不生效,直接在 CMake 中指定:

```bash
rm -rf build && mkdir build && cd build
cmake .. \
  -DCMAKE_PREFIX_PATH="/usr/local" \
  -DSDL2_DIR="/usr/local/lib/cmake/SDL2" \
  -DENABLE_VISUALIZATION=ON
make -j$(nproc)
```

### 方案 B: 卸载系统旧版本 (最彻底)

```bash
# 1. 卸载系统版本
sudo apt remove libsdl2-dev libsdl2-2.0-0
sudo apt autoremove
sudo ldconfig

# 2. 编译安装新版本
bash scripts/install_sdl2.sh

# 3. 重新编译项目
rm -rf build
./build.sh local
```

### 方案 C: 使用 OpenGL 后端 (备选)

如果实在无法升级 SDL2,可以切换到 OpenGL 后端 (兼容旧版 SDL):

**注意**: 这个方案需要修改代码,不推荐普通用户使用。

---

## 🐛 常见问题

### Q1: 编译后还是报错找不到 SDL2 2.0.17+

**A:** CMake 缓存了旧的配置,需要清理:
```bash
rm -rf build
rm -rf CMakeCache.txt CMakeFiles/
./build.sh local
```

### Q2: 运行时报错 "error while loading shared libraries"

**A:** 动态链接库路径未配置:
```bash
export LD_LIBRARY_PATH="/usr/local/lib:$LD_LIBRARY_PATH"
sudo ldconfig
```

### Q3: pkg-config 还是找到旧版本

**A:** 检查搜索路径:
```bash
pkg-config --variable pc_path pkg-config
export PKG_CONFIG_PATH="/usr/local/lib/pkgconfig:$PKG_CONFIG_PATH"
```

### Q4: 如何完全卸载旧的 SDL2

**A:** 
```bash
# 卸载系统包
sudo apt remove libsdl2-dev libsdl2-2.0-0
sudo apt autoremove

# 删除手动编译的版本
sudo rm -rf /usr/local/lib/libSDL2*
sudo rm -rf /usr/local/include/SDL2
sudo rm -f /usr/local/bin/sdl2-config
sudo ldconfig
```

---

## 📦 离线安装

如果服务器无法访问外网,可以在其他机器下载 SDL2 源码:

1. 下载: https://www.libsdl.org/release/SDL2-2.0.22.tar.gz
2. 传输到服务器
3. 修改 `scripts/install_sdl2.sh`,注释掉 `wget` 命令
4. 将压缩包放在脚本执行目录
5. 运行安装脚本

---

## 💡 建议

1. **推荐**: 使用方案一的一键脚本,简单可靠
2. **永久配置**: 将环境变量添加到 `~/.zshrc`,避免每次设置
3. **清理缓存**: 每次重新配置 SDL2 后,务必 `rm -rf build`
4. **系统更新**: 未来系统升级可能覆盖,注意检查版本

---

更新日期: 2025-10-31
