// SPDX-License-Identifier: MIT
// T2 (M19): smallest GBM + EGL + GLES client: opens the DRM card, makes a
// GLES2 context on a GBM surface, draws and reads back one pixel and
// prints GL_RENDERER/GL_VERSION. Built for armhf to check a 32-bit libmali
// against the running kbase (5.10: g29p1) without a PortMaster port.
//   t2-gbm-gles [/dev/dri/card0]
#include <EGL/egl.h>
#include <EGL/eglext.h>
#include <GLES2/gl2.h>
#include <fcntl.h>
#include <gbm.h>
#include <stdio.h>
#include <unistd.h>

int main(int argc, char **argv)
{
    const char *card = argc > 1 ? argv[1] : "/dev/dri/card0";
    int fd = open(card, O_RDWR | O_CLOEXEC);
    if (fd < 0) { perror(card); return 1; }
    struct gbm_device *gbm = gbm_create_device(fd);
    if (!gbm) { fprintf(stderr, "gbm_create_device failed\n"); return 1; }
    struct gbm_surface *gs = gbm_surface_create(gbm, 64, 64, GBM_FORMAT_XRGB8888,
                                                GBM_BO_USE_RENDERING);
    if (!gs) { fprintf(stderr, "gbm_surface_create failed\n"); return 1; }
    // libmali g29p1 refuses eglGetDisplay(gbm) (EGL_BAD_DISPLAY): the
    // platform call, as SDL2 makes it
    PFNEGLGETPLATFORMDISPLAYEXTPROC gpd =
        (PFNEGLGETPLATFORMDISPLAYEXTPROC)eglGetProcAddress("eglGetPlatformDisplayEXT");
    EGLDisplay dpy = gpd ? gpd(EGL_PLATFORM_GBM_KHR, gbm, NULL)
                         : eglGetDisplay((EGLNativeDisplayType)gbm);
    EGLint major = 0, minor = 0;
    if (!eglInitialize(dpy, &major, &minor)) {
        fprintf(stderr, "eglInitialize failed 0x%x\n", eglGetError()); return 1;
    }
    const EGLint cattr[] = { EGL_SURFACE_TYPE, EGL_WINDOW_BIT, EGL_RED_SIZE, 8,
        EGL_GREEN_SIZE, 8, EGL_BLUE_SIZE, 8, EGL_RENDERABLE_TYPE, EGL_OPENGL_ES2_BIT,
        EGL_NONE };
    EGLConfig cfgs[64];
    EGLint n = 0;
    eglChooseConfig(dpy, cattr, cfgs, 64, &n);
    EGLConfig cfg = NULL;
    for (EGLint i = 0; i < n && !cfg; i++) {
        EGLint id = 0;
        eglGetConfigAttrib(dpy, cfgs[i], EGL_NATIVE_VISUAL_ID, &id);
        if (id == GBM_FORMAT_XRGB8888 || id == GBM_FORMAT_ARGB8888) cfg = cfgs[i];
    }
    if (!cfg && n) cfg = cfgs[0];
    if (!cfg) { fprintf(stderr, "no EGL config\n"); return 1; }
    const EGLint xattr[] = { EGL_CONTEXT_CLIENT_VERSION, 2, EGL_NONE };
    EGLContext ctx = eglCreateContext(dpy, cfg, EGL_NO_CONTEXT, xattr);
    EGLSurface surf = eglCreateWindowSurface(dpy, cfg, (EGLNativeWindowType)gs, NULL);
    if (ctx == EGL_NO_CONTEXT || surf == EGL_NO_SURFACE ||
        !eglMakeCurrent(dpy, surf, surf, ctx)) {
        fprintf(stderr, "context/surface failed 0x%x\n", eglGetError()); return 1;
    }
    glClearColor(0.0f, 1.0f, 0.0f, 1.0f);
    glClear(GL_COLOR_BUFFER_BIT);
    unsigned char px[4] = { 0 };
    glReadPixels(0, 0, 1, 1, GL_RGBA, GL_UNSIGNED_BYTE, px);
    printf("EGL %d.%d\nGL_RENDERER %s\nGL_VERSION %s\npixel %u,%u,%u\n", major, minor,
           (const char *)glGetString(GL_RENDERER), (const char *)glGetString(GL_VERSION),
           px[0], px[1], px[2]);
    eglMakeCurrent(dpy, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
    eglDestroySurface(dpy, surf);
    eglDestroyContext(dpy, ctx);
    eglTerminate(dpy);
    gbm_surface_destroy(gs);
    gbm_device_destroy(gbm);
    close(fd);
    return px[1] == 255 ? 0 : 2;
}
