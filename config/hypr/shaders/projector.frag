#version 300 es
// projector mode: brighten, add contrast/colour, trim magenta, light sharpen. Only on monitor TARGET.
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
uniform int wl_output;
out vec4 fragColor;
const int   TARGET   = 2;
const float GAMMA    = 0.95;                    // below 1 lifts mid-tones (0.87 = about 15 percent brighter)
const float CONTRAST = 1.18;
const float SAT      = 1.10;
const vec3  BALANCE  = vec3(1.00, 0.97, 0.92);  // trims red and blue to fight the pink cast
const float SHARP    = 0.40;                    // 0 = off, 0.6 = strong
void main() {
    vec4 c = texture(tex, v_texcoord);
    if (wl_output == TARGET) {
        vec2 px = 1.0 / vec2(textureSize(tex, 0));
        vec3 blur = (texture(tex, v_texcoord + vec2(px.x, 0.0)).rgb + texture(tex, v_texcoord - vec2(px.x, 0.0)).rgb
                   + texture(tex, v_texcoord + vec2(0.0, px.y)).rgb + texture(tex, v_texcoord - vec2(0.0, px.y)).rgb) * 0.25;
        vec3 col = c.rgb + SHARP * (c.rgb - blur);
        col = pow(clamp(col, 0.0, 1.0), vec3(GAMMA));
        col = (col - 0.5) * CONTRAST + 0.5;
        float l = dot(col, vec3(0.2126, 0.7152, 0.0722));
        col = mix(vec3(l), col, SAT) * BALANCE;
        fragColor = vec4(clamp(col, 0.0, 1.0), c.a);
    } else {
        fragColor = c;
    }
}
