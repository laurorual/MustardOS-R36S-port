// SPDX-License-Identifier: MIT
// M15: a screen grab through KMS. The panel shows a DRM plane that /dev/fb0
// does not, so upstream's capture (mufbset -g, fb0) is black here. This
// reads the framebuffer the primary plane scans out right now (any program:
// the menu, muxretro, a standalone emulator, a port), exported as a
// dma-buf and mapped read-only, and writes it as an RGB PNG.
//   muos-kmsgrab FILE.png        the plane's picture
// Installed as /opt/muos/frontend/mufbset too: "mufbset -g FILE" is the
// call upstream's web/screen.sh (Remote View) makes; every other mufbset
// option fails (exit 1), as before when the tool was missing.
// Formats: 32 bpp XRGB/ARGB8888, XBGR/ABGR8888 (Vulkan swapchains, e.g.
// DavStation; told apart with GETFB2, kernel 5.7+) and 16 bpp RGB565.
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <png.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>
#include <drm_fourcc.h>
#include <xf86drm.h>
#include <xf86drmMode.h>

static int grab(const char *out) {
    int fd = open("/dev/dri/card0", O_RDWR | O_CLOEXEC);
    if (fd < 0) fd = open("/dev/dri/card0", O_RDONLY | O_CLOEXEC);
    if (fd < 0) { perror("muos-kmsgrab: /dev/dri/card0"); return 1; }
    drmSetClientCap(fd, DRM_CLIENT_CAP_UNIVERSAL_PLANES, 1);
    drmModePlaneRes *res = drmModeGetPlaneResources(fd);
    if (!res) { perror("muos-kmsgrab: planes"); close(fd); return 1; }
    // the first plane on a CRTC with a framebuffer: the primary one here
    // (the VOP lists the primary plane first; cursor/overlays stay off)
    uint32_t fb_id = 0;
    for (uint32_t i = 0; i < res->count_planes && !fb_id; i++) {
        drmModePlane *p = drmModeGetPlane(fd, res->planes[i]);
        if (!p) continue;
        if (p->crtc_id && p->fb_id) fb_id = p->fb_id;
        drmModeFreePlane(p);
    }
    drmModeFreePlaneResources(res);
    if (!fb_id) { fprintf(stderr, "muos-kmsgrab: no plane shows a picture\n"); close(fd); return 1; }
    drmModeFBPtr fb = drmModeGetFB(fd, fb_id);
    if (!fb || !fb->handle) { fprintf(stderr, "muos-kmsgrab: framebuffer %u not readable\n", fb_id); close(fd); return 1; }
    const uint32_t w = fb->width, h = fb->height, pitch = fb->pitch, bpp = fb->bpp;
    if (bpp != 32 && bpp != 16) { fprintf(stderr, "muos-kmsgrab: %u bpp not supported\n", bpp); return 1; }
    // red in the low byte? GETFB has no format; without GETFB2 it is XRGB
    int rb = 2;
    drmModeFB2Ptr fb2 = drmModeGetFB2(fd, fb_id);
    if (fb2) {
        if (fb2->pixel_format == DRM_FORMAT_XBGR8888 || fb2->pixel_format == DRM_FORMAT_ABGR8888) rb = 0;
        drmModeFreeFB2(fb2);
    }
    int dfd = -1;
    if (drmPrimeHandleToFD(fd, fb->handle, O_RDONLY | O_CLOEXEC, &dfd) != 0) {
        perror("muos-kmsgrab: dma-buf export"); return 1;
    }
    const size_t size = (size_t) pitch * h;
    const uint8_t *map = mmap(NULL, size, PROT_READ, MAP_SHARED, dfd, 0);
    if (map == MAP_FAILED) { perror("muos-kmsgrab: mmap"); return 1; }
    // one copy first: the mapping may be uncached, and the next frame may
    // replace it while the PNG is compressed
    uint8_t *rgb = malloc((size_t) w * h * 3);
    uint8_t *row = malloc(pitch);
    if (!rgb || !row) return 1;
    for (uint32_t y = 0; y < h; y++) {
        memcpy(row, map + (size_t) y * pitch, pitch);
        uint8_t *o = rgb + (size_t) y * w * 3;
        for (uint32_t x = 0; x < w; x++) {
            if (bpp == 32) { // little-endian: B G R X, or R G B X (rb 0)
                o[x * 3] = row[x * 4 + rb]; o[x * 3 + 1] = row[x * 4 + 1]; o[x * 3 + 2] = row[x * 4 + 2 - rb];
            } else { // RGB565
                const uint16_t v = (uint16_t) (row[x * 2] | row[x * 2 + 1] << 8);
                const uint8_t r = v >> 11, g = (v >> 5) & 63, b = v & 31;
                o[x * 3] = (uint8_t) (r << 3 | r >> 2); o[x * 3 + 1] = (uint8_t) (g << 2 | g >> 4);
                o[x * 3 + 2] = (uint8_t) (b << 3 | b >> 2);
            }
        }
    }
    munmap((void *) map, size); close(dfd); drmModeFreeFB(fb); close(fd); free(row);
    char tmp[4096];
    snprintf(tmp, sizeof(tmp), "%s.part", out);
    FILE *f = fopen(tmp, "wb");
    if (!f) { perror("muos-kmsgrab: output"); return 1; }
    png_structp png = png_create_write_struct(PNG_LIBPNG_VER_STRING, NULL, NULL, NULL);
    png_infop info = png ? png_create_info_struct(png) : NULL;
    if (!png || !info || setjmp(png_jmpbuf(png))) { fclose(f); unlink(tmp); return 1; }
    png_init_io(png, f);
    png_set_compression_level(png, 3); // speed over size: the dashboard asks often
    png_set_IHDR(png, info, w, h, 8, PNG_COLOR_TYPE_RGB, PNG_INTERLACE_NONE, PNG_COMPRESSION_TYPE_DEFAULT,
                 PNG_FILTER_TYPE_DEFAULT);
    png_write_info(png, info);
    for (uint32_t y = 0; y < h; y++) png_write_row(png, rgb + (size_t) y * w * 3);
    png_write_end(png, NULL);
    png_destroy_write_struct(&png, &info);
    free(rgb);
    if (fclose(f) != 0 || rename(tmp, out) != 0) { unlink(tmp); return 1; }
    return 0;
}

int main(int argc, char **argv) {
    const char *self = strrchr(argv[0], '/');
    self = self ? self + 1 : argv[0];
    if (strcmp(self, "mufbset") == 0) { // upstream's call: mufbset -g FILE
        if (argc == 3 && strcmp(argv[1], "-g") == 0) return grab(argv[2]);
        fprintf(stderr, "mufbset (R35S port): only -g FILE (a KMS grab) is supported\n");
        return 1;
    }
    if (argc != 2) { fprintf(stderr, "usage: muos-kmsgrab FILE.png\n"); return 2; }
    return grab(argv[1]);
}
