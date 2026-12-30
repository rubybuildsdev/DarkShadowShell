#version 440
// The stage of the wallpaper picker (WallPicker.qml): the wallpaper you look at, over the whole screen. The next one comes in
// with a soft slanted edge from the side you go to, both drift a little, and the picture gets darker behind the texts.
// Build: qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 -o wallstage.frag.qsb wallstage.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float t;            // 0: only the old one, 1: only the new one
    float dir;          // 1: from the right, -1: from the left
    float zoom;         // opening
    vec2 sa;            // the parts of the pictures that are seen
    vec2 sb;
    float shade;        // how dark it gets behind the texts
    float mode;         // 0: slanted wipe, 1: ripple from the middle, 2: fade
    float aspect;       // width / height, so the ripple stays round
};
layout(binding = 1) uniform sampler2D a;
layout(binding = 2) uniform sampler2D b;

vec3 pic(sampler2D s, vec2 uv, vec2 sc, float z, float shift) {
    vec2 p = (uv - 0.5) / z;
    p.x += shift;
    return texture(s, 0.5 + clamp(p, -0.5, 0.5) * sc).rgb;
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void main() {
    vec2 uv = qt_TexCoord0;
    vec3 c;
    if (t >= 1.0) c = pic(b, uv, sb, zoom, 0.0);
    else if (t <= 0.0) c = pic(a, uv, sa, zoom, 0.0);
    else {
        float e = 1.0 - t;
        float m;
        if (mode > 1.5) {
            m = t;
        } else if (mode > 0.5) {
            float d = length((uv - 0.5) * vec2(aspect, 1.0));
            float r = t * (0.5 * length(vec2(aspect, 1.0)) + 0.18);
            m = 1.0 - smoothstep(r - 0.18, r, d);
        } else {
            float far = (dir > 0.0 ? 1.0 - uv.x : uv.x) + (uv.y - 0.5) * 0.16;
            m = smoothstep(0.0, 1.0, (t * 1.5 - 0.08 - far) / 0.34);
        }
        c = mix(pic(a, uv, sa, zoom + 0.05 * t, 0.02 * t * dir), pic(b, uv, sb, zoom + 0.07 * e, -0.03 * e * dir), m);
    }
    float low = smoothstep(0.42, 1.0, uv.y), top = 1.0 - smoothstep(0.0, 0.2, uv.y);
    c *= 1.0 - shade * (0.84 * low + 0.42 * top * top);
    c += (hash(gl_FragCoord.xy) - 0.5) / 255.0;
    fragColor = vec4(c, 1.0) * qt_Opacity;
}
