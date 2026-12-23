// SPDX-License-Identifier: MIT
// muOS R35S port (M19): the volume/brightness bar for Vulkan programs (the
// 5.10 kernel's PPSSPP Vulkan), included by muos-levelbar.c when built with
// -DLEVELBAR_VULKAN. A Vulkan layer (VK_LAYER_MUOS_levelbar, manifest
// muos_levelbar.json) in the same library: the loader finds it through
// vkNegotiateLoaderLayerInterfaceVersion, the only exported Vulkan symbol
// (an exported vkGetInstanceProcAddr would interpose the application's own
// in every preloaded process). While the bar shows, vkQueuePresentKHR
// copies the bar's rectangle of the presented image to a host buffer, the
// bar is blended over it on the CPU (the same theme assets, geometry and
// fade as the GL path) and copied back before the present; the swapchain
// gets the transfer usages for it. Otherwise presents pass straight down.
#include <vulkan/vk_layer.h>
#include <vulkan/vulkan.h>

// ---- CPU compositing of the bar into a region (px: ow x oh at ox, oy) ----
typedef struct {
    unsigned char *px;
    int ox, oy, ow, oh, bgra;
} region_t;

static void blend(const region_t *g, const int x, const int y, const unsigned char *s, const uint32_t tint,
                  const float alpha) {
    if (x < g->ox || y < g->oy || x >= g->ox + g->ow || y >= g->oy + g->oh) return;
    const float a = s[3] / 255.0f * alpha;
    if (a <= 0.0f) return;
    unsigned char *d = g->px + ((size_t) (y - g->oy) * g->ow + (x - g->ox)) * 4;
    const int r = s[0] * (int) (tint >> 16 & 255) / 255, gg = s[1] * (int) (tint >> 8 & 255) / 255,
              b = s[2] * (int) (tint & 255) / 255;
    const int ri = g->bgra ? 2 : 0, bi = g->bgra ? 0 : 2;
    d[ri] = (unsigned char) (r * a + d[ri] * (1.0f - a) + 0.5f);
    d[1] = (unsigned char) (gg * a + d[1] * (1.0f - a) + 0.5f);
    d[bi] = (unsigned char) (b * a + d[bi] * (1.0f - a) + 0.5f);
}

// SRC (sw x sh RGBA, columns u0..u1 of it) scaled into rect D, nearest.
static void cpu_image(const region_t *g, const unsigned char *src, const int sw, const int sh, const float u0,
                      const float u1, const rect_t d, const uint32_t tint, const float alpha) {
    for (int y = 0; y < d.h; y++) {
        const int sy = (int) ((y + 0.5f) * sh / d.h);
        for (int x = 0; x < d.w; x++) {
            int sx = (int) ((u0 + (u1 - u0) * (x + 0.5f) / d.w) * sw);
            if (sx >= sw) sx = sw - 1;
            blend(g, d.x + x, d.y + y, src + ((size_t) sy * sw + sx) * 4, tint, alpha);
        }
    }
}

static void cpu_fill(const region_t *g, const rect_t d, const uint32_t rgb, const float alpha) {
    static const unsigned char white[4] = {255, 255, 255, 255};
    for (int y = d.y; y < d.y + d.h; y++)
        for (int x = d.x; x < d.x + d.w; x++) blend(g, x, y, white, rgb, alpha);
}

// The rectangle the bar covers in a W x H image (0 = nothing to draw).
static int bar_bounds(const int W, const int H, rect_t *out) {
    if (assets_load()) {
        bar_t b;
        bar_geometry(W, H, &b);
        if (b.fade <= 0.0f) return 0;
        *out = b.panel;
    } else {
        rect_t r[MAX_RECTS];
        uint32_t c[MAX_RECTS];
        const int n = layout(W, H, r, c);
        if (n <= 0) return 0;
        *out = r[0]; // the border rectangle holds the rest
    }
    if (out->x < 0) out->w += out->x, out->x = 0;
    if (out->y < 0) out->h += out->y, out->y = 0;
    if (out->x + out->w > W) out->w = W - out->x;
    if (out->y + out->h > H) out->h = H - out->y;
    return out->w > 0 && out->h > 0;
}

