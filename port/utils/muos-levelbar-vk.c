// SPDX-License-Identifier: MIT
// muOS R35S port (M19): the volume/brightness bar for Vulkan programs (the
// 5.10 kernel's PPSSPP Vulkan), included by muos-levelbar.c when built with
// -DLEVELBAR_VULKAN. A Vulkan layer (VK_LAYER_MUOS_levelbar, manifest
// muos_levelbar.json) in the same library: the loader finds it through
// vkNegotiateLoaderLayerInterfaceVersion, the only exported Vulkan symbol
// (an exported vkGetInstanceProcAddr would interpose the application's own
// in every preloaded process). While the bar shows, vkQueuePresentKHR
// submits one small render pass over the bar's rectangle of the presented
// image: the bar, drawn once on the CPU per key press (the same theme
// assets and geometry as the GL path), is read from a host buffer and
// blended by the GPU, with the fade as a push constant. Nothing is read back
// and the program never waits for the GPU (v1.3.3: the first version copied
// the rectangle out and back with two waits a frame; Tekken 3 in DavStation
// fell to 82 %). The swapchain gets the colour attachment usage for it.
// Otherwise presents pass straight down.
#include <vulkan/vk_layer.h>
#include <vulkan/vulkan.h>
#include "muos-levelbar-spv.h" // from muos-levelbar.{vert,frag}: build-levelbar.sh shaders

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

// The bar alone as 0xAARRGGBB, straight alpha, r->w pixels a row, redrawn
// only when it changes (*gen counts that). NULL: nothing to draw.
static const uint32_t *bar_image(const int W, const int H, rect_t *r, unsigned *gen) {
    static uint32_t *img;
    static int key[6];
    static size_t cap;
    static unsigned g;
    if (!bar_bounds(W, H, r)) return NULL;
    const size_t n = (size_t) r->w * r->h;
    const int k[6] = {W, H, shown_kind, shown_pct, (int) (fade_now() * 255.0f + 0.5f), (int) as.gen};
    if (!img || memcmp(key, k, sizeof(k)) != 0 || cap < n) {
        // over black and over white: the difference is what the bar lets through
        unsigned char *t = malloc(n * 8);
        uint32_t *to = realloc(img, n * 4);
        if (to) img = to, cap = n;
        if (!t || !to) { free(t); return NULL; }
        memset(t, 0, n * 4);
        memset(t + n * 4, 255, n * 4);
        const region_t black = {t, r->x, r->y, r->w, r->h, 1}, white = {t + n * 4, r->x, r->y, r->w, r->h, 1};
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
        g++;
    }
    *gen = g;
    return img;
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
    rect_t r;
    unsigned gen;
    const uint32_t *img = bar_image(W, H, &r, &gen);
    if (!img) return 0;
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
#define SLOTS 3 // overlay submissions in flight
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
    VKFN(CreateRenderPass);
    VKFN(DestroyRenderPass);
    VKFN(CreateImageView);
    VKFN(DestroyImageView);
    VKFN(CreateFramebuffer);
    VKFN(DestroyFramebuffer);
    VKFN(CreateShaderModule);
    VKFN(DestroyShaderModule);
    VKFN(CreateDescriptorSetLayout);
    VKFN(DestroyDescriptorSetLayout);
    VKFN(CreateDescriptorPool);
    VKFN(DestroyDescriptorPool);
    VKFN(AllocateDescriptorSets);
    VKFN(UpdateDescriptorSets);
    VKFN(CreatePipelineLayout);
    VKFN(DestroyPipelineLayout);
    VKFN(CreateGraphicsPipelines);
    VKFN(DestroyPipeline);
    VKFN(CmdBeginRenderPass);
    VKFN(CmdEndRenderPass);
    VKFN(CmdBindPipeline);
    VKFN(CmdBindDescriptorSets);
    VKFN(CmdPushConstants);
    VKFN(CmdSetViewport);
    VKFN(CmdSetScissor);
    VKFN(CmdDraw);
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
    VKFN(FlushMappedMemoryRanges);
    VKFN(DeviceWaitIdle);
    uint32_t family;
    VkCommandPool pool;
    VkCommandBuffer cb[SLOTS];
    VkFence fence[SLOTS];
    int busy[SLOTS]; // submitted, its fence not waited for yet
    unsigned gen[SLOTS], turn; // the bar_image each slot's buffer part holds
    VkDescriptorSetLayout dsl;
    VkDescriptorPool dpool;
    VkDescriptorSet ds[SLOTS];
    VkPipelineLayout layout;
    VkBuffer buf;
    VkDeviceMemory mem;
    VkDeviceSize part; // bytes per slot
    unsigned char *map;
    int coherent, failed;
} vk;
#undef VKFN

