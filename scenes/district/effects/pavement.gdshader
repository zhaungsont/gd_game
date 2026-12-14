shader_type spatial;
render_mode world_vertex_coords;

uniform sampler2D base : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D occlusion : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec2 ground;
void vertex() { ground = VERTEX.xz; }
void fragment() {
	vec2 uv = ground / 5.25;
	ALBEDO = texture(base, uv).rgb * 0.78;
	ROUGHNESS = clamp(texture(rough_map, uv).r, 0.74, 1.0);
	SPECULAR = 0.25;
	AO = texture(occlusion, uv).r;
	NORMAL_MAP = texture(relief, uv).rgb;
	NORMAL_MAP_DEPTH = 0.88;
}