static void cpu_draw_bar(const region_t *g, const int W, const int H) {
    if (assets_load()) {
        bar_t b;
        bar_geometry(W, H, &b);
        cpu_image(g, as.img[b.kind][b.level], as.pw, as.ph, 0.0f, 1.0f, b.panel, 0xFFFFFF, b.fade);
        if (as.round) {
            cpu_image(g, as.track, as.bw, as.bh, 0.0f, 1.0f, b.track, 0xFFFFFF, b.fade);
            slice_t sl[3];
            const int n = fill_slices(b.fill_w, sl);
            for (int i = 0; i < n; i++) {
                const int x0 = (int) ((b.bx + sl[i].dx) * b.sx + 0.5f), x1 = (int) ((b.bx + sl[i].dx + sl[i].dw) * b.sx + 0.5f);
                const rect_t d = {x0, b.track.y, x1 - x0, b.track.h};
                const float u0 = sl[i].sw == 1 ? (sl[i].sx + 0.5f) / as.bw : (float) sl[i].sx / as.bw;
                const float u1 = sl[i].sw == 1 ? u0 : (float) (sl[i].sx + sl[i].sw) / as.bw;
                cpu_image(g, as.fill, as.bw, as.bh, u0, u1, d, 0xFFFFFF, b.fade);
            }
        } else {
            cpu_fill(g, b.track, as.main_rgb, as.main_a / 255.0f * b.fade);
            cpu_fill(g, b.fill, as.active_rgb, as.active_a / 255.0f * b.fade);
        }
        return;
    }
    rect_t r[MAX_RECTS];
    uint32_t c[MAX_RECTS];
    const int n = layout(W, H, r, c);
    const float a = fade_now();
    for (int i = 0; i < n; i++) cpu_fill(g, r[i], c[i], a);
}

// P3 (decision 95): for a program that scans out its own KMS buffers and
// composites its own overlay (DSperate, port/patches/dsperate/0001), looked
// up with dlsym. PX NULL: 1 while the bar is to be shown (call once a
// frame). Else draws it into the W x H canvas (0xAARRGGBB, straight alpha,
// PITCH pixels a row) and gives the covered RECT (x, y, w, h).
int muos_levelbar_canvas(uint32_t *px, const int pitch, const int W, const int H, int rect[4]) {
    if (!px) {
        poll_levels();
        return visible && !nodraw;
    }
    static uint32_t *img;
    static int key[5];
    static size_t cap;
    rect_t r;
    if (!bar_bounds(W, H, &r)) return 0;
    const size_t n = (size_t) r.w * r.h;
    const int k[5] = {W, H, shown_kind, shown_pct, (int) (fade_now() * 255.0f + 0.5f)};
    if (!img || memcmp(key, k, sizeof(k)) != 0 || cap < n) {
        // over black and over white: the difference is what the bar lets through
        unsigned char *t = malloc(n * 8);
        uint32_t *to = realloc(img, n * 4);
        if (to) img = to, cap = n;
        if (!t || !to) { free(t); return 0; }
        memset(t, 0, n * 4);
        memset(t + n * 4, 255, n * 4);
        const region_t black = {t, r.x, r.y, r.w, r.h, 1}, white = {t + n * 4, r.x, r.y, r.w, r.h, 1};
        cpu_draw_bar(&black, W, H);
        cpu_draw_bar(&white, W, H);
        for (size_t i = 0; i < n; i++) {
            const unsigned char *b = t + i * 4, *w = b + n * 4;
            const int a = 255 - (w[1] - b[1]);
            uint32_t c = 0;
            if (a > 0) {
                for (int j = 2; j >= 0; j--) {
                    const int v = b[j] * 255 / a;
                    c = c << 8 | (uint32_t) (v > 255 ? 255 : v);
                }
                c |= (uint32_t) a << 24;
            }
            img[i] = c;
        }
        free(t);
        memcpy(key, k, sizeof(k));
    }
    for (int y = 0; y < r.h; y++) {
        for (int x = 0; x < r.w; x++) {
            const uint32_t c = img[(size_t) y * r.w + x];
            if (c >> 24) px[(size_t) (r.y + y) * pitch + r.x + x] = c;
        }
    }
    rect[0] = r.x, rect[1] = r.y, rect[2] = r.w, rect[3] = r.h;
    said("canvas");
    return 1;
}

