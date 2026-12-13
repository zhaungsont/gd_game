shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://scenes/district/effects/noise.gdshaderinc"

uniform float shift;
uniform bool flames=false;
void vertex() {
	vec3 y=MODEL_MATRIX[1].xyz;
	vec3 side = cross(vec3(0,1,0), INV_VIEW_MATRIX[2].xyz);
	if (length(side)<0.01) {side=vec3(1,0,0);}
	side=normalize(side);
	MODELVIEW_MATRIX = VIEW_MATRIX*mat4(vec4(side*length(MODEL_MATRIX[0].xyz),0),
		vec4(y,0),vec4(cross(side,normalize(y)),0),MODEL_MATRIX[3]);
}
void fragment() {
	float u=UV.x*2.0-1.0;
	float h=1.0-UV.y;
	float time=TIME*(flames?2.35:0.255)+shift;
	vec2 flow=vec2(u*2.3,h*(flames?3.1:5.1)-time);
	float curl=fractal(flow*0.87);
	float cloud=fractal(flow*1.6+3.0*curl);
	if(flames){
		float shape=0.66-abs(u+0.33*(curl-0.5))*0.79-h+0.84*(cloud-0.49);
		ALBEDO=mix(vec3(2.3,0.095,0.009),vec3(5.1,2.5,0.57),smoothstep(0.01,0.5,shape));
		ALPHA=smoothstep(0.0,0.13,shape)*smoothstep(0.0,0.09,h)*(1.0-smoothstep(0.8,1.0,h));
	}else{
		float bend=h*0.4+0.18*(curl-0.5);
		float fade=smoothstep(0.0,0.08,h)*(1.0-smoothstep(0.53,1.0,h));
		float body=0.13+h*0.49-abs(u-bend+0.36*(curl-0.45))+0.66*(cloud-0.48);
		ALBEDO=mix(vec3(0.042,0.036,0.035),vec3(0.133,0.107,0.089),cloud);
		ALPHA=smoothstep(-0.04,0.18,body)*fade*(0.93-0.30*curl)*(1.0-smoothstep(0.77,1.0,abs(u)));
	}
}
