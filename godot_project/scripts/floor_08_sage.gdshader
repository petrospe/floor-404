shader_type spatial;
render_mode cull_disabled;

uniform sampler2D plaster : source_color, filter_linear_mipmap, repeat_enable;
uniform bool is_trim = false;
uniform vec3 upper : source_color = vec3(0.714, 0.749, 0.698);
uniform vec3 lower : source_color = vec3(0.392, 0.463, 0.420);
varying float height;

void vertex() {
	height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	if (is_trim) {
		// The door casing shares a surface with the rail and skirting.
		ALBEDO = height < 0.16 ? vec3(0.065, 0.075, 0.071) : vec3(0.045, 0.055, 0.052);
	} else {
		float grain = dot(texture(plaster, UV).rgb, vec3(0.299, 0.587, 0.114));
		float wear = smoothstep(0.0, 0.85, height);
		ALBEDO = (height < 1.122 ? lower : upper) * (0.50 + grain) * mix(0.82, 1.0, wear);
	}
	ROUGHNESS = 0.83;
}
