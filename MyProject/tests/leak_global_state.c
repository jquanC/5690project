/* leak_global_state.c */
#include <stdlib.h>

int status_flag; // 全局变量

void do_work() {
    int *ptr = NULL;

    // 阶段 1: 如果状态开启，则分配
    if (status_flag == 1) {
        ptr = (int*)malloc(sizeof(int));
    }

    // ... 模拟中间的一些工作 ...
    // 假设这里没有修改 status_flag 的代码

    // 阶段 2: 清理
    // 逻辑上：如果阶段1分配了(status==1)，这里肯定会释放
    // SVF 误报逻辑：它可能组合出路径 "if(status==1) alloc" -> "if(status!=1) skip free"
    if (status_flag == 1) {
        free(ptr);
    }
    
    // 如果 status_flag != 1，ptr 是 NULL，不释放也没事
}

int main() {
    status_flag = 1;
    do_work();
    return 0;
}