/* leak_false_positive.c */
#include <stdlib.h>

void run_check() {
    // 1. 申请内存
    int *data = (int*)malloc(sizeof(int));
    int flag = 15; // 假设这是某个复杂计算的结果
    // 2. 复杂的分支逻辑
    if (flag > 10) {
        // 内部又有一个判断
        // 逻辑陷阱：如果能进这里，flag 肯定 > 10
        if (flag < 5) {
            // 路径 A: 泄漏路径
            // 只有当 (flag > 10) AND (flag < 5) 时才会走这里
            // 现实中这是不可能的，所以这个泄漏永远不会发生
            return; 
        }
    }

    // 3. 正常释放
    free(data);
}

