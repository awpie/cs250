#include <stdio.h>
#include <stdlib.h>

int f(int n) {
    if (n == 0) {
        return 2;
    }
    return 2*(n+1) + 3*f(n-1) + 9;
}

int main(int argc, char** argv) {
    if (argc != 2) exit(1);
    int n = atoi(argv[1]);
    int out = f(n);
    printf("%d", out);
    return 0;
}
