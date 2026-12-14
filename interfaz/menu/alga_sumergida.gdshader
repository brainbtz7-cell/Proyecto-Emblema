shader_type canvas_item;
render_mode unshaded;
uniform sampler2D mascara_cueva : filter_linear, repeat_disable;
uniform vec4 region_imagen;
uniform vec2 ocultar_primer_plano = vec2(0.64,0.84);
uniform float tiempo = 0.0;
uniform float fase = 0.0;
uniform float amplitud = 0.018;
uniform float luz_base = 0.045;
uniform float pulso = 0.0;
uniform bool reflejar = false;

void fragment() {
	vec2 muestra=UV;
	// La raíz permanece fija; las puntas ceden a una corriente lenta.
	float flexible=pow(1.0-UV.y,1.8);
	muestra.x+=sin(tiempo*0.32+UV.y*5.0+fase)*amplitud*flexible;
	if (reflejar) muestra.x=1.0-muestra.x;
	vec4 alga=texture(TEXTURE,clamp(muestra,vec2(0.0),vec2(1.0)));
	float dentro=step(0.0,muestra.x)*step(muestra.x,1.0);
	vec2 uv_imagen=region_imagen.xy+UV*region_imagen.zw;
	float visible=texture(mascara_cueva,uv_imagen).r*(1.0-smoothstep(ocultar_primer_plano.x,ocultar_primer_plano.y,uv_imagen.y));
	float alfa=smoothstep(0.06,0.75,alga.a)*visible*dentro;
	COLOR=vec4(alga.rgb*vec3(0.75,0.95,1.0)*(luz_base+pulso*0.075),alfa);
}
