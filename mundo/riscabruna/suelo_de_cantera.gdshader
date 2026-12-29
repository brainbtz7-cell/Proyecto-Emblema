shader_type spatial;

varying vec3 terreno;

float grano(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 celda = floor(p);
	vec2 borde = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(grano(celda), grano(celda + vec2(1, 0)), borde.x),
		mix(grano(celda + vec2(0, 1)), grano(celda + vec2(1, 1)), borde.x), borde.y);
}

void vertex() {
	terreno = VERTEX;
}

void fragment() {
	vec2 p = terreno.xz;
	float manchas = ruido(p * 0.24) * 0.64 + ruido(p * 1.4) * 0.36;
	float grava = ruido(p * 11.0);
	float huella = 1.0 - smoothstep(2.8, 6.8, abs(p.y + sin(p.x * .11) * .65));
	vec3 polvo = mix(vec3(.27, .23, .20), vec3(.48, .40, .32), manchas);
	vec3 piedra = mix(vec3(.24, .24, .23), vec3(.39, .37, .34), manchas);
	ALBEDO = mix(piedra, polvo, huella) * mix(.83, 1.13, grava);
	ROUGHNESS = .96;
}
