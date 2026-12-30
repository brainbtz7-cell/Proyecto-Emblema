shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform sampler2D color_de_alga : source_color, filter_linear_mipmap_anisotropic;
uniform float altura = 1.0;
uniform float amplitud = 0.2;
uniform float velocidad = 0.55;

void vertex() {
	float raiz_firme = pow(clamp(VERTEX.y / altura, 0.0, 1.0), 1.8);
	float fase = TIME * velocidad + INSTANCE_CUSTOM.r * 6.28318;
	VERTEX.x += sin(fase + VERTEX.y * 2.1) * amplitud * 0.22 * raiz_firme;
	VERTEX.z += cos(fase * 0.83 + VERTEX.y) * amplitud * 0.14 * raiz_firme;
}

void fragment() {
	ALBEDO = texture(color_de_alga, UV).rgb;
	ROUGHNESS = 0.88;
}
