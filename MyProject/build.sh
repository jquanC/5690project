#!/bin/bash

# ==========================================
# 项目构建脚本
# 流程: 加载环境 -> 清理 build -> CMake -> Make
# ==========================================

# 0. 加载 SVF 环境配置 (根据你的要求添加)
# 注意：确保 ../SVF/setup.sh 路径正确
SVF_SETUP="../SVF/setup.sh"

if [ -f "$SVF_SETUP" ]; then
    echo "[Step 0] Loading SVF environment..."
    echo "  -> source $SVF_SETUP"
    source "$SVF_SETUP"
else
    echo "[Error] Cannot find setup script at: $SVF_SETUP"
    echo "Please check the path."
    exit 1
fi

# 检查环境变量是否生效 (可选，打印 SVF_DIR 确认)
if [ -z "$SVF_DIR" ]; then
    echo "[Warning] SVF_DIR variable is not set. CMake might fail."
else
    echo "  -> SVF_DIR is set to: $SVF_DIR"
fi

# 设置构建目录名称
BUILD_DIR="build"

# 1. 清除旧的构建目录
echo "[Step 1] Cleaning previous build..."
if [ -d "$BUILD_DIR" ]; then
    rm -rf "$BUILD_DIR"
    echo "  -> Removed existing '$BUILD_DIR' directory."
fi

# 创建新的构建目录
mkdir "$BUILD_DIR"
echo "  -> Created new '$BUILD_DIR' directory."

# 2. 进入构建目录并运行 CMake
echo "[Step 2] Running CMake..."
cd "$BUILD_DIR"

cmake ..

if [ $? -ne 0 ]; then
    echo "Error: CMake configuration failed."
    exit 1
fi

# 3. 运行 Make 进行编译
echo "[Step 3] Building project..."

# 使用多核并行编译
make -j$(nproc)

if [ $? -eq 0 ]; then
    echo "=========================================="
    echo "  Build finished successfully!"
    echo "  Executable is located in ./$BUILD_DIR"
    echo "=========================================="
else
    echo "Error: Build failed."
    exit 1
fi