// ---- the layer -------------------------------------------------------------
#define VKFN(n) PFN_vk##n n
static struct {
    PFN_vkGetInstanceProcAddr gipa;
    PFN_vkGetDeviceProcAddr gdpa;
    PFN_vkSetDeviceLoaderData set_loader_data;
    VkInstance inst;
    VkPhysicalDevice phys;
    VkDevice dev;
    VKFN(DestroyInstance);
    VKFN(GetPhysicalDeviceMemoryProperties);
    VKFN(DestroyDevice);
    VKFN(GetDeviceQueue);
    VKFN(CreateSwapchainKHR);
    VKFN(DestroySwapchainKHR);
    VKFN(GetSwapchainImagesKHR);
    VKFN(QueuePresentKHR);
    VKFN(CreateCommandPool);
    VKFN(DestroyCommandPool);
    VKFN(AllocateCommandBuffers);
    VKFN(BeginCommandBuffer);
    VKFN(EndCommandBuffer);
    VKFN(CmdPipelineBarrier);
    VKFN(CmdCopyImageToBuffer);
    VKFN(CmdCopyBufferToImage);
    VKFN(QueueSubmit);
    VKFN(CreateFence);
    VKFN(DestroyFence);
    VKFN(WaitForFences);
    VKFN(ResetFences);
    VKFN(CreateSemaphore);
    VKFN(DestroySemaphore);
    VKFN(CreateBuffer);
    VKFN(DestroyBuffer);
    VKFN(GetBufferMemoryRequirements);
    VKFN(AllocateMemory);
    VKFN(FreeMemory);
    VKFN(BindBufferMemory);
    VKFN(MapMemory);
    VKFN(InvalidateMappedMemoryRanges);
    VKFN(FlushMappedMemoryRanges);
    VKFN(DeviceWaitIdle);
    uint32_t family;
    VkCommandPool pool;
    VkCommandBuffer cb[2];
    VkFence fence;
    VkSemaphore sem;
    VkBuffer buf;
    VkDeviceMemory mem;
    VkDeviceSize size;
    void *map;
    int coherent, failed;
} vk;
#undef VKFN

#define MAX_SWAPCHAINS 4
#define MAX_IMAGES 8
static struct {
    VkSwapchainKHR sc;
    VkImage img[MAX_IMAGES];
    uint32_t n;
    VkExtent2D ext;
    int ok, bgra;
} swc[MAX_SWAPCHAINS];

static void vk_release(void) {
    if (!vk.dev) return;
    if (vk.DeviceWaitIdle) vk.DeviceWaitIdle(vk.dev);
    if (vk.buf) vk.DestroyBuffer(vk.dev, vk.buf, NULL);
    if (vk.mem) vk.FreeMemory(vk.dev, vk.mem, NULL);
    if (vk.fence) vk.DestroyFence(vk.dev, vk.fence, NULL);
    if (vk.sem) vk.DestroySemaphore(vk.dev, vk.sem, NULL);
    if (vk.pool) vk.DestroyCommandPool(vk.dev, vk.pool, NULL);
    vk.buf = VK_NULL_HANDLE, vk.mem = VK_NULL_HANDLE, vk.fence = VK_NULL_HANDLE, vk.sem = VK_NULL_HANDLE;
    vk.pool = VK_NULL_HANDLE, vk.map = NULL, vk.size = 0;
}

static void *chain_find(const void *next, const VkStructureType type, const VkLayerFunction fn) {
    for (const VkBaseInStructure *s = next; s; s = s->pNext) {
        if (s->sType != type) continue;
        if (type == VK_STRUCTURE_TYPE_LOADER_INSTANCE_CREATE_INFO && ((const VkLayerInstanceCreateInfo *) s)->function == fn)
            return (void *) s;
        if (type == VK_STRUCTURE_TYPE_LOADER_DEVICE_CREATE_INFO && ((const VkLayerDeviceCreateInfo *) s)->function == fn)
            return (void *) s;
    }
    return NULL;
}

