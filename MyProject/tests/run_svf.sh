#!/bin/bash

# ==========================================
# SVF 批量检测自动化脚本
# 功能: 配置环境 -> 编译 C 代码 -> 运行 Saber 检测内存泄漏
# ==========================================

# 1. 配置 SVF 环境变量
# 注意: 请确保相对路径正确，或者修改为绝对路径
SETUP_SCRIPT="../../SVF/setup.sh"

if [ -f "$SETUP_SCRIPT" ]; then
    echo "[Init] 正在加载 SVF 环境变量: $SETUP_SCRIPT ..."
    source "$SETUP_SCRIPT"
else
    echo "[Error] 找不到配置文件: $SETUP_SCRIPT"
    echo "请检查路径是否正确，或修改脚本中的 SETUP_SCRIPT 变量。"
    exit 1
fi

# 检查 clang 是否可用
echo "[Init] 当前使用的 Clang 版本:"
clang --version | head -n 1
echo "------------------------------------------------------"

# 2. 遍历当前目录下的所有 .c 文件
for c_file in *.c; do
    # 检查是否有 c 文件
    [ -e "$c_file" ] || continue

    filename="${c_file%.*}"
    bc_file="${filename}.bc"
    opt_file="${filename}_opt.bc"

    echo ""
    echo ">>>>>>>>>>>>>>>> 正在处理: $c_file <<<<<<<<<<<<<<<<"

    # 3. 编译 (Compiling)
    # 使用 -g 保留调试信息 (行号)
    # 使用 -fno-discard-value-names 保持 IR 变量名可读
    # 使用 -O0 防止编译器自作聪明删掉 Bug 代码
    echo "[Step 1] Compiling to Bitcode..."
    clang -c -emit-llvm -g -O0 -fno-discard-value-names "$c_file" -o "$bc_file"

    if [ $? -ne 0 ]; then
        echo "[Error] 编译失败: $c_file"
        continue
    fi


    target_bc="$bc_file"


    # 5. 分析 (Analyzing)
    # -leak: 检测内存泄漏
    # -ander: 使用 Andersen 指针分析
    # -stat=false: 简化输出
    echo "[Step 2] Running Saber (Memory Leak Detection)..."
    echo "------------------------------------------------------"
    saber -leak -ander -stat=false "$target_bc"
    echo "------------------------------------------------------"

done

echo ""
echo "[Done] 所有文件分析完毕。"