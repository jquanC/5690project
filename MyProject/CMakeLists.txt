cmake_minimum_required(VERSION 3.10)
project(MySVFTool)

# 1. 设置标准
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 2. 查找 LLVM
find_package(LLVM REQUIRED CONFIG)

# 包含 LLVM 头文件
include_directories(${LLVM_INCLUDE_DIRS})
add_definitions(${LLVM_DEFINITIONS})

# 禁用 RTTI (防止 LLVM 类冲突)
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -fno-rtti")

# 3. 配置 SVF
if(NOT DEFINED ENV{SVF_DIR})
    message(FATAL_ERROR "SVF_DIR environment variable is not set!")
endif()
set(SVF_ROOT $ENV{SVF_DIR})

# SVF 头文件
include_directories(${SVF_ROOT}/svf/include)
include_directories(${SVF_ROOT}/svf-llvm/include)
include_directories(${SVF_ROOT}/Release-build/include)

# Z3 头文件 (可选)
if(DEFINED ENV{Z3_DIR})
    include_directories($ENV{Z3_DIR}/include)
    link_directories($ENV{Z3_DIR}/lib)
endif()

# 4. 库路径配置 (关键!)
# 添加 SVF 库路径
link_directories(${SVF_ROOT}/Release-build/lib)
# 添加 LLVM 库路径 (为了找到 libLLVM-16.so)
link_directories(${LLVM_LIBRARY_DIRS})

# 5. 定义可执行文件
add_executable(svf-tool src/my_analysis.cpp)

# 6. 链接 (关键修复!)
target_link_libraries(svf-tool
    # SVF 模块
    SvfLLVM
    SvfCore
    
    # LLVM 动态库 (解决 DSO missing 错误)
    LLVM-16
    
    # 其他依赖
    z3
    ${CMAKE_DL_LIBS}
)