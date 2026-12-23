shader_type spatial;
render_mode cull_disabled;
uniform sampler2D face : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
varying vec3 local;
varying float front;
varying float phase;

void vertex() {
    local = VERTEX;
    front = NORMAL.z;
    phase = dot(MODEL_MATRIX[3].xz, vec2(3.71, 5.19));
}

void fragment() {
    vec2 uv = (vec2(1024.0, 1960.0) + local.xy * vec2(860.0, -860.0)) / 2048.0;
    vec3 paint = texture(face, uv).rgb;
    bool glass = local.z > 0.31 && local.x > 0.364 && local.x < 0.912 && local.y < 1.528;
    float metal = 0.38;
    float rough = 0.43;
    vec3 light = vec3(0.0);
    if (front < 0.9 || local.z < -0.15) {
        paint = vec3(0.055, 0.067, 0.082);
    } else {
        if (glass) {
            rough = 0.23;
            metal = 0.13;
        }
        // Only saturated diode colours emit. Each position has its own cadence.
        float mask = smoothstep(0.16, 0.58, max(paint.g, paint.r) - paint.b);
        vec2 cell = floor(local.xy * 48.0);
        float seed = fract(sin(dot(cell, vec2(13.13, 51.27)) + phase) * 715.3);
        float pulse = smoothstep(0.35, 0.75, sin(TIME * (2.0 + seed * 6.0) + seed * 39.0));
        light = paint * mask * (0.25 + 1.65 * pulse);
    }
    ALBEDO = paint;
    METALLIC = metal;
    ROUGHNESS = rough;
    EMISSION = light;
}
