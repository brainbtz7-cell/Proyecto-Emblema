shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec4 color_luz : source_color = vec4(0.43, 0.66, 0.82, 1.0);
uniform float intensidad = 0.05;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.0, 1.2);
	float halo = exp(-dot(p, p) * 16.0);
	ALBEDO = color_luz.rgb;
	ALPHA = halo * intensidad;
}