static VKAPI_ATTR VkResult VKAPI_CALL lb_CreateInstance(const VkInstanceCreateInfo *ci, const VkAllocationCallbacks *a,
                                                        VkInstance *out) {
    VkLayerInstanceCreateInfo *c = chain_find(ci->pNext, VK_STRUCTURE_TYPE_LOADER_INSTANCE_CREATE_INFO, VK_LAYER_LINK_INFO);
    if (!c || !c->u.pLayerInfo) return VK_ERROR_INITIALIZATION_FAILED;
    const PFN_vkGetInstanceProcAddr gipa = c->u.pLayerInfo->pfnNextGetInstanceProcAddr;
    c->u.pLayerInfo = c->u.pLayerInfo->pNext;
    const PFN_vkCreateInstance create = (PFN_vkCreateInstance) gipa(VK_NULL_HANDLE, "vkCreateInstance");
    if (!create) return VK_ERROR_INITIALIZATION_FAILED;
    const VkResult r = create(ci, a, out);
    if (r != VK_SUCCESS) return r;
    vk.gipa = gipa;
    vk.inst = *out;
    vk.DestroyInstance = (PFN_vkDestroyInstance) gipa(*out, "vkDestroyInstance");
    vk.GetPhysicalDeviceMemoryProperties =
        (PFN_vkGetPhysicalDeviceMemoryProperties) gipa(*out, "vkGetPhysicalDeviceMemoryProperties");
    said("vkCreateInstance (layer)");
    return VK_SUCCESS;
}

static VKAPI_ATTR void VKAPI_CALL lb_DestroyInstance(VkInstance inst, const VkAllocationCallbacks *a) {
    const PFN_vkDestroyInstance destroy = (PFN_vkDestroyInstance) vk.gipa(inst, "vkDestroyInstance");
    if (inst == vk.inst) vk.inst = VK_NULL_HANDLE;
    if (destroy) destroy(inst, a);
}

static VKAPI_ATTR VkResult VKAPI_CALL lb_CreateDevice(VkPhysicalDevice phys, const VkDeviceCreateInfo *ci,
                                                      const VkAllocationCallbacks *a, VkDevice *out) {
    VkLayerDeviceCreateInfo *c = chain_find(ci->pNext, VK_STRUCTURE_TYPE_LOADER_DEVICE_CREATE_INFO, VK_LAYER_LINK_INFO);
    if (!c || !c->u.pLayerInfo) return VK_ERROR_INITIALIZATION_FAILED;
    const PFN_vkGetInstanceProcAddr gipa = c->u.pLayerInfo->pfnNextGetInstanceProcAddr;
    const PFN_vkGetDeviceProcAddr gdpa = c->u.pLayerInfo->pfnNextGetDeviceProcAddr;
    c->u.pLayerInfo = c->u.pLayerInfo->pNext;
    const PFN_vkCreateDevice create = (PFN_vkCreateDevice) gipa(vk.inst, "vkCreateDevice");
    if (!create) return VK_ERROR_INITIALIZATION_FAILED;
    const VkResult r = create(phys, ci, a, out);
    if (r != VK_SUCCESS) return r;
    const VkLayerDeviceCreateInfo *cb =
        chain_find(ci->pNext, VK_STRUCTURE_TYPE_LOADER_DEVICE_CREATE_INFO, VK_LOADER_DATA_CALLBACK);
    if (vk.dev) vk_release(); // one device at a time (the latest)
    vk.gdpa = gdpa;
    vk.dev = *out;
    vk.phys = phys;
    vk.set_loader_data = cb ? cb->u.pfnSetDeviceLoaderData : NULL;
    vk.failed = !vk.set_loader_data;
    vk.family = 0;
#define D(n) vk.n = (PFN_vk##n) gdpa(*out, "vk" #n)
    D(DestroyDevice); D(GetDeviceQueue); D(CreateSwapchainKHR); D(DestroySwapchainKHR); D(GetSwapchainImagesKHR);
    D(QueuePresentKHR); D(CreateCommandPool); D(DestroyCommandPool); D(AllocateCommandBuffers);
    D(BeginCommandBuffer); D(EndCommandBuffer); D(CmdPipelineBarrier); D(CmdCopyImageToBuffer);
    D(CmdCopyBufferToImage); D(QueueSubmit); D(CreateFence); D(DestroyFence); D(WaitForFences); D(ResetFences);
    D(CreateSemaphore); D(DestroySemaphore); D(CreateBuffer); D(DestroyBuffer); D(GetBufferMemoryRequirements);
    D(AllocateMemory); D(FreeMemory); D(BindBufferMemory); D(MapMemory); D(InvalidateMappedMemoryRanges);
    D(FlushMappedMemoryRanges); D(DeviceWaitIdle);
#undef D
    return VK_SUCCESS;
}

