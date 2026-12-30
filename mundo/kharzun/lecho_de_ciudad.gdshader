shader_type spatial;
render_mode diffuse_burley;

uniform sampler2D color_de_la_tierra : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_de_la_tierra : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tinte_del_camino : source_color;
uniform vec4 tramos[12];
varying vec2 superficie;

void vertex() {
	superficie = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float camino = 0.0;
	for (int i = 0; i < 12; i++) {
		vec2 borde = tramos[i].zw - abs(superficie - tramos[i].xy);
		camino = max(camino, smoothstep(-0.8, 1.25, min(borde.x,borde.y)));
	}
	vec2 uv = superficie * 0.24;
	vec3 tierra = texture(color_de_la_tierra, uv).rgb;
	ALBEDO = mix(tierra, tierra * 1.16 + tinte_del_camino.rgb * 0.055, camino);
	NORMAL_MAP = texture(normal_de_la_tierra, uv).rgb;
	NORMAL_MAP_DEPTH = mix(0.72, 0.45, camino);
	ROUGHNESS = 0.91;
}
