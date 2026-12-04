// Agua: se pinta por téxeles según la profundidad, con espuma que avanza y
// retrocede en la orilla y destellos sobre la superficie.
shader_type spatial;


uniform vec2 desfase = vec2(0.0);
uniform bool junco = false;
uniform vec4 limites_regionales = vec4(0.0);
#include "res://shaders/datos_terreno.gdshaderinc"

uniform vec3 color_espuma : source_color = vec3(0.82,0.88,0.83);
uniform vec3 color_orilla : source_color = vec3(.55,.77,.72);
uniform vec3 color_bajo : source_color = vec3(.29,.59,.61);
uniform vec3 color_medio : source_color = vec3(.17,.43,.53);
uniform vec3 color_hondo : source_color = vec3(.12,.30,.41);
uniform vec4 zona_de_humedal = vec4(0.0);
uniform vec3 color_de_humedal : source_color = vec3(0.46, 0.59, 0.40);

// Profundidad, en metros, hasta la que llega cada tono.
uniform float profundidad_orilla = 0.35;
uniform float profundidad_baja = 0.9;
uniform float profundidad_media = 2.0;
// A partir de esta distancia a la cámara ya no se dibujan destellos.
uniform float alcance_de_destellos = 45.0;
// x/z de la pisada, edad en segundos y fuerza (cero si está libre).
uniform vec4 ondas[8];
uniform float intensidad_oleaje : hint_range(0.0,0.2) = 0.065;
uniform float intensidad_destellos : hint_range(0.0,1.0) = 0.42;

varying vec3 posicion_mundo;

void vertex() {
	posicion_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 celda = floor(posicion_mundo.xz / TEXEL);
	vec2 centro = posicion_mundo.xz-desfase;
	float grano = azar(celda);

	// Fuera de la malla finita hay mar abierto, no una prolongación de la altura del borde.
	vec2 mapa = ((centro-terreno_origen)/terreno_paso+vec2(0.5))/terreno_puntos;
	bool mar_abierto = mapa.x < 0.0 || mapa.y < 0.0 || mapa.x > 1.0 || mapa.y > 1.0;
	float profundidad = mar_abierto ? profundidad_media+2.0 : posicion_mundo.y-altura_terreno(centro)+(grano-0.5)*0.08;

	if(junco){
	 vec2 p=posicion_mundo.xz-vec2(0.0,900.0);
	 float borde=max((-33.0-p.x)/9.0,(p.x-101.0)/10.0);
	 float h=1.25-smoothstep(0.0,1.0,borde)*2.0-smoothstep(20.8,27.0,abs(p.y))*2.0;
	 float lejania=max(smoothstep(30.0,65.0,abs(p.y)),smoothstep(0.0,30.0,max(-42.0-p.x,p.x-112.0)));
	 profundidad=max(posicion_mundo.y-h,lejania*8.0);
	}

	if(limites_regionales.z>0.0){
	 vec2 fuera=max(limites_regionales.xy-centro,centro-limites_regionales.xy-limites_regionales.zw);
	 profundidad=max(profundidad,smoothstep(0.0,18.0,max(fuera.x,fuera.y))*8.0);
	}
	// La espuma avanza y retrocede con un vaivén lento.
	float vaiven = 0.5 + 0.5 * sin(TIME * 1.1 + centro.x*0.35 + centro.y*0.20);
	float ancho_de_espuma = 0.05 + 0.1 * vaiven;

	vec3 tono=mix(color_orilla,color_bajo,smoothstep(.05,profundidad_baja,profundidad));
	tono=mix(tono,color_medio,smoothstep(profundidad_baja,profundidad_media,profundidad));
	tono=mix(tono,color_hondo,smoothstep(profundidad_media,profundidad_media+3.0,profundidad));
	tono=mix(tono,color_espuma,(1.0-smoothstep(ancho_de_espuma*.4,ancho_de_espuma,profundidad))*.72);
	if (zona_de_humedal.z > 0.0) {
		float distancia_humedal = length((centro - zona_de_humedal.xy) / zona_de_humedal.zw);
		float mezcla = (1.0 - smoothstep(0.60, 1.0, distancia_humedal))
			* smoothstep(0.04, 0.38, profundidad);
		tono = mix(tono, color_de_humedal, mezcla * 0.60);
	}

	// Las crestas se desplazan juntas; no se encienden píxeles al azar cada fotograma.
	float ola = sin(centro.x*0.70+centro.y*1.4-TIME) + sin(centro.x*0.31-centro.y*0.38+TIME*0.6)*0.45;
	tono *= 1.0 + step(0.8,ola)*intensidad_oleaje;
	float brillo = step(1.1,ola)*step(0.965,grano)*(1.0-smoothstep(15.0,alcance_de_destellos,length(VERTEX)));
	if (profundidad >= profundidad_orilla) {
		tono = mix(tono,color_espuma,brillo*intensidad_destellos);
	}

	if (length(VERTEX) < alcance_de_destellos) {
		float cresta = 0.0;
		float surco = 0.0;
		for (int i = 0; i < 8; i++) {
			vec4 golpe = ondas[i];
			if (golpe.w <= 0.0) {
				continue;
			}
			float edad = golpe.z;
			float distancia = length(posicion_mundo.xz - golpe.xy);
			float radio = 0.16 + edad * (1.22 + golpe.w * 0.43);
			float presencia = (1.0 - smoothstep(0.20, 1.12, edad)) * golpe.w;
			float frente = 1.0 - smoothstep(0.035, 0.16, abs(distancia - radio));
			float segundo = 1.0 - smoothstep(0.025, 0.13, abs(distancia - max(0.03, radio - 0.29)));
			cresta = max(cresta, presencia * max(frente, segundo * smoothstep(0.14, 0.43, edad) * 0.54));
			surco = max(surco, presencia * (1.0 - smoothstep(0.035, 0.13, abs(distancia - radio - 0.15))));
		}
		tono *= 1.0 - min(surco, 1.0) * 0.19;
		tono = mix(tono, color_espuma, min(cresta, 1.0) * 0.69);
	}

	ALBEDO = tono;
	ROUGHNESS = .38;
	NORMAL=normalize((VIEW_MATRIX*vec4(.025*cos(centro.x*.7+TIME),1.0,.025*sin(centro.y*.8-TIME),0.0)).xyz);
}
