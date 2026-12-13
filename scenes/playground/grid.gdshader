shader_type spatial;

uniform vec4 tint : source_color = vec4(0.38,0.43,0.47,1.0);
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 dist = abs(fract(world.xz - 0.5) - 0.5);
	vec2 width = max(fwidth(world.xz), vec2(0.0001));
	vec2 lines = 1.0 - smoothstep(vec2(0.006), vec2(0.006) + width, dist);
	float fade = 1.0 - smoothstep(0.015, 0.13, max(width.x,width.y));
	ALBEDO = tint.rgb * (1.0 - 0.23 * max(lines.x,lines.y) * fade);
	ROUGHNESS = 0.88;
}
