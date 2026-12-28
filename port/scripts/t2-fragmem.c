// SPDX-License-Identifier: MIT
// T2 (2026-12-28): does a request for 32 KB in one piece succeed while free memory is only in single
// pages? Takes nearly all memory page by page, then gives every second page of a part back (MB_HOLES), so
// that nearly all free memory is single 4 KB pages between used (movable) ones, and opens /dev/kmsg
// N times and keeps it open (an order-3 request each, the one `dmesg` makes). A child does the taking: without
// memory compaction the kernel ends the largest program, that child.
//   t2-fragmem MB_HOLES N   exit 0: every open worked and the child is alive; 3: the child was ended
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

static long meminfo(const char *k) {
    char l[128]; long v = -1; FILE *f = fopen("/proc/meminfo", "r");
    while (f && fgets(l, sizeof l, f)) if (!strncmp(l, k, strlen(k))) v = atol(l + strlen(k));
    if (f) fclose(f);
    return v;
}
static void buddy(const char *w) {
    char l[256]; FILE *f = fopen("/proc/buddyinfo", "r");
    while (f && fgets(l, sizeof l, f)) printf("%s free %ld kB, %s", w, meminfo("MemFree:"), l);
    if (f) fclose(f);
    fflush(stdout);
}
static double ms(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1e3 + t.tv_nsec / 1e6; }

int main(int c, char **v) {
    long holes = c > 1 ? atol(v[1]) : 80, n = c > 2 ? atol(v[2]) : 900;
    int p[2]; char b = 0;
    if (pipe(p)) return 2;
    buddy("before:");
    pid_t k = fork();
    if (!k) {
        int f = open("/proc/self/oom_score_adj", O_WRONLY);
        if (f >= 0) { if (write(f, "500", 3) < 0) perror("oom_score_adj"); close(f); }
        size_t max = (size_t)1 << 30, i = 0;
        char *m = mmap(NULL, max, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE, -1, 0);
        if (m == MAP_FAILED) _exit(2);
        // half of what is taken comes back
        for (; i < max; i += 4096) { m[i] = 1; if (!(i & 0xfffff) && meminfo("MemAvailable:") < 24 * 1024) break; }
        for (size_t j = 4096; j < i; j += 8192) if (j >= i - (size_t)holes * 2097152) madvise(m + j, 4096, MADV_DONTNEED);
        if (write(p[1], &b, 1) < 0) _exit(2);
        for (;;) pause();
    }
    close(p[1]);
    if (read(p[0], &b, 1) != 1) { printf("the child ended while it took the memory\n"); return 2; }
    buddy("holes: ");
    // held open: the few large pieces that are left must not serve every request
    long bad = 0, i; double worst = 0, sum = 0; int st = 0;
    for (i = 0; i < n; i++) {
        double t = ms();
        if (open("/dev/kmsg", O_RDONLY | O_NONBLOCK) < 0 && !bad++) perror("open");
        t = ms() - t; sum += t; if (t > worst) worst = t;
        if (waitpid(k, &st, WNOHANG) == k) break;
    }
    // the kernel's choice may still be on its way out
    for (int j = 0; j < 20 && !WIFSIGNALED(st); j++) { usleep(50000); if (waitpid(k, &st, WNOHANG) == k) break; }
    buddy("after: ");
    int gone = WIFSIGNALED(st);
    printf("%ld of %ld requests, %ld failed, %.2f ms mean, %.1f ms worst; the large program %s\n", i, n, bad,
           i ? sum / (double)i : 0, worst, gone ? "WAS ENDED BY THE KERNEL" : "is alive");
    if (!gone) { kill(k, SIGKILL); waitpid(k, &st, 0); }
    return gone ? 3 : bad ? 1 : 0;
}