static VKAPI_ATTR void VKAPI_CALL lb_DestroyDevice(VkDevice dev, const VkAllocationCallbacks *a) {
    const PFN_vkDestroyDevice destroy = vk.DestroyDevice;
    if (dev == vk.dev) {
        vk_release();
        memset(swc, 0, sizeof(swc));
        vk.dev = VK_NULL_HANDLE;
    }
    if (destroy) destroy(dev, a);
}

static VKAPI_ATTR void VKAPI_CALL lb_GetDeviceQueue(VkDevice dev, uint32_t family, uint32_t index, VkQueue *q) {
    vk.GetDeviceQueue(dev, family, index, q);
    if (dev == vk.dev) vk.family = family; // the program's queues share one family on the Mali-G31
}

static VKAPI_ATTR VkResult VKAPI_CALL lb_CreateSwapchainKHR(VkDevice dev, const VkSwapchainCreateInfoKHR *ci,
                                                            const VkAllocationCallbacks *a, VkSwapchainKHR *out) {
    VkSwapchainCreateInfoKHR c = *ci;
    c.imageUsage |= VK_IMAGE_USAGE_TRANSFER_SRC_BIT | VK_IMAGE_USAGE_TRANSFER_DST_BIT;
    int ok = 1;
    VkResult r = vk.CreateSwapchainKHR(dev, &c, a, out);
    if (r != VK_SUCCESS) {
        ok = 0;
        r = vk.CreateSwapchainKHR(dev, ci, a, out);
    }
    if (r != VK_SUCCESS) return r;
    const int bgra = ci->imageFormat == VK_FORMAT_B8G8R8A8_UNORM || ci->imageFormat == VK_FORMAT_B8G8R8A8_SRGB;
    const int rgba = ci->imageFormat == VK_FORMAT_R8G8B8A8_UNORM || ci->imageFormat == VK_FORMAT_R8G8B8A8_SRGB;
    for (int i = 0; i < MAX_SWAPCHAINS; i++) {
        if (swc[i].sc) continue;
        swc[i].sc = *out;
        swc[i].ext = ci->imageExtent;
        swc[i].bgra = bgra;
        swc[i].n = MAX_IMAGES;
        swc[i].ok = ok && (bgra || rgba) &&
                    vk.GetSwapchainImagesKHR(dev, *out, &swc[i].n, swc[i].img) >= VK_SUCCESS && swc[i].n > 0;
        dbg("vk swapchain %ux%u format %d images %u transfer %d -> bar %d", ci->imageExtent.width,
            ci->imageExtent.height, (int) ci->imageFormat, swc[i].n, ok, swc[i].ok);
        break;
    }
    return r;
}

static VKAPI_ATTR void VKAPI_CALL lb_DestroySwapchainKHR(VkDevice dev, VkSwapchainKHR sc, const VkAllocationCallbacks *a) {
    for (int i = 0; i < MAX_SWAPCHAINS; i++)
        if (swc[i].sc == sc) memset(&swc[i], 0, sizeof(swc[i]));
    vk.DestroySwapchainKHR(dev, sc, a);
}

static int vk_memory_type(const uint32_t bits, int *coherent) {
    VkPhysicalDeviceMemoryProperties mp;
    vk.GetPhysicalDeviceMemoryProperties(vk.phys, &mp);
    const VkMemoryPropertyFlags want[2] = {
        VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT | VK_MEMORY_PROPERTY_HOST_CACHED_BIT,
        VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT};
    for (int w = 0; w < 2; w++) {
        for (uint32_t i = 0; i < mp.memoryTypeCount; i++) {
            if (!(bits & (1u << i)) || (mp.memoryTypes[i].propertyFlags & want[w]) != want[w]) continue;
            *coherent = (mp.memoryTypes[i].propertyFlags & VK_MEMORY_PROPERTY_HOST_COHERENT_BIT) != 0;
            return (int) i;
        }
    }
    return -1;
}

