shader_type spatial;
render_mode depth_draw_never;
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D mask : filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic;
uniform bool grime = false;
void fragment(){
	vec3 color = texture(paint, UV).rgb;
	float a = texture(mask, UV).r;
	NORMAL_MAP = texture(relief, UV).rgb;
	NORMAL_MAP_DEPTH = grime ? 0.2 : 0.75;
	ROUGHNESS = grime ? 0.34 : 0.55;
	METALLIC = grime ? 0.0 : 0.58;
	ALBEDO = grime ? color * 0.055 : color * 0.6;
	ALPHA = grime ? a * 0.55 * (1.0-smoothstep(0.24,0.5,distance(UV,vec2(0.5)))) : a;
}
