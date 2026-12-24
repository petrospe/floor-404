shader_type spatial;
uniform vec3 tint : source_color;
uniform sampler2D fibres : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec2 world_uv;
void vertex() {
    world_uv = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
void fragment() {
    float grain = texture(fibres, world_uv * 0.5).r;
    ALBEDO = tint * (0.76 + 1.8 * grain);
    ROUGHNESS = 0.97;
    SPECULAR = 0.15;
}
