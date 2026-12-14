shader_type spatial;
render_mode cull_disabled;
#include "res://scenes/district/effects/noise.gdshaderinc"

uniform sampler2D paint : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, filter_linear_mipmap;
uniform sampler2D dirt : repeat_enable, filter_linear_mipmap;
uniform vec4 color : source_color = vec4(1.0);
uniform vec3 lower;
uniform vec3 span;
uniform float seed;
varying vec3 uvw;

void vertex(){
	uvw = (VERTEX - lower) / max(span, vec3(0.001));
}
void fragment(){
	vec3 rgb = texture(paint, UV).rgb * color.rgb;
	vec2 st = vec2(uvw.x + uvw.z * 0.83, uvw.y + uvw.z * 0.28) + seed;
	float flecks = texture(dirt, st * vec2(1.1,0.75)).r;
	float patches = fractal(st * 5.0);
	float grit = field(st * 151.0);
	float mud = smoothstep(0.46, 0.86, patches*0.78 + flecks*0.34 + grit*0.16 + 0.41*pow(1.0-clamp(uvw.y,0.,1.),3.0));
	float scuffs = smoothstep(.72,.9,field(st*vec2(35.,215.))+grit*.14)*smoothstep(.26,.64,patches);
	vec3 faded = mix(rgb, vec3(dot(rgb,vec3(.28,.62,.10))), .21) * .71;
	ALBEDO = mix(faded,vec3(.061,.047,.031) * (.55 + grit),mud*.86) + vec3(.092,.075,.059)*scuffs;
	ROUGHNESS = .73 + mud*.22;
	SPECULAR = .22;
	NORMAL_MAP = texture(relief,UV).rgb;
}
