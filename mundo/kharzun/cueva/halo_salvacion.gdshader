shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;

uniform float intensidad : hint_range(0.0, 1.5) = 0.0;
uniform float progreso : hint_range(0.0, 1.0) = 0.0;

float luz_difusa(vec2 punto, vec2 escala) {
	vec2 distancia = punto * escala;
	return exp(-dot(distancia, distancia));
}

void fragment() {
	vec2 marca = UV - vec2(0.39, 0.60);
	float halo = luz_difusa(UV - vec2(0.48, 0.60), vec2(4.6, 5.8));
	float nucleo = luz_difusa(marca, vec2(9.0, 11.0));
	float ascenso = clamp(-marca.y, 0.0, 1.0);
	// La luz asciende y se abre en el agua desde el pecho.
	float eje = marca.x - ascenso * 0.16;
	float ancho = mix(18.0, 8.0, smoothstep(0.0, 0.5, ascenso));
	float estrechez = eje * ancho;
	float haz = exp(-estrechez * estrechez);
	haz *= (1.0 - smoothstep(0.12, 0.60, ascenso));
	haz *= 1.0 - smoothstep(-0.025, 0.09, marca.y);
	float respiracion = 0.95 + 0.05 * sin(8.5 * progreso);
	vec2 margen = min(UV, vec2(1.0) - UV);
	float borde = smoothstep(0.0, 0.17, margen.x) * smoothstep(0.0, 0.22, margen.y);
	ALBEDO = mix(vec3(0.87, 0.40, 0.12), vec3(1.0, 0.77, 0.44), clamp(nucleo + haz * 0.3, 0.0, 1.0));
	ALPHA = intensidad * borde * respiracion * (halo * 0.34 + nucleo * 0.20 + haz * 0.22);
}
