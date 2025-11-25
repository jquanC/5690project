#include <stdlib.h>

void math_pure_path_test() {
    // volatile 阻止编译器在编译期直接算出结果
    // 确保生成的 IR 保留完整的 icmp 指令和分支
    volatile int start = 100;
    
    // 初始变量
    int a = start;      // 100
    int b = start / 2;  // 50
    int c = 0;
    int d = 0;
    int final_key = 0;

    int* ptr = 0;

    // ==========================================
    // 第一阶段：分配前的路径选择 (3 个约束)
    // ==========================================

    // [Constraint 1] 100 > 50 -> True
    if (a > b) {
        c = a - b; // c = 50
    } else {
        c = a + b; // 不走的路径
    }

    // [Constraint 2] 50 == 50 -> True
    if (c == 50) {
        d = c * 2; // d = 100
    } else {
        d = 0;     // 不走的路径
    }

    // [Constraint 3] 100 == 100 -> True
    // 决定是否分配内存
    if (d == a) {
        ptr = (int*)malloc(sizeof(int));
    }

    // ==========================================
    // 第二阶段：分配后的状态变换 (7 个约束)
    // 只要有一步算错，就会掉进泄漏分支
    // ==========================================

    // [Constraint 4] a(100) > 0 -> True
    if (a > 0) {
        a = a + 10; // a 变成 110
    }

    // [Constraint 5] d(100) < 110 -> True
    if (d < a) {
        b = b + 60; // b = 50 + 60 = 110
    } else {
        // [Trap Path 1] 如果走到这里，ptr 泄漏
        return; 
    }

    // [Constraint 6] a(110) == b(110) -> True
    if (a == b) {
        c = c + 50; // c = 50 + 50 = 100
    }

    // [Constraint 7] c(100) >= 100 -> True
    if (c >= 100) {
        // 一个复杂的混合运算
        // final_key = (110 + 110) - 100 = 120
        final_key = (a + b) - c; 
    } else {
        // [Trap Path 2] 泄漏
        return;
    }

    // [Constraint 8] 120 > 100 -> True
    if (final_key > 100) {
        final_key = final_key / 2; // final_key = 60
    }

    // [Constraint 9] 60 是偶数 -> True
    if (final_key % 2 == 0) {
        final_key = final_key + 1; // final_key = 61
    } else {
        // [Trap Path 3] 泄漏
        return;
    }

    // ==========================================
    // 最终阶段：释放检查
    // ==========================================

    // [Constraint 10] 最终验证
    // 只有正确经过上面所有步骤，final_key 才会是 61
    if (final_key == 61) {
        // 安全释放
        free(ptr);
    } else {
        // [Trap Path 4] 
        // 任何数学计算错误都会导致走到这里，发生泄漏
        // Z3 必须证明这条路是不可达的 (UNSAT)
        int leak = 1;
    }
}