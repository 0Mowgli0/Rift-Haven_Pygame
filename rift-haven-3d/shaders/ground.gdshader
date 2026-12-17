// Painted-looking town ground: grass, dirt paths and cobblestones.
// The `mask` texture says where paths are (red = dirt, green = cobble);
// colour detail is generated here so it stays crisp up close.
shader_type spatial;
render_mode diffuse_lambert_wrap;

uniform sampler2D mask : filter_linear, repeat_disable;
uniform vec2 origin;  // world XZ of the mask's corner
uniform vec2 size;    // world size covered by the mask

varying vec3 wpos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

vec3 srgb(vec3 c) {
	return pow(c, vec3(2.2));
}

// Voronoi cells: returns the gap to the nearest edge and a per-stone random.
vec2 cobble(vec2 p) {
	vec2 n = floor(p);
	vec2 f = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	vec2 id = vec2(0.0);
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 o = vec2(hash(n + g), hash(n + g + 19.19));
			vec2 r = g + 0.15 + o * 0.7 - f;
			float d = dot(r, r);
			if (d < d1) {
				d2 = d1;
				d1 = d;
				id = n + g;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return vec2(sqrt(d2) - sqrt(d1), hash(id + 3.7));
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wpos.xz;
	vec4 m = texture(mask, (p - origin) / size);
	float n1 = noise(p * 0.35);
	float n2 = noise(p * 2.3);
	float n3 = noise(p * 7.0);

	vec3 grass = mix(srgb(vec3(0.27, 0.52, 0.14)), srgb(vec3(0.47, 0.71, 0.21)), n1);
	grass = mix(grass, srgb(vec3(0.19, 0.42, 0.13)), smoothstep(0.55, 0.85, n2) * 0.6);
	grass *= 0.88 + 0.24 * n3;

	vec3 dirt = mix(srgb(vec3(0.78, 0.52, 0.24)), srgb(vec3(0.91, 0.67, 0.34)), n2) * (0.9 + 0.15 * n3);
	dirt = mix(dirt, srgb(vec3(0.60, 0.39, 0.18)), smoothstep(0.72, 0.9, noise(p * 4.0)) * 0.5);

	vec2 c = cobble(p * 1.4);
	vec3 stone = mix(srgb(vec3(0.45, 0.42, 0.38)), srgb(vec3(0.63, 0.59, 0.53)), c.y) * (0.92 + 0.12 * n3);
	vec3 cob = mix(srgb(vec3(0.22, 0.20, 0.18)), stone, smoothstep(0.03, 0.12, c.x));

	float dm = smoothstep(0.35, 0.65, m.r + (n2 - 0.5) * 0.35);
	float cm = smoothstep(0.35, 0.65, m.g + (n2 - 0.5) * 0.2);
	vec3 col = mix(grass, dirt, dm);
	col = mix(col, cob, cm);

	ALBEDO = col;
	ROUGHNESS = mix(1.0, 0.85, cm);
	SPECULAR = 0.25;
}
