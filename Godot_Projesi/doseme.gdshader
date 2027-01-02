shader_type spatial;
// Tas doseme: dunya koordinatina gore derzli ve hafif lekeli plakalar.
varying vec3 w;
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; }
float h(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float n(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(h(i),h(i+vec2(1,0)),f.x), mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x), f.y); }
void fragment(){
	vec2 p = w.xz / vec2(1.6, 1.1);
	p.x += 0.5 * mod(floor(p.y), 2.0);
	vec2 f = fract(p);
	float derz = step(f.x, 0.02) + step(f.y, 0.03);
	float uzak = clamp(length(VERTEX) / 60.0, 0.0, 1.0);
	vec3 c = vec3(0.56,0.50,0.43) * (0.9 + 0.2*h(floor(p)) * (1.0-uzak));
	c *= 0.85 + 0.3 * n(w.xz*0.35) * n(w.xz*2.3);
	c *= 1.0 - 0.3 * min(derz,1.0) * (1.0-uzak);
	ALBEDO = c;
	ROUGHNESS = 0.92;
}
