shader_type spatial;
varying vec3 lp; varying vec3 ln; varying vec3 sc; varying vec3 tint;
void vertex(){
	sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	lp = VERTEX*sc; ln = NORMAL; tint = INSTANCE_CUSTOM.rgb;
}
void fragment(){
	vec3 col = tint;
	float u = abs(ln.x) > 0.5 ? lp.z : lp.x;
	float v = lp.y + sc.y*0.5;
	if (abs(ln.y) < 0.5) {
		float wx = step(0.3, fract(u/1.15)) * step(fract(u/1.15), 0.68);
		float wy = step(0.3, fract(v/1.35)) * step(fract(v/1.35), 0.78);
		col = mix(col, vec3(0.10,0.11,0.14), wx*wy);
		col *= mix(0.72, 1.0, smoothstep(0.0, 2.5, v));
	}
	ALBEDO = pow(col, vec3(2.2)); ROUGHNESS = 0.9;
}
