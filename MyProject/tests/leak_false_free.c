/* leak_loop_true_bug.c */
#include <stdlib.h>

int main() {
    
    int *p = (int*)malloc(sizeof(int));
    int *q = (int*)malloc(sizeof(int));
    free(p);
    int a = 0;
    if (a > 0) {
        // 正常情况释放
        free(q);
    } else {
        // Bug: 忘记释放 q，导致内存泄漏
        // 这是一个真实的泄漏
        // Z3 约束: (a <= 0) -> SAT
    }
    return 0;
}