// Command pool, buffers, fence, semaphore and a host buffer of SIZE bytes.
static int vk_ready(const VkDeviceSize size) {
    if (vk.failed || !vk.GetPhysicalDeviceMemoryProperties) return 0;
    if (!vk.pool) {
        const VkCommandPoolCreateInfo pi = {VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO, NULL,
                                            VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT, vk.family};
        const VkCommandBufferAllocateInfo ai = {VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO, NULL, VK_NULL_HANDLE,
                                                VK_COMMAND_BUFFER_LEVEL_PRIMARY, 2};
        const VkFenceCreateInfo fi = {VK_STRUCTURE_TYPE_FENCE_CREATE_INFO, NULL, 0};
        const VkSemaphoreCreateInfo si = {VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO, NULL, 0};
        VkCommandBufferAllocateInfo a = ai;
        if (vk.CreateCommandPool(vk.dev, &pi, NULL, &vk.pool) != VK_SUCCESS) goto fail;
        a.commandPool = vk.pool;
        if (vk.AllocateCommandBuffers(vk.dev, &a, vk.cb) != VK_SUCCESS) goto fail;
        // layer-made dispatchable objects need the loader's dispatch pointer
        if (vk.set_loader_data(vk.dev, vk.cb[0]) != VK_SUCCESS || vk.set_loader_data(vk.dev, vk.cb[1]) != VK_SUCCESS)
            goto fail;
        if (vk.CreateFence(vk.dev, &fi, NULL, &vk.fence) != VK_SUCCESS) goto fail;
        if (vk.CreateSemaphore(vk.dev, &si, NULL, &vk.sem) != VK_SUCCESS) goto fail;
    }
    if (vk.size < size) {
        if (vk.buf) vk.DestroyBuffer(vk.dev, vk.buf, NULL);
        if (vk.mem) vk.FreeMemory(vk.dev, vk.mem, NULL);
        vk.buf = VK_NULL_HANDLE, vk.mem = VK_NULL_HANDLE, vk.map = NULL, vk.size = 0;
        const VkBufferCreateInfo bi = {VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO, NULL, 0, size,
                                       VK_BUFFER_USAGE_TRANSFER_SRC_BIT | VK_BUFFER_USAGE_TRANSFER_DST_BIT,
                                       VK_SHARING_MODE_EXCLUSIVE, 0, NULL};
        if (vk.CreateBuffer(vk.dev, &bi, NULL, &vk.buf) != VK_SUCCESS) goto fail;
        VkMemoryRequirements mr;
        vk.GetBufferMemoryRequirements(vk.dev, vk.buf, &mr);
        const int type = vk_memory_type(mr.memoryTypeBits, &vk.coherent);
        if (type < 0) goto fail;
        const VkMemoryAllocateInfo mi = {VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO, NULL, mr.size, (uint32_t) type};
        if (vk.AllocateMemory(vk.dev, &mi, NULL, &vk.mem) != VK_SUCCESS) goto fail;
        if (vk.BindBufferMemory(vk.dev, vk.buf, vk.mem, 0) != VK_SUCCESS) goto fail;
        if (vk.MapMemory(vk.dev, vk.mem, 0, VK_WHOLE_SIZE, 0, &vk.map) != VK_SUCCESS) goto fail;
        vk.size = size;
    }
    return 1;
fail:
    dbg("vk: overlay resources failed, bar off for this device");
    vk.failed = 1;
    return 0;
}

static void image_barrier(const VkCommandBuffer cb, const VkImage img, const VkImageLayout from, const VkImageLayout to,
                          const VkAccessFlags src_access, const VkAccessFlags dst_access,
                          const VkPipelineStageFlags src_stage, const VkPipelineStageFlags dst_stage) {
    const VkImageMemoryBarrier b = {VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER, NULL, src_access, dst_access, from, to,
                                    VK_QUEUE_FAMILY_IGNORED, VK_QUEUE_FAMILY_IGNORED, img,
                                    {VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1}};
    vk.CmdPipelineBarrier(cb, src_stage, dst_stage, 0, 0, NULL, 0, NULL, 1, &b);
}