#define MAX_SWAPCHAINS 4
#define MAX_IMAGES 8
static struct {
    VkSwapchainKHR sc;
    VkImage img[MAX_IMAGES];
    VkImageView view[MAX_IMAGES];
    VkFramebuffer fb[MAX_IMAGES];
    VkSemaphore sem[MAX_IMAGES]; // the present waits on it; reused with its image
    VkRenderPass pass;
    VkPipeline pipe;
    uint32_t n;
    VkExtent2D ext;
    int ok, srgb;
} swc[MAX_SWAPCHAINS];

// The caller has made sure the GPU is done with it.
static void swc_release(const int s) {
    for (uint32_t i = 0; i < MAX_IMAGES; i++) {
        if (swc[s].fb[i]) vk.DestroyFramebuffer(vk.dev, swc[s].fb[i], NULL);
        if (swc[s].view[i]) vk.DestroyImageView(vk.dev, swc[s].view[i], NULL);
        if (swc[s].sem[i]) vk.DestroySemaphore(vk.dev, swc[s].sem[i], NULL);
    }
    if (swc[s].pipe) vk.DestroyPipeline(vk.dev, swc[s].pipe, NULL);
    if (swc[s].pass) vk.DestroyRenderPass(vk.dev, swc[s].pass, NULL);
    memset(&swc[s], 0, sizeof(swc[s]));
}

static void vk_release(void) {
    if (!vk.dev) return;
    if (vk.DeviceWaitIdle) vk.DeviceWaitIdle(vk.dev);
    for (int i = 0; i < MAX_SWAPCHAINS; i++) swc_release(i);
    if (vk.buf) vk.DestroyBuffer(vk.dev, vk.buf, NULL);
    if (vk.mem) vk.FreeMemory(vk.dev, vk.mem, NULL);
    for (int i = 0; i < SLOTS; i++)
        if (vk.fence[i]) vk.DestroyFence(vk.dev, vk.fence[i], NULL);
    if (vk.layout) vk.DestroyPipelineLayout(vk.dev, vk.layout, NULL);
    if (vk.dpool) vk.DestroyDescriptorPool(vk.dev, vk.dpool, NULL);
    if (vk.dsl) vk.DestroyDescriptorSetLayout(vk.dev, vk.dsl, NULL);
    if (vk.pool) vk.DestroyCommandPool(vk.dev, vk.pool, NULL);
    vk.buf = VK_NULL_HANDLE, vk.mem = VK_NULL_HANDLE, vk.map = NULL, vk.part = 0;
    vk.layout = VK_NULL_HANDLE, vk.dpool = VK_NULL_HANDLE, vk.dsl = VK_NULL_HANDLE, vk.pool = VK_NULL_HANDLE;
    memset(vk.fence, 0, sizeof(vk.fence));
    memset(vk.busy, 0, sizeof(vk.busy));
    memset(vk.gen, 0, sizeof(vk.gen));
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
    D(BeginCommandBuffer); D(EndCommandBuffer); D(CreateRenderPass); D(DestroyRenderPass);
    D(CreateImageView); D(DestroyImageView); D(CreateFramebuffer); D(DestroyFramebuffer); D(CreateShaderModule);
    D(DestroyShaderModule); D(CreateDescriptorSetLayout); D(DestroyDescriptorSetLayout); D(CreateDescriptorPool);
    D(DestroyDescriptorPool); D(AllocateDescriptorSets); D(UpdateDescriptorSets); D(CreatePipelineLayout);
    D(DestroyPipelineLayout); D(CreateGraphicsPipelines); D(DestroyPipeline); D(CmdBeginRenderPass);
    D(CmdEndRenderPass); D(CmdBindPipeline); D(CmdBindDescriptorSets); D(CmdPushConstants); D(CmdSetViewport);
    D(CmdSetScissor); D(CmdDraw); D(QueueSubmit); D(CreateFence); D(DestroyFence); D(WaitForFences); D(ResetFences);
    D(CreateSemaphore); D(DestroySemaphore); D(CreateBuffer); D(DestroyBuffer); D(GetBufferMemoryRequirements);
    D(AllocateMemory); D(FreeMemory); D(BindBufferMemory); D(MapMemory);
    D(FlushMappedMemoryRanges); D(DeviceWaitIdle);
#undef D
    return VK_SUCCESS;
}

