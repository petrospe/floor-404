shader_type spatial;
render_mode cull_disabled;

uniform sampler2D plaster : source_color, filter_linear_mipmap, repeat_enable;
uniform bool trim = false;
uniform bool door_frame = false;
uniform vec3 ivory : source_color = vec3(0.898, 0.886, 0.851);
uniform vec3 dusty_blue : source_color = vec3(0.471, 0.561, 0.639);
uniform vec3 rail : source_color = vec3(0.251, 0.337, 0.420);
uniform vec3 skirting : source_color = vec3(0.208, 0.271, 0.325);
uniform vec3 casing : source_color = vec3(0.749, 0.773, 0.784);
varying float height;
varying float local_x;

void vertex() {
	height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	local_x = VERTEX.x;
}

void fragment() {
	if (trim) {
		// In the 4 m frame mesh the casing spans x = 1.28 to 2.72.
		bool jamb = door_frame && abs(local_x - 2.0) <= 0.721;
		ALBEDO = jamb ? casing : (height < 0.16 ? skirting : rail);
	} else {
		float grain = dot(texture(plaster, UV).rgb, vec3(0.299, 0.587, 0.114));
		ALBEDO = (height < 1.122 ? dusty_blue : ivory) * (0.50 + grain);
	}
	ROUGHNESS = trim ? 0.58 : 0.83;
}
