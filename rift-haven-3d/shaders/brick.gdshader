// World-space brick / stone / shingle pattern. One shader, many looks:
// change the colours and brick size per material.
shader_type spatial;
render_mode diffuse_lambert_wrap;

uniform vec3 color_a : source_color = vec3(0.55, 0.52, 0.47);
uniform vec3 color_b : source_color = vec3(0.42, 0.40, 0.37);
uniform vec3 mortar : source_color = vec3(0.25, 0.23, 0.21);
uniform vec2 brick = vec2(0.8, 0.4);
uniform float gap = 0.05;

varying vec3 wpos;
varying vec3 wnorm;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = abs(wnorm);
	vec2 uv = n.x > n.z ? wpos.zy : wpos.xy;
	if (n.y > 0.8) {
		uv = wpos.xz;
	}
	uv /= brick;
	float row = floor(uv.y);
	uv.x += mod(row, 2.0) * 0.5;
	vec2 cell = floor(uv);
	vec2 f = fract(uv);
	vec2 g = vec2(gap) / brick;
	vec2 edge = smoothstep(vec2(0.0), g, f) * smoothstep(vec2(0.0), g, 1.0 - f);
	float m = edge.x * edge.y;
	float h = hash(cell);
	vec3 c = mix(color_a, color_b, h) * (0.92 + 0.16 * hash(cell + 7.1));
	ALBEDO = mix(mortar, c, m);
	ROUGHNESS = 0.95;
}
