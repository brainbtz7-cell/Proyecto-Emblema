shader_type spatial;
render_mode specular_disabled, cull_disabled;
#include "res://shaders/luz_toon.gdshaderinc"
uniform vec3 color : source_color = vec3(.35,.35,.32);
uniform float fase = 0.0;
uniform float amplitud = .03;
void vertex() {
	float peso = UV.y * UV.y;
	VERTEX.x += sin(fase - UV.y * 4.0) * amplitud * peso;
}
void fragment() {
	ALBEDO = color * COLOR.rgb;
	ROUGHNESS = 1.0;
	EMISSION = ALBEDO * .12;
}
