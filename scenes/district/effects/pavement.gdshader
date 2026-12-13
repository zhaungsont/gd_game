shader_type spatial;
render_mode world_vertex_coords;

#include "res://scenes/district/effects/noise.gdshaderinc"

uniform sampler2D base : source_color, filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D relief : hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D rough_map : filter_linear_mipmap_anisotropic,repeat_enable;
varying vec2 ground;
void vertex(){ground=VERTEX.xz;}
void fragment(){
	vec2 uv=ground/6.8;
	float stain=fractal(ground*vec2(0.39,0.83));
	float pool=smoothstep(0.49,0.62,stain+0.1*field(uv*24.0));
	ALBEDO=texture(base,uv).rgb*mix(0.38,0.135,pool);
	ROUGHNESS=mix(0.86*texture(rough_map,uv).r,0.105,pool);
	NORMAL_MAP=texture(relief,uv).rgb;
	NORMAL_MAP_DEPTH=mix(0.77,0.085,pool);
}
