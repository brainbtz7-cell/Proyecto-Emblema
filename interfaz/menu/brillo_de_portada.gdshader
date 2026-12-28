shader_type canvas_item;
render_mode unshaded;
uniform sampler2D pantalla : hint_screen_texture, repeat_disable, filter_nearest;
uniform float brillo = 1.1;

void fragment() {
	vec4 color = texture(pantalla, SCREEN_UV);
	COLOR = vec4(color.rgb * brillo, color.a);
}
