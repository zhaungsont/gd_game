shader_type spatial;
render_mode world_vertex_coords;

uniform sampler2D aggregate : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 dye : source_color = vec3(0.84, 0.81, 0.70);
varying vec2 pavement;

void vertex() {
	pavement = VERTEX.xz;
}
void fragment() {
	vec3 grain = texture(aggregate, pavement / 5.25).rgb;
	float coverage = smoothstep(0.018, 0.095, grain.r);
	ALBEDO = mix(grain * 0.40, dye * (0.69 + grain * 1.05), coverage);
	ROUGHNESS = 0.85;
}