static VKAPI_ATTR void VKAPI_CALL lb_DestroyDevice(VkDevice dev, const VkAllocationCallbacks *a) {
    const PFN_vkDestroyDevice destroy = vk.DestroyDevice;
    if (dev == vk.dev) {
        vk_release();
        vk.dev = VK_NULL_HANDLE;
    }
    if (destroy) destroy(dev, a);
}

static VKAPI_ATTR void VKAPI_CALL lb_GetDeviceQueue(VkDevice dev, uint32_t family, uint32_t index, VkQueue *q) {
    vk.GetDeviceQueue(dev, family, index, q);
    if (dev == vk.dev) vk.family = family; // the program's queues share one family on the Mali-G31
}

static int vk_memory_type(const uint32_t bits, int *coherent) {
    VkPhysicalDeviceMemoryProperties mp;
    vk.GetPhysicalDeviceMemoryProperties(vk.phys, &mp);
    const VkMemoryPropertyFlags want[2] = {
        VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT};
    for (int w = 0; w < 2; w++) {
        for (uint32_t i = 0; i < mp.memoryTypeCount; i++) {
            if (!(bits & (1u << i)) || (mp.memoryTypes[i].propertyFlags & want[w]) != want[w]) continue;
            *coherent = (mp.memoryTypes[i].propertyFlags & VK_MEMORY_PROPERTY_HOST_COHERENT_BIT) != 0;
            return (int) i;
        }
    }
    return -1;
}

// The slot's previous submission is over (at once, unless SLOTS frames are
// still in flight).
static int slot_free(const int i) {
    if (!vk.busy[i]) return 1;
    if (vk.WaitForFences(vk.dev, 1, &vk.fence[i], VK_TRUE, 1000000000ull) != VK_SUCCESS) return 0;
    vk.ResetFences(vk.dev, 1, &vk.fence[i]);
    vk.busy[i] = 0;
    return 1;
}

typedef struct { int32_t x, y, w; float fade; int32_t srgb; } push_t;

// Command buffers, fences and the descriptor and pipeline layouts, once.
static int vk_ready(void) {
    if (vk.failed || !vk.GetPhysicalDeviceMemoryProperties) return 0;
    if (vk.layout) return 1;
    const VkCommandPoolCreateInfo pi = {VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO, NULL,
                                        VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT, vk.family};
    if (vk.CreateCommandPool(vk.dev, &pi, NULL, &vk.pool) != VK_SUCCESS) goto fail;
    const VkCommandBufferAllocateInfo ai = {VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO, NULL, vk.pool,
                                            VK_COMMAND_BUFFER_LEVEL_PRIMARY, SLOTS};
    if (vk.AllocateCommandBuffers(vk.dev, &ai, vk.cb) != VK_SUCCESS) goto fail;
    const VkFenceCreateInfo fi = {VK_STRUCTURE_TYPE_FENCE_CREATE_INFO, NULL, 0};
    for (int i = 0; i < SLOTS; i++) {
        // layer-made dispatchable objects need the loader's dispatch pointer
        if (vk.set_loader_data(vk.dev, vk.cb[i]) != VK_SUCCESS) goto fail;
        if (vk.CreateFence(vk.dev, &fi, NULL, &vk.fence[i]) != VK_SUCCESS) goto fail;
    }
    const VkDescriptorSetLayoutBinding bind = {0, VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 1, VK_SHADER_STAGE_FRAGMENT_BIT, NULL};
    const VkDescriptorSetLayoutCreateInfo di = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO, NULL, 0, 1, &bind};
    if (vk.CreateDescriptorSetLayout(vk.dev, &di, NULL, &vk.dsl) != VK_SUCCESS) goto fail;
    const VkDescriptorPoolSize ps = {VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, SLOTS};
    const VkDescriptorPoolCreateInfo dp = {VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO, NULL, 0, SLOTS, 1, &ps};
    if (vk.CreateDescriptorPool(vk.dev, &dp, NULL, &vk.dpool) != VK_SUCCESS) goto fail;
    VkDescriptorSetLayout l[SLOTS];
    for (int i = 0; i < SLOTS; i++) l[i] = vk.dsl;
    const VkDescriptorSetAllocateInfo da = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO, NULL, vk.dpool, SLOTS, l};
    if (vk.AllocateDescriptorSets(vk.dev, &da, vk.ds) != VK_SUCCESS) goto fail;
    const VkPushConstantRange pr = {VK_SHADER_STAGE_FRAGMENT_BIT, 0, sizeof(push_t)};
    const VkPipelineLayoutCreateInfo li = {VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO, NULL, 0, 1, &vk.dsl, 1, &pr};
    if (vk.CreatePipelineLayout(vk.dev, &li, NULL, &vk.layout) != VK_SUCCESS) goto fail;
    return 1;
