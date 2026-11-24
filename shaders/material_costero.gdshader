// Materiales de construcción originales, sin texturas externas ni cambios de geometría.
shader_type spatial;
render_mode specular_disabled;
#include "res://shaders/luz_toon.gdshaderinc"
uniform vec3 color : source_color = vec3(0.6,0.45,0.3);
uniform int acabado : hint_range(0,2) = 0; // 0 madera, 1 teja, 2 revoco.
uniform float intensidad : hint_range(0.0,0.3) = 0.10;
uniform bool veta_vertical = false;
uniform float texel = 0.065;
varying vec3 posicion_local;
varying vec3 normal_local;
varying float variante;

float azar_costero(vec2 p) {
	return fract(sin(dot(p,vec2(127.1,311.7))) * 43758.5453);
}
void vertex() {
	posicion_local = VERTEX;
	normal_local = NORMAL;
	variante = azar_costero(MODEL_MATRIX[3].xz);
}
void fragment() {
	vec3 n = abs(normal_local);
	vec2 p = n.y > 0.65 ? posicion_local.xz : (n.x > n.z ? posicion_local.zy : posicion_local.xy);
	p = (floor(p/texel) + 0.5) * texel;
	if (veta_vertical) { p = p.yx; }
	float relieve = 1.0;
	if (acabado == 0) {
		float veta = sin(p.y*44.0 + sin(p.x*2.3+variante*4.0)*1.4 + variante*8.0);
		float tramo = azar_costero(floor(p/vec2(1.6,0.24)));
		relieve += intensidad * ((veta > 0.55 ? -0.5 : 0.12) + (tramo-0.5)*0.45);
	} else if (acabado == 1) {
		vec2 teja = vec2(p.x/0.48 + mod(floor(p.y/0.28),2.0)*0.5,p.y/0.28);
		float junta = max(1.0-step(0.10,fract(teja.x)),1.0-step(0.14,fract(teja.y)));
		relieve += intensidad * ((azar_costero(floor(teja))-0.5)*0.8 - junta);
	} else {
		relieve += intensidad * (azar_costero(floor(p/0.7))-0.5)*0.45;
	}
	float detalle = 1.0-smoothstep(18.0,40.0,length(VERTEX));
	ALBEDO = color * mix(1.0,relieve,detalle) * (0.985+variante*0.03);
	ROUGHNESS = 1.0;
}
