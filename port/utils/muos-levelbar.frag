#version 450
// SPDX-License-Identifier: MIT
// muos-levelbar-vk.c: the bar, 0xAARRGGBB with straight alpha, one texel per
// pixel from a buffer, faded as a whole
layout(set = 0, binding = 0, std430) readonly buffer Bar { uint px[]; };
layout(push_constant) uniform Push { ivec2 at; int width; float fade; int srgb; };
layout(location = 0) out vec4 colour;
void main() {
    ivec2 p = ivec2(gl_FragCoord.xy) - at;
    vec4 t = unpackUnorm4x8(px[p.y * width + p.x]);
    vec3 rgb = t.zyx;
    if (srgb != 0) rgb = pow(rgb, vec3(2.2));
    colour = vec4(rgb, t.w * fade);
}
