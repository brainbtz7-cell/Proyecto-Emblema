shader_type canvas_item;
render_mode unshaded;

uniform float tiempo = 0.0;
uniform float pulso : hint_range(0.0,1.0) = 0.0;
uniform float luz_ambiente = 0.44;
uniform float luz_fondo = 0.001;
uniform vec2 centro_silueta = vec2(0.51,0.47);
uniform vec2 radio_silueta = vec2(0.32,0.29);
uniform vec2 umbral_silueta = vec2(0.003,0.012);
uniform float vineta = 0.40;
uniform vec2 ocultar_primer_plano = vec2(0.64,0.84);
uniform float intensidad_reflejos = 4.6;
uniform float distorsion : hint_range(0.0,0.002) = 0.00055;
uniform vec2 recorte = vec2(1.0);
uniform vec2 centro_luz = vec2(0.510,0.578);
uniform vec2 radio_luz = vec2(0.17,0.20);
uniform vec4 color_luz : source_color = vec4(0.66,0.85,1.0,1.0);
uniform float intensidad_luz = 0.60;
uniform float apagado_luz : hint_range(0.0,1.0) = 0.9;

void fragment() {
	vec2 uv = (UV - 0.5) * recorte + 0.5;
	// La distorsión se desvanece en el contorno para no descubrir bordes de la imagen.
	vec2 margen = smoothstep(vec2(0.0),vec2(0.04),uv) * (vec2(1.0)-smoothstep(vec2(0.96),vec2(1.0),uv));
	vec2 onda = vec2(sin(uv.y*17.0+tiempo*0.18),sin(uv.x*14.0-tiempo*0.13));
	uv = clamp(uv+onda*distorsion*margen.x*margen.y,vec2(0.0),vec2(1.0));
	vec4 imagen = texture(TEXTURE,uv);
	float distancia = length((uv-centro_luz)/max(radio_luz,vec2(0.001)));
	float irregularidad = 0.88+0.12*sin(uv.x*37.0+uv.y*13.0)*sin(uv.y*29.0);
	float luz = pow(1.0-smoothstep(0.0,1.0,distancia),1.4)*irregularidad*pulso*intensidad_luz;
	// Atenúa el brillo pintado al apagarse: así se percibe un encendido real, no un halo fijo.
	float foco = 1.0-smoothstep(0.05,1.0,length((uv-centro_luz)/vec2(0.014,0.018)));
	vec3 color = imagen.rgb*(1.0-foco*apagado_luz*(1.0-pulso));
	float borde=smoothstep(0.25,0.78,length((UV-0.5)*vec2(0.85,1.0)));
	// La región limita el ajuste a la cueva y la textura selecciona sus contornos de roca.
	float region=1.0-smoothstep(0.85,1.02,length((uv-centro_silueta)/max(radio_silueta,vec2(0.001))));
	float contorno=region*smoothstep(umbral_silueta.x,umbral_silueta.y,dot(imagen.rgb,vec3(0.2126,0.7152,0.0722)));
	color*=mix(luz_fondo,luz_ambiente,contorno)*(1.0-borde*vineta);
	if (pulso>0.001) {
		// La luz revela el relieve ya pintado; la fuente queda oculta, sin dibujar una descarga.
		float relieve=smoothstep(0.015,0.13,dot(imagen.rgb,vec3(0.2126,0.7152,0.0722)));
		color+=imagen.rgb*luz*intensidad_reflejos;
		color+=color_luz.rgb*luz*mix(0.07,0.22,relieve);
	}
	// El primer plano permanece indescifrable incluso cuando se ilumina el interior.
	color*=region*(1.0-smoothstep(ocultar_primer_plano.x,ocultar_primer_plano.y,uv.y));
	COLOR = vec4(color,imagen.a);
}
