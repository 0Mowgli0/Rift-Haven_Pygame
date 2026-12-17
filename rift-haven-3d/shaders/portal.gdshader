// Swirling rift-portal surface, drawn on a quad inside the portal frame.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;

uniform vec3 color_a : source_color = vec3(0.9, 0.3, 0.1);
uniform vec3 color_b : source_color = vec3(1.0, 0.75, 0.3);
uniform float stars = 0.0;
uniform float speed = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float r = length(uv);
	float a = atan(uv.y, uv.x);
	float t = TIME * speed;
	float swirl = sin(a * 3.0 + r * 9.0 - t * 2.2) * 0.5 + 0.5;
	float swirl2 = sin(a * 5.0 - r * 14.0 + t * 1.3) * 0.5 + 0.5;
	vec3 col = mix(color_a, color_b, swirl * 0.75 + swirl2 * 0.25);
	col *= 0.55 + 0.9 * smoothstep(1.0, 0.0, r);
	col += color_b * pow(max(1.0 - r, 0.0), 3.0) * 1.2;
	if (stars > 0.5) {
		vec2 g = floor(UV * 46.0);
		float s = step(0.965, hash(g)) * (0.5 + 0.5 * sin(t * 3.0 + hash(g + 4.0) * 30.0));
		col += vec3(s) * 1.5;
	}
	ALBEDO = col * 1.4;
	ALPHA = smoothstep(1.0, 0.9, r);
}
