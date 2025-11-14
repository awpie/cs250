#include <stdio.h>
#include <stdlib.h>

int main(int argc, char** argv) {
    if (argc != 2) exit(1);
    int n = atoi(argv[1]);
    printf("%d", (n*n*n-3));
    return 0;
}