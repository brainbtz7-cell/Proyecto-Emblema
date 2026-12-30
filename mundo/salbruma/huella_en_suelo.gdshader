shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;

uniform float reloj = 0.0;
uniform float duracion = 13.0;
varying vec4 marca;

void vertex() {
	marca = INSTANCE_CUSTOM;
}

float ovalo(vec2 p, vec2 centro, vec2 radios, float giro) {
	float c = cos(giro);
	float s = sin(giro);
	vec2 q = p - centro;
	return (length(mat2(vec2(c, s), vec2(-s, c)) * q / radios) - 1.0) * min(radios.x, radios.y);
}

float contorno(vec2 p) {
	float palma = ovalo(p, vec2(0.02, -0.12), vec2(0.28, 0.24), 0.13);
	float dedo_central = ovalo(p, vec2(0.01, 0.17), vec2(0.095, 0.27), -0.03);
	float dedo_exterior = ovalo(p, vec2(0.20, 0.10), vec2(0.080, 0.21), 0.29);
	float dedo_interior = ovalo(p, vec2(-0.185, 0.125), vec2(0.080, 0.23), -0.24);
	return min(min(palma, dedo_central), min(dedo_exterior, dedo_interior));
}

float almohadillas(vec2 p) {
	float palma = ovalo(p, vec2(0.0, -0.145), vec2(0.22, 0.18), 0.0);
	float dedo_izquierdo = ovalo(p, vec2(-0.26, 0.09), vec2(0.088, 0.125), 0.27);
	float dedo_derecho = ovalo(p, vec2(0.26, 0.09), vec2(0.088, 0.125), -0.27);
	float centro_izquierdo = ovalo(p, vec2(-0.093, 0.22), vec2(0.080, 0.13), 0.10);
	float centro_derecho = ovalo(p, vec2(0.093, 0.23), vec2(0.080, 0.13), -0.10);
	return min(min(min(palma, dedo_izquierdo), dedo_derecho), min(centro_izquierdo, centro_derecho));
}

void fragment() {
	vec2 p = vec2(UV.x - 0.5, 0.5 - UV.y);
	p.x *= mix(1.0, -1.0, marca.z);
	float d = marca.w > 1.5 ? almohadillas(p) : contorno(p);
	float borde = max(fwidth(d), 0.009);
	float hueco = 1.0 - smoothstep(-borde, borde, d);
	float reborde = 1.0 - smoothstep(0.0, 0.035, abs(d - 0.012));
	float tiempo = max(0.0, reloj - marca.x);
	float desvanecer = 1.0 - smoothstep(duracion * 0.36, duracion, tiempo);
	vec3 sombra = mix(vec3(0.14, 0.090, 0.054), vec3(0.26, 0.187, 0.108), marca.y);
	vec3 relieve = mix(vec3(0.30, 0.209, 0.121), vec3(0.51, 0.406, 0.245), marca.y);
	ALBEDO = mix(relieve, sombra, hueco);
	ROUGHNESS = 0.96;
	ALPHA = (hueco * 0.34 + (1.0 - hueco) * reborde * 0.21) * desvanecer * min(marca.w, 1.0);
}
