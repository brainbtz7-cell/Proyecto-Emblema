shader_type canvas_item;
void fragment() {
	float lateral = (1.0 - smoothstep(0.28, 0.62, UV.x)) * 0.60;
	float bordes = smoothstep(0.25, 0.80, length((UV - 0.5) * vec2(0.9, 1.0))) * 0.28;
	COLOR = vec4(0.015, 0.031, 0.043, max(lateral, bordes));
}
