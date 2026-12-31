shader_type sky;
uniform vec3 sun_dir = vec3(0.25, 0.22, -0.94);
float hash(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453); }
float noise(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x), mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x), f.y); }
float fbm(vec2 p){ float a=0.5, s=0.0; for(int k=0;k<5;k++){ s+=a*noise(p); p*=2.03; a*=0.5; } return s; }
void sky(){
	float h = max(EYEDIR.y, 0.0);
	vec3 col = mix(vec3(0.96,0.62,0.36), vec3(0.88,0.74,0.62), smoothstep(0.0,0.14,h));
	col = mix(col, vec3(0.45,0.58,0.76), smoothstep(0.12,0.55,h));
	float d = max(dot(EYEDIR, normalize(sun_dir)), 0.0);
	col += vec3(1.0,0.62,0.25)*pow(d,8.0)*0.25 + vec3(1.0,0.85,0.55)*pow(d,120.0)*0.8;
	col += vec3(1.0,0.96,0.85)*smoothstep(0.9993,0.9997,d)*2.0;
	if (EYEDIR.y > 0.01) {
		vec2 uv = EYEDIR.xz / (EYEDIR.y + 0.12);
		float c = smoothstep(0.46,0.82, fbm(uv*vec2(1.2,3.0)));
		vec3 cloud = mix(vec3(0.62,0.52,0.56), vec3(1.0,0.72,0.45), pow(d,3.0)+0.25);
		col = mix(col, cloud, c*0.65*smoothstep(0.01,0.12,h));
	}
	COLOR = col;
}
