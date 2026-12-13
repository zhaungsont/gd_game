shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radial = length(p);
	float fleck = fract(sin(dot(floor(UV * 102.0), vec2(19.7, 43.6))) * 4567.53);
	float edge = radial + 0.14 * fleck;
	float hot = (1.0-smoothstep(0.0, 0.76, radial)) * (0.23 + pow(fleck, 7.0));
	ALBEDO = vec3(0.051, 0.012, 0.005) + vec3(2.0, 0.29, 0.03) * hot;
	ALPHA = (1.0 - smoothstep(0.56, 1.0, edge)) * 0.92;
}
