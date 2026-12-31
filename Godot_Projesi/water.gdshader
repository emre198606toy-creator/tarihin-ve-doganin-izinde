shader_type spatial;
render_mode specular_disabled;
uniform vec3 sun_dir = vec3(0.25, 0.22, -0.94);
varying vec3 wp;
float hash(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453); }
float noise(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x), mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x), f.y); }
float waves(vec2 p){ return noise(p*0.11+TIME*0.25) + 0.5*noise(p*0.31-TIME*0.4) + 0.22*noise(p*0.9+TIME*0.7); }
void vertex(){ wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec3 cam = CAMERA_POSITION_WORLD;
	float dist = length(cam - wp);
	float e = 0.6;
	float h = waves(wp.xz);
	float k = 1.3 / (1.0 + dist*0.004);
	vec3 n = normalize(vec3((h-waves(wp.xz+vec2(e,0)))*k, 1.0, (h-waves(wp.xz+vec2(0,e)))*k));
	vec3 v = normalize(cam - wp);
	float fres = pow(1.0 - max(dot(n,v),0.0), 4.0);
	vec3 deep = vec3(0.0,0.22,0.34);
	vec3 refl = vec3(0.45,0.58,0.68);
	vec3 col = mix(deep, refl, clamp(fres,0.0,0.85));
	float s = max(dot(reflect(-v,n), normalize(sun_dir)), 0.0);
	vec3 glint = vec3(1.0,0.72,0.34)*(pow(s,220.0)*2.6 + pow(s,24.0)*0.35);
	ALBEDO = vec3(0.0);
	EMISSION = col + glint;
}
