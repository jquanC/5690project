/* leak_loop_true_bug.c */
#include <stdlib.h>

int main() {
    for (int i = 0; i < 10; i++) {
        int *p = (int*)malloc(sizeof(int));

        // 正常情况都释放
        if (i != 5) {
            free(p);
        } else {
            // Bug: 当 i == 5 时，我们故意忘记释放
            // 这是一个真实的泄漏
            // Z3 约束: (i >= 0) AND (i < 10) AND (i == 5) -> SAT
        }
    }
    return 0;
}