shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;

uniform float age = 0.0;
varying vec3 local_point;

void vertex() {
	local_point = VERTEX;
}

void fragment() {
	vec3 p = local_point * 11.0 + vec3(0.0, -age*4.0, 0.0);
	float noise = sin(p.x+sin(p.y*2.0)) * cos(p.z+cos(p.x*1.5)) * sin(p.y);
	float life = age - noise*0.15;
	float rim = smoothstep(0.0, 0.55, dot(VIEW, NORMAL));
	vec3 fire = mix(vec3(5.0, 2.3, 0.37), vec3(2.4, 0.14, 0.014), smoothstep(0.04, 0.39, life));
	ALBEDO = mix(fire,vec3(0.095,0.069,0.052),smoothstep(0.26,0.60,life));
	ALPHA = rim * (1.0 - smoothstep(0.42,1.0,life)) * 0.86;
}
