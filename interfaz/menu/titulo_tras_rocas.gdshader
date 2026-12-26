shader_type canvas_item;
render_mode unshaded;

#include "res://interfaz/menu/coordenadas_cueva.gdshaderinc"

uniform sampler2D mascara_cueva : filter_linear, repeat_disable;
uniform vec4 region_imagen = vec4(0.0,0.0,1.0,1.0);
uniform vec2 tamano_etiqueta = vec2(1.0);
uniform float tiempo = 0.0;
uniform float velocidad_agua = 0.12;
uniform float distorsion = 0.0007;
uniform float opacidad = 0.38;
uniform float pulso = 0.0;
varying vec2 pixel_local;

void vertex() {
	pixel_local=VERTEX;
}

void fragment() {
	// La posición local conserva el encuadre de la roca al recortar el atlas del logo.
	vec2 local=pixel_local/max(tamano_etiqueta,vec2(1.0));
	vec2 uv=region_imagen.xy+local*region_imagen.zw;
	uv=coordenadas_cueva(uv,tiempo,velocidad_agua,distorsion);
	float roca=texture(mascara_cueva,uv).r;
	float profundidad=mix(1.0,0.78,clamp(local.y,0.0,1.0));
	// La roca oculta el texto también durante los destellos; no aparece un halo sobre ella.
	COLOR.rgb*=vec3(0.70,0.78,0.76);
	COLOR.a*=clamp(1.0-roca,0.0,1.0)*opacidad*profundidad*(0.9+0.1*pulso);
}
