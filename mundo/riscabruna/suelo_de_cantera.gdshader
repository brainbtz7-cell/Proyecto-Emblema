shader_type spatial;

uniform sampler2D tierra : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tierra : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rugosidad_tierra : repeat_enable, filter_linear_mipmap_anisotropic;

varying vec3 terreno;

float grano(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 celda = floor(p);
	vec2 borde = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(grano(celda), grano(celda + vec2(1, 0)), borde.x),
		mix(grano(celda + vec2(0, 1)), grano(celda + vec2(1, 1)), borde.x), borde.y);
}

void vertex() {
	terreno = VERTEX;
}

void fragment() {
	vec2 p = terreno.xz;
	vec2 uv = p * .34;
	float transicion = ruido(p * .31);
	float huella = 1.0 - smoothstep(2.5, 7.6, abs(p.y + sin(p.x * .11) * .65));
	vec3 base = texture(tierra, uv).rgb;
	vec3 polvo = base * vec3(1.13, 1.03, .91);
	vec3 grava = base * vec3(.81, .85, .86);
	ALBEDO = mix(grava, polvo, huella) * mix(.78, 1.13, transicion);
	ROUGHNESS = clamp(texture(rugosidad_tierra, uv).r * .28 + .67, .7, .98);

	// La malla base carece de UV. Construimos el marco de la proyección XZ.
	vec3 eje_x = normalize(mat3(VIEW_MATRIX) * vec3(1, 0, 0));
	vec3 tangente = normalize(eje_x - NORMAL * dot(eje_x, NORMAL));
	vec3 bitangente = normalize(cross(tangente, NORMAL));
	vec3 mapa = texture(normal_tierra, uv).rgb * 2.0 - 1.0;
	mapa.xy *= mix(.58, .25, huella);
	NORMAL = normalize(tangente * mapa.x + bitangente * mapa.y + NORMAL * max(mapa.z, .25));
}
