shader_type spatial;
render_mode cull_disabled;

uniform sampler2D casing : source_color, filter_linear_mipmap;
uniform sampler2D desktop : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform bool show_desktop = true;
varying float glass;

void vertex() {
    // The ten glass vertices form an isolated, rotated UV island.
    glass = float(UV.x > 0.730 && UV.x < 0.863 && UV.y > 0.542 && UV.y < 0.720);
}

void fragment() {
    ALBEDO = texture(casing, UV).rgb;
    ROUGHNESS = 0.72;
    if (glass > 0.999) {
        vec2 screen = (UV.yx - vec2(0.5425, 0.8625)) / vec2(0.1764, -0.1315);
        vec3 image = texture(desktop, screen).rgb;
        float lines = 1.0 - smoothstep(0.001, 0.003, fwidth(screen.y));
        float scan = 1.0 - lines * 0.045 * (1.0 + cos(screen.y * 240.0 * TAU));
        ALBEDO = vec3(0.008, 0.015, 0.021);
        ROUGHNESS = 0.38;
        EMISSION = show_desktop ? image * scan * 0.95 : vec3(0.0);
    }
}
