// SPDX-License-Identifier: MIT
// T2 (M19 item 6): frames presented per second, whatever presents them
// (GLES through SDL's KMSDRM, Vulkan through libmali's VK_KHR_display,
// direct or via SDL): polls every plane's framebuffer id on the cards with
// an active CRTC every 2 ms and counts the samples where any of them
// changed. A frame is on screen for >= 16.6 ms, so none is missed. Prints
// one line per second: "UPTIME FLIPS".
//   t2-flipcount SECS      (built and run by t2-swapstat.sh flips)
#define _GNU_SOURCE
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <unistd.h>
#include <xf86drm.h>
#include <xf86drmMode.h>

static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_BOOTTIME, &t);
    return t.tv_sec + t.tv_nsec / 1e9;
}

int main(int argc, char **argv) {
    int secs = argc > 1 ? atoi(argv[1]) : 10;
    int fd = -1;
    for (int n = 0; n < 4; n++) {
        char path[32];
        snprintf(path, sizeof path, "/dev/dri/card%d", n);
        int f = open(path, O_RDWR | O_CLOEXEC);
        if (f < 0) continue;
        drmModeRes *res = drmModeGetResources(f);
        int active = 0;
        for (int i = 0; res && i < res->count_crtcs && !active; i++) {
            drmModeCrtc *c = drmModeGetCrtc(f, res->crtcs[i]);
            active = c && c->mode_valid;
            drmModeFreeCrtc(c);
        }
        drmModeFreeResources(res);
        if (active) { fd = f; break; }
        close(f);
    }
    if (fd < 0) { fprintf(stderr, "no card with an active crtc\n"); return 1; }
    drmSetClientCap(fd, DRM_CLIENT_CAP_UNIVERSAL_PLANES, 1);
    drmModePlaneRes *pr = drmModeGetPlaneResources(fd);
    if (!pr || !pr->count_planes) { fprintf(stderr, "no planes\n"); return 1; }
    uint32_t n = pr->count_planes, last[32] = {0};
    if (n > 32) n = 32;
    double start = now(), mark = start + 1;
    int flips = 0;
    struct timespec step = {0, 2000000};
    while (now() - start < secs) {
        int changed = 0;
        for (uint32_t i = 0; i < n; i++) {
            drmModePlane *p = drmModeGetPlane(fd, pr->planes[i]);
            if (!p) continue;
            uint32_t fb = p->crtc_id ? p->fb_id : 0;
            if (fb && last[i] && fb != last[i]) changed = 1;
            last[i] = fb;
            drmModeFreePlane(p);
        }
        flips += changed;
        if (now() >= mark) {
            printf("%.2f %d\n", mark, flips);
            fflush(stdout);
            flips = 0;
            mark += 1;
        }
        nanosleep(&step, NULL);
    }
    return 0;
}
