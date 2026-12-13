shader_type spatial;
render_mode world_vertex_coords;
uniform int finish;
uniform float wetness = 0.0;
varying vec3 world_pos;
varying vec3 world_normal;

float hash(vec2 p) {
	vec3 p3 = fract(p.xyx * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void vertex() {
	world_pos = VERTEX;
	world_normal = normalize(NORMAL);
}

void fragment() {
	vec3 n = abs(world_normal);
	vec2 uv = (n.y > 0.7) ? world_pos.xz : vec2(n.x > 0.7 ? world_pos.z : world_pos.x, world_pos.y);
	vec3 base = COLOR.rgb;
	float rough = 0.75;
	float grain = hash(floor(uv*95.0));
	if (finish == 1) {
		// Exterior ceramic tile. Fade grout lines where they get subpixel.
		vec2 cell = uv / (n.y > 0.7 ? vec2(0.34) : vec2(0.225,0.115));
		vec2 dist = abs(fract(cell)-0.5);
		vec2 aa = max(fwidth(cell),vec2(0.01));
		vec2 seam = smoothstep(vec2(0.46)-aa*0.5, vec2(0.46)+aa*0.5,dist);
		float lines = max(seam.x,seam.y) * (1.0-smoothstep(0.15,0.9,max(aa.x,aa.y)));
		base *= 0.93 + hash(floor(cell))*0.13 - 0.32*lines;
		rough = 0.48;
	} else if (finish == 2) {
		EMISSION = base * 1.15;
	} else if (finish == 3) {
		float pool = sin(uv.y*1.87+sin(uv.x*2.2)) * 0.065 + 0.93;
		base *= 0.82 + 0.27*grain + 0.026*sin(uv.x*7.0);
		base *= 1.0 - 0.46*wetness;
		rough = mix(0.9, 0.02 + grain*0.025, wetness*pool);
	} else if (finish == 4) {
		rough = 0.18;
		base *= 0.93 + 0.1 * sin(uv.y*4.0);
	}
	ALBEDO = base;
	ROUGHNESS = rough;
}