fail:
    dbg("vk: overlay resources failed, bar off for this device");
    vk.failed = 1;
    return 0;
}

// A host buffer with SIZE bytes for each slot.
static int vk_buffer(const VkDeviceSize size) {
    if (vk.part >= size) return 1;
    for (int i = 0; i < SLOTS; i++)
        if (!slot_free(i)) return 0;
    if (vk.buf) vk.DestroyBuffer(vk.dev, vk.buf, NULL);
    if (vk.mem) vk.FreeMemory(vk.dev, vk.mem, NULL);
    vk.buf = VK_NULL_HANDLE, vk.mem = VK_NULL_HANDLE, vk.map = NULL, vk.part = 0;
    memset(vk.gen, 0, sizeof(vk.gen));
    const VkDeviceSize part = (size + 255) & ~(VkDeviceSize) 255; // the largest offset alignment allowed
    const VkBufferCreateInfo bi = {VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO, NULL, 0, part * SLOTS,
                                   VK_BUFFER_USAGE_STORAGE_BUFFER_BIT, VK_SHARING_MODE_EXCLUSIVE, 0, NULL};
    if (vk.CreateBuffer(vk.dev, &bi, NULL, &vk.buf) != VK_SUCCESS) goto fail;
    VkMemoryRequirements mr;
    vk.GetBufferMemoryRequirements(vk.dev, vk.buf, &mr);
    const int type = vk_memory_type(mr.memoryTypeBits, &vk.coherent);
    if (type < 0) goto fail;
    const VkMemoryAllocateInfo mi = {VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO, NULL, mr.size, (uint32_t) type};
    if (vk.AllocateMemory(vk.dev, &mi, NULL, &vk.mem) != VK_SUCCESS) goto fail;
    if (vk.BindBufferMemory(vk.dev, vk.buf, vk.mem, 0) != VK_SUCCESS) goto fail;
    void *map;
    if (vk.MapMemory(vk.dev, vk.mem, 0, VK_WHOLE_SIZE, 0, &map) != VK_SUCCESS) goto fail;
    vk.map = map;
    for (int i = 0; i < SLOTS; i++) {
        const VkDescriptorBufferInfo dbi = {vk.buf, part * i, part};
        const VkWriteDescriptorSet w = {VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, NULL, vk.ds[i], 0, 0, 1,
                                        VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, NULL, &dbi, NULL};
        vk.UpdateDescriptorSets(vk.dev, 1, &w, 0, NULL);
    }
    vk.part = part;
    return 1;
fail:
    dbg("vk: no overlay buffer, bar off for this device");
    vk.failed = 1;
    return 0;
}

