// SPDX-License-Identifier: MIT
// muOS R35S port (M22): the colour temperature node upstream's Display
// Colour Temperature screen (muxdistemp) and S08sunrise write to (device
// config screen/colour). Upstream's kernels expose one in sysfs (-255
// cooler .. 0 .. +255 warmer); the RK3326 VOP has a 256-entry gamma LUT
// instead (dArkOSen's night filter sets it through the DRM CRTC gamma),
// so this daemon watches a plain file and loads the LUT from its value.
// The port's screen (frontend patch) offers -10 .. 10 (round 10: 511
// steps were too many); each step is 25.5 of upstream's scale.
//   muos-colour watch FILE   keep FILE's value applied (inotify)
//   muos-colour set VALUE    apply VALUE once
// Gains: +10 is about 3400 K (R 1, G 0.74, B 0.53), -10 about 10000 K
// (R 0.79, G 0.855, B 1), linear in between; 0 is the identity LUT.
#include <stddef.h>
#include <stdint.h>

#include <drm/drm.h>
#include <drm/drm_mode.h>
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/inotify.h>
#include <sys/ioctl.h>
#include <unistd.h>

static int apply(int value) {
    if (value < -10) value = -10;
    if (value > 10) value = 10;
    double t = value / 10.0, r = 1, g = 1, b = 1;
    if (t > 0) {
        g = 1 - 0.26 * t;
        b = 1 - 0.47 * t;
    } else if (t < 0) {
        r = 1 + 0.21 * t;
        g = 1 + 0.145 * t;
    }
    int fd = open("/dev/dri/card0", O_RDWR | O_CLOEXEC);
    if (fd < 0) {
        perror("muos-colour: /dev/dri/card0");
        return 1;
    }
    struct drm_mode_card_res res = {0};
    uint32_t crtcs[8];
    if (ioctl(fd, DRM_IOCTL_MODE_GETRESOURCES, &res) || res.count_crtcs == 0) goto fail;
    if (res.count_crtcs > 8) res.count_crtcs = 8;
    struct drm_mode_card_res res2 = {.crtc_id_ptr = (uintptr_t) crtcs, .count_crtcs = res.count_crtcs};
    if (ioctl(fd, DRM_IOCTL_MODE_GETRESOURCES, &res2)) goto fail;
    int done = 0;
    for (uint32_t i = 0; i < res.count_crtcs; i++) {
        struct drm_mode_crtc c = {.crtc_id = crtcs[i]};
        if (ioctl(fd, DRM_IOCTL_MODE_GETCRTC, &c) || c.gamma_size == 0 || c.gamma_size > 4096) continue;
        uint32_t n = c.gamma_size;
        uint16_t *lut = calloc(3 * n, sizeof(uint16_t));
        if (!lut) break;
        for (uint32_t k = 0; k < n; k++) {
            double v = n > 1 ? 65535.0 * k / (n - 1) : 65535.0;
            lut[k] = (uint16_t) (v * r + 0.5);
            lut[n + k] = (uint16_t) (v * g + 0.5);
            lut[2 * n + k] = (uint16_t) (v * b + 0.5);
        }
        struct drm_mode_crtc_lut l = {.crtc_id = c.crtc_id, .gamma_size = n,
                                      .red = (uintptr_t) lut, .green = (uintptr_t) (lut + n),
                                      .blue = (uintptr_t) (lut + 2 * n)};
        if (ioctl(fd, DRM_IOCTL_MODE_SETGAMMA, &l) == 0) done++;
        else fprintf(stderr, "muos-colour: crtc %u: %s\n", c.crtc_id, strerror(errno));
        free(lut);
    }
    close(fd);
    return done ? 0 : 1;
fail:
    fprintf(stderr, "muos-colour: DRM resources: %s\n", strerror(errno));
    close(fd);
    return 1;
}

static int read_value(const char *path, int *out) {
    FILE *f = fopen(path, "r");
    if (!f) return 0;
    char buf[32] = {0};
    int ok = fgets(buf, sizeof buf, f) != NULL;
    fclose(f);
    if (!ok) return 0;
    char *end;
    long v = strtol(buf, &end, 10);
    if (end == buf) return 0;
    *out = (int) v;
    return 1;
}

static int watch(const char *path) {
    char dir[PATH_MAX];
    snprintf(dir, sizeof dir, "%s", path);
    char *slash = strrchr(dir, '/');
    if (!slash) return 2;
    const char *name = slash + 1;
    *slash = 0;
    int in = inotify_init1(IN_CLOEXEC);
    if (in < 0 || inotify_add_watch(in, dir, IN_CLOSE_WRITE | IN_MOVED_TO) < 0) {
        perror("muos-colour: inotify");
        return 1;
    }
    int last = INT_MIN, v;
    if (read_value(path, &v) && apply(v) == 0) last = v;
    char ev[4096] __attribute__((aligned(__alignof__(struct inotify_event))));
    for (;;) {
        ssize_t len = read(in, ev, sizeof ev);
        if (len <= 0) {
            if (len < 0 && errno == EINTR) continue;
            return 1;
        }
        int hit = 0;
        for (char *p = ev; p < ev + len;) {
            struct inotify_event *e = (struct inotify_event *) p;
            if (e->len && strcmp(e->name, name) == 0) hit = 1;
            p += sizeof *e + e->len;
        }
        if (hit && read_value(path, &v) && v != last && apply(v) == 0) last = v;
    }
}

int main(int argc, char **argv) {
    if (argc == 3 && strcmp(argv[1], "set") == 0) return apply(atoi(argv[2]));
    if (argc == 3 && strcmp(argv[1], "watch") == 0) return watch(argv[2]);
    fprintf(stderr, "usage: muos-colour watch FILE | set VALUE\n");
    return 2;
}
