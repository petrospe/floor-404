shader_type spatial;
uniform int finish = 0;
varying vec2 p;

void vertex() {
	p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float noise_at(vec2 cell) {
	vec3 seed = fract(vec3(cell.xyx) * vec3(0.1031,0.1030,0.0973));
	seed += dot(seed, seed.yzx + 33.33);
	return fract((seed.x + seed.y) * seed.z);
}

void fragment() {
	float fine = 1.0 - smoothstep(0.005,0.032,length(fwidth(p)));
	float speck = noise_at(floor(p * 135.0));
	vec3 base = vec3(0.042,0.05,0.055);
	if (finish == 0) {
		// Speckled rubber gym mats.
		base += vec3(0.13,0.19,0.18)*step(0.91,speck)*fine;
	} else if (finish == 1) {
		vec2 plank = p * vec2(0.55,6.0);
		plank.x += 0.5 * mod(floor(plank.y),2.0);
		float joint = min(fract(plank.x)*8.0,fract(plank.y));
		base = vec3(0.57,0.35,0.18)*(0.85+0.22*noise_at(floor(plank)));
		base *= 1.0 - 0.35*fine*(1.0-smoothstep(0.0,0.025,joint));
		base += 0.025*sin(p.y*260.0+sin(p.x*3.0))*fine;
	} else if (finish == 2) {
		// Match the two court rectangles in local metres.
		vec2 q = abs(vec2(mod(p.x,24.0)-8.0,p.y-56.0));
		float edge = max(q.x-5.8,q.y-6.7);
		float stripe = 1.0-smoothstep(0.035,0.035+max(fwidth(edge),0.002),abs(edge));
		base = mix(vec3(0.04,0.17,0.31),vec3(0.98,0.40,0.075),stripe);
	} else {
		vec2 tile = fract(p*1.65)-0.5;
		float dist = abs(tile.x)+abs(tile.y);
		float band = 1.0-smoothstep(0.025,0.025+fwidth(dist),abs(dist-0.31));
		base = mix(vec3(0.105,0.051,0.15),vec3(0.27,0.14,0.24),band);
	}
	ALBEDO = base*(1.0+(speck-0.5)*0.16*fine);
	ROUGHNESS = finish == 1 ? 0.53 : 0.86;
}
