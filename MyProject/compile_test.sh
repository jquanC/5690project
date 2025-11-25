#!/bin/bash

# =================配置区域=================
# 设置 SVF setup.sh 的相对路径
# 根据你的要求：../SVF/setup.sh
SVF_SETUP_SCRIPT="../SVF/setup.sh"

# 设置测试文件目录
# 根据你的要求：当前目录下的 tests 文件夹
TEST_DIR="./tests"
# =========================================

# 1. 加载 SVF 环境配置
if [ -f "$SVF_SETUP_SCRIPT" ]; then
    echo "[Init] 正在加载环境配置: source $SVF_SETUP_SCRIPT"
    source "$SVF_SETUP_SCRIPT"
else
    echo "[Error] 找不到环境配置文件: $SVF_SETUP_SCRIPT"
    echo "请确认 SVF 文件夹是否在上一级目录，或者修改脚本中的 SVF_SETUP_SCRIPT 变量。"
    exit 1
fi

# 检查 clang 是否可用及版本 (确认是否加载了 SVF 的 clang)
echo "[Init] 当前 Clang 版本:"
clang --version | head -n 1
echo "------------------------------------------------"

# 2. 检查测试目录是否存在
if [ ! -d "$TEST_DIR" ]; then
    echo "[Error] 找不到测试目录: $TEST_DIR"
    exit 1
fi

# 3. 批量编译
echo "开始编译 $TEST_DIR 下的 .c 文件..."

count=0
# 遍历 ./tests/*.c
for c_file in "$TEST_DIR"/*.c; do
    # 检查文件是否存在（防止目录为空时 glob 未展开）
    [ -e "$c_file" ] || continue

    # 生成输出文件名：将 .c 替换为 .ll
    # 例如: ./tests/test1.c -> ./tests/test1.ll
    ll_file="${c_file%.c}.ll"

    echo "正在编译: $c_file -> $ll_file"

    # 执行编译命令
    # -S: 生成汇编/IR
    # -emit-llvm: 生成 LLVM IR
    # -O0: 不优化 (保留 bug 逻辑)
    # -fno-discard-value-names: 保留 IR 中的变量名称 (对 Z3 分析至关重要)
    clang -S -emit-llvm -O0 -fno-discard-value-names "$c_file" -o "$ll_file"

    if [ $? -eq 0 ]; then
        echo "  -> [成功]"
        ((count++))
    else
        echo "  -> [失败] 编译出错"
    fi
done

echo "------------------------------------------------"
echo "任务完成。共成功编译 $count 个文件。"