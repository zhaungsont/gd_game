shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled;

uniform float intensity;
uniform float phase;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x + 0.00001) + phase;
	float jets = pow(max(0.0, cos(5.0 * a + sin(7.0*a)*0.45)), 4.0);
	float contour = 0.21 + 0.48 * jets + 0.07 * sin(a * 14.0 + 34.0*r);
	float core = 1.0 - smoothstep(0.0, contour + 0.06, r);
	float fringe = pow(max(0.0,1.0-r), 3.0);
	ALBEDO = vec3(1.0,0.27,0.038) * fringe * 2.8 + vec3(4.8,3.8,2.2) * core;
	ALPHA = intensity * clamp(1.7 * core + 1.3 * fringe, 0.0, 1.0);
}
