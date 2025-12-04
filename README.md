这是一份完整的 `README.md` 文档，整合了构建、编译测试集、运行工具以及你要求的所有路径说明。你可以直接复制下面的内容保存为文件。

-----

# SVF 内存泄漏检测项目使用指南

本文档详细说明了如何编译测试用例、构建 SVF 分析工具以及如何运行检测。

## 1\. 快速开始 (Quick Start)

请在终端中进入项目根目录 `./MyProject`，并依次执行以下命令：

```bash
# 1. 进入项目目录
cd ./MyProject

# 2. 赋予脚本执行权限
chmod +x compile_test.sh
chmod +x build.sh

# 3. 编译测试集 (将 .c 编译为 .ll)
./compile_test.sh

# 4. 构建分析工具 (C++ 源码编译)
./build.sh
```

-----

## 2\. 详细说明

### 步骤一：编译测试用例

运行 `./compile_test.sh` 脚本会自动加载 SVF 环境变量，并将 `tests` 目录下的 C 源代码编译为带有调试信息的 LLVM IR (`.ll`) 文件。

### 步骤二：构建工具

运行 `./build.sh` 脚本会清理旧的构建文件，并调用 CMake 和 Make 生成新的可执行文件。

### 步骤三：运行分析与结果

构建成功后，你可以按照以下说明查找文件并运行分析：

1.  **可执行文件位置**：
    你会在 `./MyProject/build` 目录里发现 `svf-tool` 的可执行文件。

2.  **运行分析命令**：
    使用以下命令格式来分析一个 `.ll` 文件（例如 `example.ll`）：

    ```bash
    # 语法: ./build/svf-tool <测试文件路径>
    ./build/svf-tool ./tests/example.ll
    ```

3.  **测试文件位置**：
    你可以在 `./MyProject/tests` 目录里发现所有的 `.c` 源码及编译好的 `.ll` 测试文件。

4.  **输出结果位置**：
    工具运行生成的路径约束文件（如 `constraints.txt`），你可以在 `./MyProject/output` 目录（或你运行命令的当前目录）中发现输出。

5. **生成Z3脚本并求解**
    自动求解程序位于`./MyProject/output/solve_constraints.py`. 每个路径生成的z3求解脚本位于`./MyProject/output/z3-res`中。

-----

## 3\. 目录结构概览

```text
MyProject/
├── build/              # [输出] 存放编译好的 svf-tool 可执行文件
├── tests/              # [输入] 存放 .c 源代码和编译后的 .ll 测试文件
├── output/             # [输出] 存放分析生成的约束文件 (根据运行路径而定)及Z3求解程序
├── src/                # [源码] C++ 分析工具源代码
├── compile_test.sh     # [脚本] 编译测试集脚本
├── build.sh            # [脚本] 项目构建脚本
└── README.md           # 本说明文档
```
