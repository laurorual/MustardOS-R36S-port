// SPDX-License-Identifier: MIT
// T2 (issue #17): does the memory keep what is written to it? 4 threads fill MB megabytes with patterns
// (each word's own address, its inverse, bits, a random sequence) and read them back, for SECONDS; the memory
// clock changes underneath (the caller's job). Prints the errors and the speed.
//   t2-memtest MB SECONDS   exit 0: no error; 1: errors; 2: no memory
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <time.h>
#define T 4
static uint64_t *m; static size_t n; static double end; static long errs[T]; static double gb[T]; static int rounds[T];
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec / 1e9; }
static inline uint64_t val(int p, size_t i, uint64_t s) {
    switch (p) {
    case 0: return (uint64_t)i * 8;
    case 1: return ~((uint64_t)i * 8);
    case 2: return i & 1 ? 0x5555555555555555u : 0xaaaaaaaaaaaaaaaau;
    case 3: return i & 1 ? 0 : ~0ull;
    default: { uint64_t x = i * 0x9e3779b97f4a7c15u + s; x ^= x >> 29; return x * 0xbf58476d1ce4e5b9u; }
    }
}
static void *run(void *a) {
    int t = (int)(long)a; size_t b = n / T * t, e = n / T * (t + 1);
    for (int r = 0; now() < end; r++) {
        int p = r % 5; uint64_t s = (uint64_t)r << 32 | t;
        for (size_t i = b; i < e; i++) ((volatile uint64_t *)m)[i] = val(p, i, s);
        for (size_t i = b; i < e; i++) { uint64_t g = ((volatile uint64_t *)m)[i], w = val(p, i, s);
            if (g != w && errs[t]++ < 5) fprintf(stderr, "error: word %zu pattern %d read %016lx want %016lx\n", i, p, g, w); }
        gb[t] += (e - b) * 16 / 1e9; rounds[t]++;
    }
    return 0;
}
int main(int c, char **v) {
    size_t mb = c > 1 ? strtoul(v[1], 0, 0) : 500; double sec = c > 2 ? atof(v[2]) : 40, t0 = now();
    n = mb << 17; m = mmap(0, n * 8, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (m == MAP_FAILED) { perror("mmap"); return 2; }
    end = t0 + sec; pthread_t th[T]; long e = 0; double g = 0; int r = 1 << 30;
    for (long i = 0; i < T; i++) pthread_create(&th[i], 0, run, (void *)i);
    for (int i = 0; i < T; i++) { pthread_join(th[i], 0); e += errs[i]; g += gb[i]; if (rounds[i] < r) r = rounds[i]; }
    printf("memtest: %zu MB, %d full rounds, %ld errors, %.2f GB/s\n", mb, r, e, g / (now() - t0));
    return e ? 1 : 0;
}
