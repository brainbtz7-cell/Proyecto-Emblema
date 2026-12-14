shader_type canvas_item;
render_mode unshaded;

uniform float tiempo = 0.0;
uniform float pulso : hint_range(0.0,1.0) = 0.0;
uniform float descarga = 0.0;
uniform float luz_ambiente = 0.48;
uniform float vineta = 0.32;
uniform float intensidad_rayo = 0.8;
uniform float distorsion : hint_range(0.0,0.002) = 0.00055;
uniform vec2 recorte = vec2(1.0);
uniform vec2 centro_luz = vec2(0.510,0.578);
uniform vec2 radio_luz = vec2(0.13,0.14);
uniform vec4 color_luz : source_color = vec4(0.66,0.85,1.0,1.0);
uniform float intensidad_luz = 0.30;
uniform float apagado_luz : hint_range(0.0,1.0) = 0.9;

float segmento(vec2 punto,vec2 inicio,vec2 fin) {
	vec2 direccion=fin-inicio;
	float t=clamp(dot(punto-inicio,direccion)/dot(direccion,direccion),0.0,1.0);
	return length(punto-inicio-direccion*t);
}

float relampago(vec2 uv) {
	// Coordenadas locales: el filamento y sus ramas quedan dentro del túnel oscuro.
	vec2 p=(uv-centro_luz)/vec2(0.07,0.08);
	p.x+=sin(descarga*2.3)*0.12*p.y;
	float d=segmento(p,vec2(-0.15,-0.65),vec2(0.12,-0.40));
	d=min(d,segmento(p,vec2(0.12,-0.40),vec2(-0.08,-0.18)));
	d=min(d,segmento(p,vec2(-0.08,-0.18),vec2(0.20,0.02)));
	d=min(d,segmento(p,vec2(0.20,0.02),vec2(0.02,0.34)));
	d=min(d,segmento(p,vec2(0.02,0.34),vec2(0.14,0.50)));
	d=min(d,segmento(p,vec2(-0.08,-0.18),vec2(-0.37,-0.03)));
	d=min(d,segmento(p,vec2(-0.37,-0.03),vec2(-0.46,0.18)));
	d=min(d,segmento(p,vec2(0.12,-0.40),vec2(0.37,-0.48)));
	return (1.0-smoothstep(0.006,0.023,d))+exp(-d*35.0)*0.15;
}

void fragment() {
	vec2 uv = (UV - 0.5) * recorte + 0.5;
	// La distorsión se desvanece en el contorno para no descubrir bordes de la imagen.
	vec2 margen = smoothstep(vec2(0.0),vec2(0.04),uv) * (vec2(1.0)-smoothstep(vec2(0.96),vec2(1.0),uv));
	vec2 onda = vec2(sin(uv.y*17.0+tiempo*0.18),sin(uv.x*14.0-tiempo*0.13));
	uv = clamp(uv+onda*distorsion*margen.x*margen.y,vec2(0.0),vec2(1.0));
	vec4 imagen = texture(TEXTURE,uv);
	float distancia = length((uv-centro_luz)/max(radio_luz,vec2(0.001)));
	float luz = pow(1.0-smoothstep(0.0,1.0,distancia),2.0)*pulso*intensidad_luz;
	// Atenúa el brillo pintado al apagarse: así se percibe un encendido real, no un halo fijo.
	float foco = 1.0-smoothstep(0.05,1.0,length((uv-centro_luz)/vec2(0.014,0.018)));
	vec3 color = imagen.rgb*(1.0-foco*apagado_luz*(1.0-pulso));
	float borde=smoothstep(0.25,0.78,length((UV-0.5)*vec2(0.85,1.0)));
	color*=luz_ambiente*(1.0-borde*vineta);
	if (pulso>0.001) {
		color+=color_luz.rgb*luz;
		color+=mix(color_luz.rgb,vec3(1.0),0.7)*relampago(uv)*pulso*intensidad_rayo;
	}
	COLOR = vec4(color,imagen.a);
}
