shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, fog_disabled;

varying float pane_seed;
varying float face;

void vertex() {
	pane_seed = dot(MODEL_MATRIX[3].xz, vec2(0.731, 0.417));
	face = abs(NORMAL.z);
}

vec3 random_cell(vec2 cell) {
	vec3 p = fract(vec3(cell.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.xxy + p.yzz) * p.zyx);
}

// Return the wet silhouette and the bright lower rim separately.
vec2 bead(vec2 p, float radius, float aa) {
	float d = length(p);

	float coverage = 1.0 - smoothstep(radius - aa, radius + aa, d);
	vec2 n = p / radius;
	float rim = smoothstep(0.22, 0.91, n.y - n.x * 0.24);
	float glint = 1.0 - smoothstep(0.05, 0.39, length(n + vec2(0.32, 0.44)));
	return coverage * vec2(1.0, rim + glint);
}

void fragment() {
	// NightGlass is opaque. A small view offset places water behind the inner face.
	// A BoxMesh face occupies one third by one half of the UV atlas.
	vec2 p = UV * vec2(7.8, 3.74) + pane_seed;
	float aa = max(0.0004, 0.5 * length(fwidth(p)));
	p += vec2(-dot(VIEW, TANGENT), dot(VIEW, BINORMAL)) * 0.006;
	vec2 grid = p / 0.054;
	vec3 seed = random_cell(floor(grid));
	vec2 local = (fract(grid) - 0.5 + (seed.xy - 0.5) * 0.72) * 0.054;
	vec2 wet = bead(local, 0.0014 + 0.0045 * seed.z * seed.z, aa) * 0.68;

	// Each vertical lane has its own speed and pauses. Positive UV.y is down.
	float lane = floor(p.x / 0.115);
	vec3 flow = random_cell(vec2(lane, 4.1));
	float t = TIME * (0.32 + flow.x * 0.48) + flow.y * 10.0;
	float fall = t - 0.14 * sin(t * 6.0);
	vec2 g = vec2(p.x / 0.115, p.y / 0.64 - fall);
	vec3 drop = random_cell(floor(g));
	vec2 q = (fract(g) - vec2(0.5, 0.77)) * vec2(0.115, 0.64);
	q.x += (drop.x - 0.5) * 0.076 + 0.003 * sin(p.y * 33.0 + lane);
	float r = 0.004 + drop.y * 0.005;
	vec2 runner = bead(vec2(q.x, q.y * 0.63), r, aa);
	float trail = (1.0 - smoothstep(0.0, r * 0.62, abs(q.x))) *
		smoothstep(-0.31, -0.02, q.y) * (1.0 - smoothstep(-0.01, 0.0, q.y));
	wet = max(wet, runner + vec2(0.32, 0.11) * trail);
	ALBEDO = mix(vec3(0.001, 0.005, 0.006), vec3(0.38, 0.55, 0.57),
		clamp(wet.y / max(wet.x, 0.001), 0.0, 1.0));
	ALPHA = wet.x * 0.72 * face * (1.0 - smoothstep(3.0, 9.0, length(VERTEX)));
}
