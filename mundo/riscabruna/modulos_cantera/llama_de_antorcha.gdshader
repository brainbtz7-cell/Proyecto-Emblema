shader_type spatial;

uniform sampler2D color_antorcha : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normales : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D rugosidad : filter_linear_mipmap_anisotropic;
uniform sampler2D metal : filter_linear_mipmap_anisotropic;
uniform float inicio_llama = 0.99;
uniform float emision_llama = 1.25;
instance uniform float fase_de_llama = 0.0;
varying float altura;

void vertex() {
	altura = VERTEX.y;
	float t = TIME + fase_de_llama;
	float punta = smoothstep(1.07, 1.90, altura);
	vec3 deriva = vec3(
		sin(t * 3.82) * .087 + sin(t * 7.13 + .54) * .035,
		sin(t * 5.76 + .91) * .036 + sin(t * 8.13) * .019,
		sin(t * 4.41 + 1.38) * .069 + sin(t * 6.91 + .28) * .038
	);
	VERTEX += deriva * punta;
}

void fragment() {
	vec3 base = texture(color_antorcha, UV).rgb;
	float calor = smoothstep(.12, .52, base.r) * smoothstep(.07, .25, base.r - base.b);
	float llama = calor * smoothstep(inicio_llama, inicio_llama + .15, altura);
	ALBEDO = base;
	NORMAL_MAP = texture(normales, UV).rgb;
	NORMAL_MAP_DEPTH = .65;
	ROUGHNESS = mix(.53, .93, texture(rugosidad, UV).r);
	METALLIC = texture(metal, UV).r * (1.0 - llama) * .37;
	EMISSION = base * llama * emision_llama;
}
