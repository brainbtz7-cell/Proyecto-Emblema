shader_type spatial;
render_mode cull_disabled;
uniform vec4 roca : source_color = vec4(0.12, 0.20, 0.23, 1.0);
uniform float tiempo = 0.0;
varying vec3 punto;
void vertex() { punto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float veta = sin(punto.x * 6.3 + sin(punto.y * 5.1) + punto.z * 4.7);
	float grano = fract(sin(dot(floor(punto * 28.0), vec3(17.2, 83.1, 39.4))) * 13821.4);
	float agua = sin(punto.x * 2.4 + sin(punto.z * 2.1 + tiempo * 0.18));
	agua *= sin(punto.z * 2.3 - tiempo * 0.22 + sin(punto.y * 2.0));
	ALBEDO = roca.rgb * (0.88 + veta * 0.07 + grano * 0.13 + pow(max(agua, 0.0), 6.0) * 0.09);
	ROUGHNESS = 0.88;
}
