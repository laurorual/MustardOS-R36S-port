#version 450
// SPDX-License-Identifier: MIT
// muos-levelbar-vk.c: a quad over the whole viewport (the bar's rectangle)
void main() {
    gl_Position = vec4(vec2(gl_VertexIndex & 1, gl_VertexIndex >> 1) * 2.0 - 1.0, 0.0, 1.0);
}