static VkPipeline make_pipeline(const VkRenderPass pass) {
    VkShaderModule m[2] = {VK_NULL_HANDLE, VK_NULL_HANDLE};
    VkPipeline p = VK_NULL_HANDLE;
    const VkShaderModuleCreateInfo vi = {VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO, NULL, 0, sizeof(spv_vert), spv_vert};
    const VkShaderModuleCreateInfo fi = {VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO, NULL, 0, sizeof(spv_frag), spv_frag};
    if (vk.CreateShaderModule(vk.dev, &vi, NULL, &m[0]) == VK_SUCCESS &&
        vk.CreateShaderModule(vk.dev, &fi, NULL, &m[1]) == VK_SUCCESS) {
        const VkPipelineShaderStageCreateInfo st[2] = {
            {VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO, NULL, 0, VK_SHADER_STAGE_VERTEX_BIT, m[0], "main", NULL},
            {VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO, NULL, 0, VK_SHADER_STAGE_FRAGMENT_BIT, m[1], "main", NULL}};
        const VkPipelineVertexInputStateCreateInfo in = {.sType = VK_STRUCTURE_TYPE_PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO};
        const VkPipelineInputAssemblyStateCreateInfo ia = {
            .sType = VK_STRUCTURE_TYPE_PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO,
            .topology = VK_PRIMITIVE_TOPOLOGY_TRIANGLE_STRIP};
        const VkPipelineViewportStateCreateInfo vp = {.sType = VK_STRUCTURE_TYPE_PIPELINE_VIEWPORT_STATE_CREATE_INFO,
                                                      .viewportCount = 1, .scissorCount = 1};
        const VkPipelineRasterizationStateCreateInfo rs = {
            .sType = VK_STRUCTURE_TYPE_PIPELINE_RASTERIZATION_STATE_CREATE_INFO, .polygonMode = VK_POLYGON_MODE_FILL,
            .cullMode = VK_CULL_MODE_NONE, .frontFace = VK_FRONT_FACE_CLOCKWISE, .lineWidth = 1.0f};
        const VkPipelineMultisampleStateCreateInfo ms = {
            .sType = VK_STRUCTURE_TYPE_PIPELINE_MULTISAMPLE_STATE_CREATE_INFO,
            .rasterizationSamples = VK_SAMPLE_COUNT_1_BIT};
        // colour blended over the image, its alpha left as the program wrote it
        const VkPipelineColorBlendAttachmentState at = {
            VK_TRUE, VK_BLEND_FACTOR_SRC_ALPHA, VK_BLEND_FACTOR_ONE_MINUS_SRC_ALPHA, VK_BLEND_OP_ADD,
            VK_BLEND_FACTOR_ZERO, VK_BLEND_FACTOR_ONE, VK_BLEND_OP_ADD,
            VK_COLOR_COMPONENT_R_BIT | VK_COLOR_COMPONENT_G_BIT | VK_COLOR_COMPONENT_B_BIT | VK_COLOR_COMPONENT_A_BIT};
        const VkPipelineColorBlendStateCreateInfo bl = {.sType = VK_STRUCTURE_TYPE_PIPELINE_COLOR_BLEND_STATE_CREATE_INFO,
                                                        .attachmentCount = 1, .pAttachments = &at};
        const VkDynamicState dyn[2] = {VK_DYNAMIC_STATE_VIEWPORT, VK_DYNAMIC_STATE_SCISSOR};
        const VkPipelineDynamicStateCreateInfo dy = {VK_STRUCTURE_TYPE_PIPELINE_DYNAMIC_STATE_CREATE_INFO, NULL, 0, 2, dyn};
        const VkGraphicsPipelineCreateInfo gi = {
            .sType = VK_STRUCTURE_TYPE_GRAPHICS_PIPELINE_CREATE_INFO, .stageCount = 2, .pStages = st,
            .pVertexInputState = &in, .pInputAssemblyState = &ia, .pViewportState = &vp, .pRasterizationState = &rs,
            .pMultisampleState = &ms, .pColorBlendState = &bl, .pDynamicState = &dy, .layout = vk.layout,
            .renderPass = pass, .basePipelineIndex = -1};
        if (vk.CreateGraphicsPipelines(vk.dev, VK_NULL_HANDLE, 1, &gi, NULL, &p) != VK_SUCCESS) p = VK_NULL_HANDLE;
    }
    for (int i = 0; i < 2; i++)
        if (m[i]) vk.DestroyShaderModule(vk.dev, m[i], NULL);
    return p;
}

