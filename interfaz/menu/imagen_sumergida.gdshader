shader_type canvas_item;
render_mode unshaded;

uniform float tiempo = 0.0;
uniform float pulso : hint_range(0.0,1.0) = 0.0;
uniform float distorsion : hint_range(0.0,0.002) = 0.00055;
uniform vec2 recorte = vec2(1.0);
uniform vec2 centro_luz = vec2(0.510,0.578);
uniform vec2 radio_luz = vec2(0.028,0.035);
uniform vec4 color_luz : source_color = vec4(0.48,0.65,0.74,1.0);
uniform float intensidad_luz = 0.016;

void fragment() {
	vec2 uv = (UV - 0.5) * recorte + 0.5;
	// La distorsión se desvanece en el contorno para no descubrir bordes de la imagen.
	vec2 margen = smoothstep(vec2(0.0),vec2(0.04),uv) * (vec2(1.0)-smoothstep(vec2(0.96),vec2(1.0),uv));
	vec2 onda = vec2(sin(uv.y*17.0+tiempo*0.18),sin(uv.x*14.0-tiempo*0.13));
	uv = clamp(uv+onda*distorsion*margen.x*margen.y,vec2(0.0),vec2(1.0));
	vec4 imagen = texture(TEXTURE,uv);
	float distancia = length((uv-centro_luz)/max(radio_luz,vec2(0.001)));
	float luz = pow(1.0-smoothstep(0.0,1.0,distancia),2.0)*pulso*intensidad_luz;
	COLOR = vec4(imagen.rgb+color_luz.rgb*luz,imagen.a);
}
