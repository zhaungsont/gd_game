float hash(vec2 p) {
	vec3 s = fract(p.xyx*vec3(0.1031,0.1030,0.0973));
	s += dot(s,s.yzx+33.33);
	return fract((s.x+s.y)*s.z);
}
float field(vec2 p) {
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
float fractal(vec2 p) {
	float n=0.0;
	float weight=0.5;
	for (int i=0;i<5;i++){
		n+=weight*field(p);
		p=mat2(vec2(1.64,-1.2),vec2(1.2,1.64))*p+vec2(3.2,9.7);
		weight*=0.5;
	}
	return n;
}
