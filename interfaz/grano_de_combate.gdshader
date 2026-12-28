shader_type canvas_item;
render_mode unshaded;

uniform vec4 base : source_color;
uniform vec4 detalle : source_color;
uniform float piedra : hint_range(0, 1) = 0.0;

float grano(vec2 punto) {
	return fract(sin(dot(punto, vec2(27.17, 91.71))) * 43758.5453);
}

float relieve(vec2 punto) {
	vec2 celda = floor(punto);
	vec2 parte = smoothstep(vec2(0.0), vec2(1.0), fract(punto));
	return mix(mix(grano(celda), grano(celda + vec2(1, 0)), parte.x),
		mix(grano(celda + vec2(0, 1)), grano(celda + vec2(1)), parte.x), parte.y);
}

void fragment() {
	float moteado = grano(floor(FRAGCOORD.xy * 0.7));
	float manchas = relieve(UV * vec2(53.0, 7.0));
	float placas = smoothstep(0.57, 0.79, relieve(UV * vec2(23.0, 4.0)));
	float variacion = manchas * 0.21 + moteado * 0.10 + placas * piedra * 0.27;
	COLOR = vec4(mix(base.rgb, detalle.rgb, variacion), base.a);
}
