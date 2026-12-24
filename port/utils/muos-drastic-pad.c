/* SPDX-License-Identifier: MIT
 * muos-drastic-pad.so: the left stick also works as the d-pad in DraStic
 * (round 27, the user). Preloaded by muos-drastic after trngaje's
 * advanced_drastic hook, whose input loop calls SDL_PollEvent.
 *
 * DraStic's settings can't say this: the stick already is the "vertical
 * d-pad" (CONTROL_INDEX_VERTICAL_*), which the hook uses in the two layouts
 * turned by 90/270 degrees only; bound to the plain d-pad as well, both act
 * there at once, and rotate_dpad turns the d-pad in every layout. So the
 * stick becomes the d-pad's hat here, unless the layout is a turned one.
 *
 * The layout is read from the hook's own data (nothing exported): its index
 * and the table of layouts, at the addresses of the one build the image
 * ships (build-drastic.sh pins it; SHA-256 ffa77841...). Any other build is
 * recognised by its segment sizes and leaves the events alone.
 */
#define _GNU_SOURCE
#include <SDL2/SDL_events.h>
#include <SDL2/SDL_timer.h>
#include <dlfcn.h>
#include <link.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#define TEXT_SIZE 0x69298u /* the two PT_LOAD memory sizes */
#define DATA_SIZE 0x82dccu
#define LAYOUT_INDEX 0xf2358u /* int */
#define LAYOUT_TABLE 0xf6ff0u /* 72 bytes each, the angle at +56 (u16) */
#define LAYOUT_BYTES 72u
#define LAYOUT_ANGLE 56u
#define LAYOUTS 20u /* one display's slots (1440 bytes) */

#define PRESS 16000 /* of 32767; released below RELEASE */
#define RELEASE 12000

static const char *hook;

static int find_hook(struct dl_phdr_info *info, size_t size, void *data)
{
    const char **base = data;
    int text = 0, writable = 0;
    (void)size;
    if (!info->dlpi_name || !strstr(info->dlpi_name, "libadvdrastic.so")) return 0;
    for (int i = 0; i < info->dlpi_phnum; i++) {
        const ElfW(Phdr) *p = &info->dlpi_phdr[i];
        if (p->p_type != PT_LOAD) continue;
        if (p->p_memsz == TEXT_SIZE) text = 1;
        if (p->p_memsz == DATA_SIZE) writable = 1;
    }
    if (text && writable) *base = (const char *)info->dlpi_addr;
    return 1;
}

static int turned(void)
{
    uint32_t layout;
    uint16_t angle;
    memcpy(&layout, hook + LAYOUT_INDEX, sizeof layout);
    if (layout >= LAYOUTS) return 1;
    memcpy(&angle, hook + LAYOUT_TABLE + layout * LAYOUT_BYTES + LAYOUT_ANGLE, sizeof angle);
    return angle != 0;
}

/* The two directions of one axis, with hysteresis. */
static Uint8 direction(Uint8 now, int value, Uint8 negative, Uint8 positive)
{
    if (value <= -PRESS) return negative;
    if (value >= PRESS) return positive;
    if ((now == negative && value <= -RELEASE) || (now == positive && value >= RELEASE)) return now;
    return 0;
}

int SDL_PollEvent(SDL_Event *event)
{
    static int (*next)(SDL_Event *);
    static int looked;
    static Uint8 pad, x, y, sent; /* the real hat, the stick, the hat DraStic knows */
    static SDL_JoystickID which;
    Uint8 hat;

    if (!next) {
        next = (int (*)(SDL_Event *))dlsym(RTLD_NEXT, "SDL_PollEvent");
        if (!next) return 0;
    }
    if (!looked) {
        looked = 1;
        dl_iterate_phdr(find_hook, &hook);
    }
    if (!event || !hook) return next(event);

    hat = pad;
    if ((x || y) && !turned()) hat |= x | y;
    if (hat != sent) { /* after the event that changed it, or the layout did */
        memset(event, 0, sizeof *event);
        event->jhat.type = SDL_JOYHATMOTION;
        event->jhat.timestamp = SDL_GetTicks();
        event->jhat.which = which;
        event->jhat.value = sent = hat;
        return 1;
    }
    if (!next(event)) return 0;
    if (event->type == SDL_JOYAXISMOTION && event->jaxis.axis <= 1) {
        which = event->jaxis.which;
        if (event->jaxis.axis == 0) x = direction(x, event->jaxis.value, SDL_HAT_LEFT, SDL_HAT_RIGHT);
        else y = direction(y, event->jaxis.value, SDL_HAT_UP, SDL_HAT_DOWN);
    } else if (event->type == SDL_JOYHATMOTION && event->jhat.hat == 0) {
        which = event->jhat.which;
        pad = event->jhat.value;
        if ((x || y) && !turned()) event->jhat.value |= x | y;
        sent = event->jhat.value;
    } else if (event->type == SDL_JOYDEVICEREMOVED && event->jdevice.which == which) {
        pad = x = y = 0; /* no release will come */
    }
    return 1;
}