// Read the bar's rectangle of IMG (waiting on the present's semaphores),
// blend the bar, write it back; vk.sem is signalled when it is done.
// 1: present waiting on vk.sem only; 0: nothing submitted (present as is).
static int vk_overlay(const VkQueue q, const int s, const VkImage img, const uint32_t nwait, const VkSemaphore *waits) {
    const int W = (int) swc[s].ext.width, H = (int) swc[s].ext.height;
    rect_t r;
    if (!bar_bounds(W, H, &r) || !vk_ready((VkDeviceSize) r.w * r.h * 4)) return 0;
    VkPipelineStageFlags stages[16];
    if (nwait > 16) return 0;
    for (uint32_t i = 0; i < nwait; i++) stages[i] = VK_PIPELINE_STAGE_TRANSFER_BIT;
    const VkCommandBufferBeginInfo bi = {VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO, NULL,
                                         VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT, NULL};
    const VkBufferImageCopy copy = {0, 0, 0, {VK_IMAGE_ASPECT_COLOR_BIT, 0, 0, 1}, {r.x, r.y, 0},
                                    {(uint32_t) r.w, (uint32_t) r.h, 1}};
    // 1: image -> buffer, after the program's rendering
    VkCommandBuffer cb = vk.cb[0];
    vk.BeginCommandBuffer(cb, &bi);
    image_barrier(cb, img, VK_IMAGE_LAYOUT_PRESENT_SRC_KHR, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL,
                  VK_ACCESS_MEMORY_WRITE_BIT | VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT, VK_ACCESS_TRANSFER_READ_BIT,
                  VK_PIPELINE_STAGE_ALL_COMMANDS_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT);
    vk.CmdCopyImageToBuffer(cb, img, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, vk.buf, 1, &copy);
    const VkBufferMemoryBarrier hb = {VK_STRUCTURE_TYPE_BUFFER_MEMORY_BARRIER, NULL, VK_ACCESS_TRANSFER_WRITE_BIT,
                                      VK_ACCESS_HOST_READ_BIT, VK_QUEUE_FAMILY_IGNORED, VK_QUEUE_FAMILY_IGNORED,
                                      vk.buf, 0, VK_WHOLE_SIZE};
    vk.CmdPipelineBarrier(cb, VK_PIPELINE_STAGE_TRANSFER_BIT, VK_PIPELINE_STAGE_HOST_BIT, 0, 0, NULL, 1, &hb, 0, NULL);
    vk.EndCommandBuffer(cb);
    VkSubmitInfo si = {VK_STRUCTURE_TYPE_SUBMIT_INFO, NULL, nwait, waits, stages, 1, &cb, 0, NULL};
    if (vk.QueueSubmit(q, 1, &si, vk.fence) != VK_SUCCESS) return 0;
    // from here the program's semaphores are consumed: always signal vk.sem
    const int read = vk.WaitForFences(vk.dev, 1, &vk.fence, VK_TRUE, 1000000000ull) == VK_SUCCESS;
    vk.ResetFences(vk.dev, 1, &vk.fence);
    const VkMappedMemoryRange mr = {VK_STRUCTURE_TYPE_MAPPED_MEMORY_RANGE, NULL, vk.mem, 0, VK_WHOLE_SIZE};
    if (read) {
        if (!vk.coherent) vk.InvalidateMappedMemoryRanges(vk.dev, 1, &mr);
        const region_t g = {vk.map, r.x, r.y, r.w, r.h, swc[s].bgra};
        cpu_draw_bar(&g, W, H);
        if (!vk.coherent) vk.FlushMappedMemoryRanges(vk.dev, 1, &mr);
    }
    // 2: buffer -> image, back to the present layout
    cb = vk.cb[1];
    vk.BeginCommandBuffer(cb, &bi);
    if (read) {
        image_barrier(cb, img, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL,
                      VK_ACCESS_TRANSFER_READ_BIT, VK_ACCESS_TRANSFER_WRITE_BIT, VK_PIPELINE_STAGE_TRANSFER_BIT,
                      VK_PIPELINE_STAGE_TRANSFER_BIT);
        vk.CmdCopyBufferToImage(cb, vk.buf, img, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, 1, &copy);
        image_barrier(cb, img, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL, VK_IMAGE_LAYOUT_PRESENT_SRC_KHR,
                      VK_ACCESS_TRANSFER_WRITE_BIT, 0, VK_PIPELINE_STAGE_TRANSFER_BIT,
                      VK_PIPELINE_STAGE_BOTTOM_OF_PIPE_BIT);
    } else {
        image_barrier(cb, img, VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL, VK_IMAGE_LAYOUT_PRESENT_SRC_KHR,
                      VK_ACCESS_TRANSFER_READ_BIT, 0, VK_PIPELINE_STAGE_TRANSFER_BIT,
                      VK_PIPELINE_STAGE_BOTTOM_OF_PIPE_BIT);
    }
    vk.EndCommandBuffer(cb);
    si = (VkSubmitInfo) {VK_STRUCTURE_TYPE_SUBMIT_INFO, NULL, 0, NULL, NULL, 1, &cb, 1, &vk.sem};
    const VkResult sr = vk.QueueSubmit(q, 1, &si, vk.fence);
    // cb[1] is recorded again next frame: wait for it (only while the bar shows)
    if (sr == VK_SUCCESS) {
        vk.WaitForFences(vk.dev, 1, &vk.fence, VK_TRUE, 1000000000ull);
        vk.ResetFences(vk.dev, 1, &vk.fence);
    }
    return sr == VK_SUCCESS;
}

