shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;

uniform vec4 color_base : source_color = vec4(1.0);
uniform sampler2D textura : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool usa_textura = false;
uniform bool usa_vertices = false;
uniform vec3 escala_uv = vec3(1.0);
uniform vec3 desplazamiento_uv = vec3(0.0);
uniform float corte_alpha = 0.0;
uniform vec3 sombra : source_color = vec3(0.56, 0.61, 0.78);
uniform float relleno : hint_range(0.0, 1.0) = 0.58;
uniform float saturacion : hint_range(0.0, 2.0) = 1.08;
uniform float umbral_medio = 0.22;
uniform float umbral_claro = 0.68;
uniform float suavizar_textura : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 base = color_base;
	if (usa_textura) {
		vec4 pintura = texture(textura, UV * escala_uv.xy + desplazamiento_uv.xy);
		pintura.rgb = mix(pintura.rgb, vec3(0.86), suavizar_textura);
		base *= pintura;
	}
	if (usa_vertices) { base *= COLOR; }
	if (base.a < corte_alpha) { discard; }
	float gris = dot(base.rgb, vec3(0.2126, 0.7152, 0.0722));
	ALBEDO = clamp(mix(vec3(gris), base.rgb, saturacion), vec3(0.0), vec3(1.0));
	ROUGHNESS = 1.0;
	EMISSION = ALBEDO * sombra * relleno;
}

void light() {
	float incidencia = max(dot(NORMAL, LIGHT), 0.0);
	float banda = 0.53 * step(umbral_medio, incidencia) + 0.47 * step(umbral_claro, incidencia);
	DIFFUSE_LIGHT += banda * LIGHT_COLOR * ATTENUATION / PI;
}
