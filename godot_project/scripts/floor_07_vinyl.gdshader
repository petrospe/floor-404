shader_type spatial;
uniform vec3 tint = vec3(0.52,0.53,0.54);
varying vec2 tile;
void vertex() {
    tile = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz / 0.60;
}
void fragment() {
    vec2 d = abs(fract(tile + 0.5) - 0.5);
    vec2 aa = max(fwidth(tile), vec2(0.0001));
    vec2 seam = 1.0 - smoothstep(vec2(0.0), aa + 0.003, d);
    float grain = fract(sin(dot(floor(tile), vec2(17.31, 51.72))) * 417.1);
    ALBEDO = tint + grain * 0.035 - 0.14 * max(seam.x,seam.y) * (1.0-smoothstep(0.02,0.12,length(aa)));
    ROUGHNESS = 0.59;
}