static VKAPI_ATTR VkResult VKAPI_CALL lb_QueuePresentKHR(VkQueue q, const VkPresentInfoKHR *pi) {
    said("vkQueuePresentKHR");
    poll_levels();
    if (visible && !nodraw && vk.dev && pi->swapchainCount >= 1) {
        for (int s = 0; s < MAX_SWAPCHAINS; s++) {
            if (swc[s].sc != pi->pSwapchains[0] || !swc[s].ok || pi->pImageIndices[0] >= swc[s].n) continue;
            if (vk_overlay(q, s, swc[s].img[pi->pImageIndices[0]], pi->waitSemaphoreCount, pi->pWaitSemaphores)) {
                VkPresentInfoKHR p = *pi;
                p.waitSemaphoreCount = 1;
                p.pWaitSemaphores = &vk.sem;
                return vk.QueuePresentKHR(q, &p);
            }
            break;
        }
    }
    return vk.QueuePresentKHR(q, pi);
}

static PFN_vkVoidFunction lb_device_fn(const char *name) {
#define F(n) if (!strcmp(name, "vk" #n)) return (PFN_vkVoidFunction) lb_##n
    F(DestroyDevice); F(GetDeviceQueue); F(CreateSwapchainKHR); F(DestroySwapchainKHR); F(QueuePresentKHR);
#undef F
    return NULL;
}

static VKAPI_ATTR PFN_vkVoidFunction VKAPI_CALL lb_GetDeviceProcAddr(VkDevice dev, const char *name);
static VKAPI_ATTR PFN_vkVoidFunction VKAPI_CALL lb_GetInstanceProcAddr(VkInstance inst, const char *name) {
#define F(n) if (!strcmp(name, "vk" #n)) return (PFN_vkVoidFunction) lb_##n
    F(GetInstanceProcAddr); F(GetDeviceProcAddr); F(CreateInstance); F(DestroyInstance); F(CreateDevice);
#undef F
    const PFN_vkVoidFunction f = lb_device_fn(name);
    if (f) return f;
    return vk.gipa ? vk.gipa(inst, name) : NULL;
}

static VKAPI_ATTR PFN_vkVoidFunction VKAPI_CALL lb_GetDeviceProcAddr(VkDevice dev, const char *name) {
    if (!strcmp(name, "vkGetDeviceProcAddr")) return (PFN_vkVoidFunction) lb_GetDeviceProcAddr;
    const PFN_vkVoidFunction f = lb_device_fn(name);
    if (f) return f;
    return vk.gdpa ? vk.gdpa(dev, name) : NULL;
}

VKAPI_ATTR VkResult VKAPI_CALL vkNegotiateLoaderLayerInterfaceVersion(VkNegotiateLayerInterface *v) {
    if (!v || v->sType != LAYER_NEGOTIATE_INTERFACE_STRUCT) return VK_ERROR_INITIALIZATION_FAILED;
    if (v->loaderLayerInterfaceVersion > 2) v->loaderLayerInterfaceVersion = 2;
    if (v->loaderLayerInterfaceVersion < 2) return VK_ERROR_INITIALIZATION_FAILED;
    v->pfnGetInstanceProcAddr = lb_GetInstanceProcAddr;
    v->pfnGetDeviceProcAddr = lb_GetDeviceProcAddr;
    v->pfnGetPhysicalDeviceProcAddr = NULL;
    return VK_SUCCESS;
}
