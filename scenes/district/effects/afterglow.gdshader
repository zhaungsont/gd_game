shader_type sky;

#include "res://scenes/district/effects/noise.gdshaderinc"

void sky(){
	vec3 dir=EYEDIR;
	vec3 sun=normalize(vec3(1.0,0.205,-0.084));
	float d=length(sun-dir);
	float h=max(0.0,dir.y);
	vec2 p=dir.xz/(0.07+h)*1.55;
	float cl=fractal(p*1.8+fractal(p*0.83));
	float mass=smoothstep(0.33,0.74,cl+0.15*h);
	vec3 clear=mix(vec3(1.63,0.60,0.218),vec3(0.13,0.16,0.25),smoothstep(0.0,0.52,h));
	vec3 cloud=mix(vec3(0.37,0.19,0.128),vec3(0.062,0.055,0.073),mass);
	cloud+=vec3(1.22,0.39,0.10)*pow(1.0-mass,3.0)*exp(-d*1.4);
	vec3 col=mix(clear,cloud,mass*smoothstep(0.012,0.08,h));
	col+=vec3(3.3,0.97,0.19)*exp(-d*6.2)*(1.0-mass*0.78);
	col+=vec3(6.5,3.1,0.55)*exp(-d*19.0);
	col+=vec3(14.0,8.8,4.4)*(1.0-smoothstep(0.016,0.020,d));
	COLOR=mix(vec3(0.105,0.085,0.073),col,smoothstep(-0.17,0.025,dir.y));
}
