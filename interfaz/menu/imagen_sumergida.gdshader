shader_type canvas_item;
render_mode unshaded;

uniform float tiempo = 0.0;
uniform float pulso : hint_range(0.0,1.0) = 0.0;
uniform float pulso_medio = 0.0;
uniform float pulso_boca = 0.0;
uniform float fuerza_medio = 0.65;
uniform float fuerza_boca = 0.30;
uniform float luz_ambiente = 0.44;
uniform float luz_fondo = 0.14;
uniform sampler2D textura_alrededores : source_color, filter_linear, repeat_disable;
uniform float gamma_alrededores = 0.72;
uniform vec2 ocultar_suelo_alrededores = vec2(0.56,0.64);
uniform sampler2D mascara_cueva : filter_linear, repeat_disable;
uniform vec2 umbral_silueta = vec2(0.003,0.012);
uniform float vineta = 0.40;
uniform vec2 ocultar_primer_plano = vec2(0.64,0.84);
uniform float intensidad_reflejos = 4.6;
uniform float distorsion : hint_range(0.0,0.002) = 0.0007;
uniform float velocidad_agua = 0.12;
uniform vec2 recorte = vec2(1.0);
uniform vec2 centro_luz = vec2(0.510,0.578);
uniform vec2 radio_luz = vec2(0.17,0.20);
uniform vec4 color_luz : source_color = vec4(0.66,0.85,1.0,1.0);
uniform vec4 color_nucleo : source_color = vec4(1.0,0.94,0.83,1.0);
uniform float intensidad_luz = 0.60;
uniform float apagado_luz : hint_range(0.0,1.0) = 0.9;

void fragment() {
	vec2 uv = (UV - 0.5) * recorte + 0.5;
	// La distorsión se desvanece en el contorno para no descubrir bordes de la imagen.
	vec2 margen = smoothstep(vec2(0.0),vec2(0.04),uv) * (vec2(1.0)-smoothstep(vec2(0.96),vec2(1.0),uv));
	float corriente=tiempo*velocidad_agua;
	vec2 onda=vec2(sin(uv.y*13.0+corriente)+0.35*sin(uv.x*9.0-uv.y*7.0-corriente*0.63),sin(uv.x*11.0-corriente*0.71)+0.35*sin(uv.y*8.0+uv.x*5.0+corriente*0.47))/1.35;
	uv = clamp(uv+onda*distorsion*margen.x*margen.y,vec2(0.0),vec2(1.0));
	vec4 imagen = texture(TEXTURE,uv);
	float distancia = length((uv-centro_luz)/max(radio_luz,vec2(0.001)));
	float irregularidad = 0.88+0.12*sin(uv.x*37.0+uv.y*13.0+corriente*0.24)*sin(uv.y*29.0-corriente*0.18);
	float profundo=pow(1.0-smoothstep(0.0,1.0,distancia),1.4)*pulso;
	float medio=pow(1.0-smoothstep(0.0,1.0,length((uv-(centro_luz+vec2(0.0,-0.045)))/(radio_luz*1.12))),1.5)*pulso_medio*fuerza_medio;
	float boca=pow(1.0-smoothstep(0.0,1.0,length((uv-(centro_luz+vec2(0.0,-0.095)))/(radio_luz*1.38))),1.5)*pulso_boca*fuerza_boca;
	float luz=max(profundo,max(medio,boca))*irregularidad*intensidad_luz;
	// Atenúa el brillo pintado al apagarse: así se percibe un encendido real, no un halo fijo.
	float foco = 1.0-smoothstep(0.05,1.0,length((uv-centro_luz)/vec2(0.014,0.018)));
	vec3 color = imagen.rgb*(1.0-foco*apagado_luz*(1.0-pulso));
	float borde=smoothstep(0.25,0.78,length((UV-0.5)*vec2(0.85,1.0)));
	// La máscara sigue salientes y entrantes de roca, sin un recorte circular o elíptico.
	float region=texture(mascara_cueva,uv).r;
	float contorno=region*smoothstep(umbral_silueta.x,umbral_silueta.y,dot(imagen.rgb,vec3(0.2126,0.7152,0.0722)));
	color*=mix(0.001,luz_ambiente,contorno)*(1.0-borde*vineta);
	if (luz>0.001) {
		// La luz revela el relieve ya pintado; la fuente queda oculta, sin dibujar una descarga.
		float relieve=smoothstep(0.015,0.13,dot(imagen.rgb,vec3(0.2126,0.7152,0.0722)));
		color+=imagen.rgb*luz*intensidad_reflejos;
		// Marfil profundo y reflejo frío: la presencia se reconoce sin mostrar su fuente.
		float nucleo=pow(1.0-smoothstep(0.0,0.48,distancia),2.0);
		color+=mix(color_luz.rgb,color_nucleo.rgb,nucleo)*luz*mix(0.07,0.22,relieve);
	}
	// El primer plano permanece indescifrable incluso cuando se ilumina el interior.
	// Recupera detalle real de otra versión del mismo encuadre, sin aclarar la cueva central.
	vec3 entorno=texture(textura_alrededores,uv).rgb;
	float sin_suelo=1.0-smoothstep(ocultar_suelo_alrededores.x,ocultar_suelo_alrededores.y,uv.y);
	vec3 exterior=pow(max(entorno,vec3(0.0)),vec3(gamma_alrededores))*luz_fondo*(1.0-borde*vineta)*sin_suelo;
	color=(color*region+exterior*(1.0-region))*(1.0-smoothstep(ocultar_primer_plano.x,ocultar_primer_plano.y,uv.y));
	COLOR = vec4(color,imagen.a);
}
