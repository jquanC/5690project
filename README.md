# SVF Tool 构建与使用指南

本文档介绍了如何编译本项目、生成测试文件以及运行 SVF 分析工具。

## 1. 进入项目目录与编译测试集

首先，进入项目根目录，并运行脚本将 `tests` 目录下的 C 代码编译为 LLVM IR (`.ll`) 文件。

```bash
# 进入项目目录
cd ./MyProject

# 赋予脚本执行权限
chmod +x compile_test.sh

# 运行编译脚本 (生成 .ll 测试文件)
./compile_test.sh

# 赋予构建脚本执行权限
chmod +x build.sh

# 开始构建
./build.sh

# 语法: ./build/svf_tool <path_to_llvm_ir_file>
./build/svf_tool ./tests/example.ll
