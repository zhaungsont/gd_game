shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float age;
uniform bool patch = false;

void vertex() {
	if (patch) {
		vec3 axis = MODEL_MATRIX[1].xyz;
		vec3 side = normalize(cross(vec3(0.0,1.0,0.0),INV_VIEW_MATRIX[2].xyz));
		vec3 front = cross(side,normalize(axis));
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(side * length(MODEL_MATRIX[0].xyz),0.0),
			vec4(axis,0.0),vec4(front,0.0),MODEL_MATRIX[3]);
	}
}

float hash(vec2 p) {
	return fract(sin(dot(p,vec2(127.1,311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),
		mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}

void fragment() {
	vec2 p=vec2(UV.x*2.0-1.0,1.0-UV.y);
	vec2 flow=vec2(p.x*3.1,p.y*3.7-age*3.7);
	float warp=noise(flow*0.65);
	float curl=noise(flow+2.1*warp)+0.43*noise(flow*2.4);
	float edge=abs(p.x+0.3*(warp-0.5)*p.y);
	float heat=(1.0-edge)*0.61-p.y+0.52*curl-0.35;
	ALBEDO=mix(vec3(2.1,0.079,0.007),vec3(3.6,1.45,0.09),smoothstep(0.03,0.45,heat));
	if (patch) {
		ALBEDO *= vec3(0.88,0.61,0.64);
	}
	ALPHA=(1.0-smoothstep(0.62,1.0,abs(p.x)))*smoothstep(0.0,0.14,heat)*smoothstep(0.0,0.13,p.y)*(1.0-smoothstep(0.86,1.0,p.y));
}