// Render pass, pipeline, views, framebuffers and semaphores of a swapchain,
// made with it: the first key press costs no pipeline compile.
static int swc_ready(const int s, const VkFormat format) {
    if (!vk_ready()) return 0;
    const VkAttachmentDescription ad = {0, format, VK_SAMPLE_COUNT_1_BIT, VK_ATTACHMENT_LOAD_OP_LOAD,
                                        VK_ATTACHMENT_STORE_OP_STORE, VK_ATTACHMENT_LOAD_OP_DONT_CARE,
                                        VK_ATTACHMENT_STORE_OP_DONT_CARE, VK_IMAGE_LAYOUT_PRESENT_SRC_KHR,
                                        VK_IMAGE_LAYOUT_PRESENT_SRC_KHR};
    const VkAttachmentReference ar = {0, VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL};
    const VkSubpassDescription sd = {.pipelineBindPoint = VK_PIPELINE_BIND_POINT_GRAPHICS, .colorAttachmentCount = 1,
                                     .pColorAttachments = &ar};
    // after the program's drawing or copy into the image
    const VkSubpassDependency dep = {
        VK_SUBPASS_EXTERNAL, 0, VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT | VK_PIPELINE_STAGE_TRANSFER_BIT,
        VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT, VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT | VK_ACCESS_TRANSFER_WRITE_BIT,
        VK_ACCESS_COLOR_ATTACHMENT_READ_BIT | VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT, 0};
    const VkRenderPassCreateInfo ri = {VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO, NULL, 0, 1, &ad, 1, &sd, 1, &dep};
    if (vk.CreateRenderPass(vk.dev, &ri, NULL, &swc[s].pass) != VK_SUCCESS) return 0;
    if (!(swc[s].pipe = make_pipeline(swc[s].pass))) return 0;
    for (uint32_t i = 0; i < swc[s].n; i++) {
        const VkImageViewCreateInfo vi = {VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO, NULL, 0, swc[s].img[i],
                                          VK_IMAGE_VIEW_TYPE_2D, format, {0, 0, 0, 0}, {VK_IMAGE_ASPECT_COLOR_BIT, 0, 1, 0, 1}};
        const VkSemaphoreCreateInfo si = {VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO, NULL, 0};
        if (vk.CreateImageView(vk.dev, &vi, NULL, &swc[s].view[i]) != VK_SUCCESS) return 0;
        const VkFramebufferCreateInfo fi = {VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO, NULL, 0, swc[s].pass, 1,
                                            &swc[s].view[i], swc[s].ext.width, swc[s].ext.height, 1};
        if (vk.CreateFramebuffer(vk.dev, &fi, NULL, &swc[s].fb[i]) != VK_SUCCESS) return 0;
        if (vk.CreateSemaphore(vk.dev, &si, NULL, &swc[s].sem[i]) != VK_SUCCESS) return 0;
    }
    rect_t r;
    fade_full = 1;
    if (bar_bounds((int) swc[s].ext.width, (int) swc[s].ext.height, &r)) vk_buffer((VkDeviceSize) r.w * r.h * 4);
    fade_full = 0;
    return 1;
}

static VKAPI_ATTR VkResult VKAPI_CALL lb_CreateSwapchainKHR(VkDevice dev, const VkSwapchainCreateInfoKHR *ci,
                                                            const VkAllocationCallbacks *a, VkSwapchainKHR *out) {
    VkSwapchainCreateInfoKHR c = *ci;
    c.imageUsage |= VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT;
    int ok = 1;
    VkResult r = vk.CreateSwapchainKHR(dev, &c, a, out);
    if (r != VK_SUCCESS) {
        ok = (ci->imageUsage & VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT) != 0;
        r = vk.CreateSwapchainKHR(dev, ci, a, out);
    }
    if (r != VK_SUCCESS) return r;
    if (dev != vk.dev) return r;
    for (int i = 0; i < MAX_SWAPCHAINS; i++) {
        if (swc[i].sc) continue;
        swc[i].sc = *out;
        swc[i].ext = ci->imageExtent;
        swc[i].srgb = ci->imageFormat == VK_FORMAT_B8G8R8A8_SRGB || ci->imageFormat == VK_FORMAT_R8G8B8A8_SRGB;
        swc[i].n = MAX_IMAGES;
        swc[i].ok = ok && vk.GetSwapchainImagesKHR(dev, *out, &swc[i].n, swc[i].img) >= VK_SUCCESS && swc[i].n > 0 &&
                    swc_ready(i, ci->imageFormat);
        dbg("vk swapchain %ux%u format %d images %u attachment %d -> bar %d", ci->imageExtent.width,
            ci->imageExtent.height, (int) ci->imageFormat, swc[i].n, ok, swc[i].ok);
        break;
    }
    return r;
}

static VKAPI_ATTR void VKAPI_CALL lb_DestroySwapchainKHR(VkDevice dev, VkSwapchainKHR sc, const VkAllocationCallbacks *a) {
    for (int i = 0; i < MAX_SWAPCHAINS && sc && dev == vk.dev; i++) {
        if (swc[i].sc != sc) continue;
        vk.DeviceWaitIdle(dev); // the program is done with it, a bar may not be
        swc_release(i);
    }
    vk.DestroySwapchainKHR(dev, sc, a);
}

