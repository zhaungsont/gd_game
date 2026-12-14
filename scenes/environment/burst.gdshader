shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
#include "res://scenes/district/effects/noise.gdshaderinc"

uniform float age = 0.0;
varying vec3 local_point;
void vertex() { local_point = VERTEX; }
void fragment() {
	vec2 p = (local_point.xy+local_point.z*vec2(.67,.3))*5.8 - vec2(.26,2.9)*age;
	float n = fractal(p);
	float swirl = fractal(p*2.3+2.7*n+age);
	float density = dot(VIEW,NORMAL)*.59+swirl*.8+n*.47-.53-age*.34;
	float hot = (.31-age)*2.9+(n-.47)*2.5+(swirl-.5)*1.7;
	vec3 ash = mix(vec3(.018,.014,.011),vec3(.162,.102,.07),n);
	vec3 glow = mix(vec3(.76,.082,.012),vec3(5.7,2.54,.42),smoothstep(.21,1.14,hot));
	ALBEDO = mix(ash,glow,smoothstep(.05,.45,hot));
	ALPHA = smoothstep(-.04,.36,density)*smoothstep(.02,.55,dot(VIEW,NORMAL))*(1.-smoothstep(.55,1.,age))*.84;
}
