// SPDX-License-Identifier: MIT
// T2 (M19): screenshot of what the display scans out, whatever drew it
// (GLES through SDL's KMSDRM, Vulkan through libmali's VK_KHR_display):
// the framebuffer on the first active CRTC of any card (drmModeGetFB as root), exported
// as a dma-buf and mapped, written as a binary PPM (XRGB8888/ARGB8888 or
// RGB565). An AFBC-compressed buffer would come out as noise.
//   t2-fbgrab OUT.ppm [N]  every Nth pixel (default 1: all) (built and run by t2-swapstat.sh fbgrab)
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <unistd.h>
#include <xf86drm.h>
#include <xf86drmMode.h>

int main(int argc, char **argv) {
    unsigned step = argc == 3 ? (unsigned) atoi(argv[2]) : 1;
    if (argc < 2 || argc > 3 || !step) { fprintf(stderr, "usage: t2-fbgrab OUT.ppm [N]\n"); return 2; }
    // M24: the first card with an active CRTC (card0 is the GPU itself
    // when Panfrost probes before rockchip-drm).
    int fd = -1;
    uint32_t fb_id = 0;
    for (int n = 0; n < 4 && !fb_id; n++) {
        char path[32];
        snprintf(path, sizeof path, "/dev/dri/card%d", n);
        if (fd >= 0) close(fd);
        fd = open(path, O_RDWR | O_CLOEXEC);
        if (fd < 0) continue;
        drmModeRes *res = drmModeGetResources(fd);
        for (int i = 0; res && i < res->count_crtcs && !fb_id; i++) {
            drmModeCrtc *c = drmModeGetCrtc(fd, res->crtcs[i]);
            if (c && c->mode_valid && c->buffer_id) fb_id = c->buffer_id;
            drmModeFreeCrtc(c);
        }
        drmModeFreeResources(res);
    }
    if (!fb_id) { fprintf(stderr, "no active crtc framebuffer\n"); return 1; }
    drmModeFB *fb = drmModeGetFB(fd, fb_id);
    if (!fb || !fb->handle) { fprintf(stderr, "getfb %u: no handle (root?)\n", fb_id); return 1; }
    // XB24/AB24 (libmali's Vulkan WSI): red in the low byte, not blue
    int rgbx = 0;
    drmModeFB2 *fb2 = drmModeGetFB2(fd, fb_id); // kernel >= 5.7
    if (fb2) rgbx = fb2->pixel_format == 0x34324241 || fb2->pixel_format == 0x34324258;
    int dmafd = -1;
    if (drmPrimeHandleToFD(fd, fb->handle, O_RDONLY | O_CLOEXEC, &dmafd)) { perror("prime"); return 1; }
    size_t size = (size_t) fb->pitch * fb->height;
    uint8_t *p = mmap(NULL, size, PROT_READ, MAP_SHARED, dmafd, 0);
    if (p == MAP_FAILED) { perror("mmap"); return 1; }
    FILE *f = fopen(argv[1], "w");
    if (!f) { perror(argv[1]); return 1; }
    fprintf(f, "P6\n%u %u\n255\n", (fb->width + step - 1) / step, (fb->height + step - 1) / step);
    for (uint32_t y = 0; y < fb->height; y += step)
        for (uint32_t x = 0; x < fb->width; x += step) {
            uint8_t rgb[3];
            if (fb->bpp == 16) {
                uint16_t v = ((const uint16_t *) (p + (size_t) y * fb->pitch))[x];
                rgb[0] = (v >> 11) << 3; rgb[1] = ((v >> 5) & 63) << 2; rgb[2] = (v & 31) << 3;
            } else {
                const uint8_t *q = p + (size_t) y * fb->pitch + x * 4; // B G R X
                rgb[0] = q[rgbx ? 0 : 2]; rgb[1] = q[1]; rgb[2] = q[rgbx ? 2 : 0];
            }
            fwrite(rgb, 1, 3, f);
        }
    fclose(f);
    printf("fb %u: %ux%u bpp %u depth %u pitch %u\n", fb_id, fb->width, fb->height, fb->bpp, fb->depth, fb->pitch);
    return 0;
}