// The bar over image I of swapchain S, after the present's semaphores;
// swc[s].sem[i] is signalled when it is done.
// 1: present waiting on that only; 0: nothing submitted (present as is).
static int vk_overlay(const VkQueue q, const int s, const uint32_t i, const uint32_t nwait, const VkSemaphore *waits) {
    const int W = (int) swc[s].ext.width, H = (int) swc[s].ext.height;
    VkPipelineStageFlags stages[16];
    rect_t r;
    unsigned gen = 0;
    const float fade = fade_now();
    if (nwait > 16 || fade <= 0.0f || vk.failed) return 0;
    fade_full = 1;
    const uint32_t *px = bar_image(W, H, &r, &gen);
    fade_full = 0;
    if (!px) return 0;
    const size_t bytes = (size_t) r.w * r.h * 4;
    const int k = (int) (vk.turn % SLOTS);
    if (!vk_buffer(bytes) || !slot_free(k)) return 0;
    if (vk.gen[k] != gen) {
        memcpy(vk.map + vk.part * k, px, bytes);
        if (!vk.coherent) {
            const VkMappedMemoryRange mr = {VK_STRUCTURE_TYPE_MAPPED_MEMORY_RANGE, NULL, vk.mem, 0, VK_WHOLE_SIZE};
            vk.FlushMappedMemoryRanges(vk.dev, 1, &mr);
        }
        vk.gen[k] = gen;
    }
    const VkCommandBuffer cb = vk.cb[k];
    const VkCommandBufferBeginInfo bi = {VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO, NULL,
                                         VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT, NULL};
    if (vk.BeginCommandBuffer(cb, &bi) != VK_SUCCESS) return 0;
    const VkRect2D area = {{r.x, r.y}, {(uint32_t) r.w, (uint32_t) r.h}};
    const VkRenderPassBeginInfo pb = {VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO, NULL, swc[s].pass, swc[s].fb[i], area, 0, NULL};
    const VkViewport vp = {(float) r.x, (float) r.y, (float) r.w, (float) r.h, 0.0f, 1.0f};
    const push_t push = {r.x, r.y, r.w, fade, swc[s].srgb};
    vk.CmdBeginRenderPass(cb, &pb, VK_SUBPASS_CONTENTS_INLINE);
    vk.CmdBindPipeline(cb, VK_PIPELINE_BIND_POINT_GRAPHICS, swc[s].pipe);
    vk.CmdSetViewport(cb, 0, 1, &vp);
    vk.CmdSetScissor(cb, 0, 1, &area);
    vk.CmdBindDescriptorSets(cb, VK_PIPELINE_BIND_POINT_GRAPHICS, vk.layout, 0, 1, &vk.ds[k], 0, NULL);
    vk.CmdPushConstants(cb, vk.layout, VK_SHADER_STAGE_FRAGMENT_BIT, 0, sizeof(push), &push);
    vk.CmdDraw(cb, 4, 1, 0, 0);
    vk.CmdEndRenderPass(cb);
    if (vk.EndCommandBuffer(cb) != VK_SUCCESS) return 0;
    for (uint32_t w = 0; w < nwait; w++) stages[w] = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
    const VkSubmitInfo si = {VK_STRUCTURE_TYPE_SUBMIT_INFO, NULL, nwait, waits, stages, 1, &cb, 1, &swc[s].sem[i]};
    if (vk.QueueSubmit(q, 1, &si, vk.fence[k]) != VK_SUCCESS) return 0;
    vk.busy[k] = 1;
    vk.turn++;
    return 1;
}

static VKAPI_ATTR VkResult VKAPI_CALL lb_QueuePresentKHR(VkQueue q, const VkPresentInfoKHR *pi) {
    said("vkQueuePresentKHR");
    poll_levels();
    if (visible && !nodraw && vk.dev && pi->swapchainCount == 1) {
        for (int s = 0; s < MAX_SWAPCHAINS; s++) {
            const uint32_t i = pi->pImageIndices[0];
            if (swc[s].sc != pi->pSwapchains[0] || !swc[s].ok || i >= swc[s].n) continue;
            if (vk_overlay(q, s, i, pi->waitSemaphoreCount, pi->pWaitSemaphores)) {
                VkPresentInfoKHR p = *pi;
                p.waitSemaphoreCount = 1;
                p.pWaitSemaphores = &swc[s].sem[i];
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
