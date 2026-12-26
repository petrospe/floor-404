shader_type spatial;
render_mode cull_disabled;

uniform sampler2D plaster : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 original : source_color;
uniform bool trim;
uniform float side;
uniform vec3 concrete : source_color = vec3(0.78, 0.77, 0.74);
uniform vec3 graphite : source_color = vec3(0.34, 0.36, 0.37);
varying float height;
varying float depth;

void vertex() {
	height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	depth = VERTEX.z;
}

void fragment() {
	// On shared walls retain the office finish on the opposing face.
	bool service = depth * side >= 0.0;
	if (trim) {
		ALBEDO = service ? vec3(0.047, 0.052, 0.055) : original.rgb;
		METALLIC = 0.15;
		ROUGHNESS = 0.55;
	} else {
		vec3 paint = texture(plaster, UV).rgb;
		float grain = dot(paint, vec3(0.299, 0.587, 0.114));
		vec3 tone = height < 1.122 ? graphite : concrete;
		ALBEDO = service ? tone * (0.50 + grain) : paint * original.rgb;
		ROUGHNESS = 0.82;
	}
}
