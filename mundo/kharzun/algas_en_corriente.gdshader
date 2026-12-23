shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec4 color_raiz : source_color = vec4(.21,.25,.12,1.0);
uniform vec4 color_punta : source_color = vec4(.43,.45,.24,1.0);
uniform float amplitud = .26;
uniform float velocidad = .65;
void vertex() {
	float peso=pow(UV.y,1.8);
	float fase=TIME*velocidad+UV2.x;
	VERTEX.x+=sin(fase+VERTEX.y*1.2)*amplitud*peso;
	VERTEX.z+=cos(fase*.83+VERTEX.y*.8)*amplitud*.65*peso;
}
void fragment() {
	float nervadura=1.0-.12*(1.0-smoothstep(.025,.09,abs(UV.x-.5)));
	ALBEDO=mix(color_raiz.rgb,color_punta.rgb,UV.y)*COLOR.rgb*nervadura;
	ROUGHNESS=.86;
}
