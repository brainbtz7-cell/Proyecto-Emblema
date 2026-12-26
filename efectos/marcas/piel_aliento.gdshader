shader_type spatial;
render_mode depth_prepass_alpha;
uniform sampler2D lamina : filter_linear, repeat_disable;
// Región exacta de Aliento en la lámina aprobada, sin editar el PNG original.
uniform vec4 region = vec4(0.7552083333, 0.2021484375, 0.1790364583, 0.1689453125);
uniform bool invertida = false;
uniform vec4 pigmento : source_color = vec4(0.56, 0.26, 0.10, 1.0);
uniform vec4 luz : source_color = vec4(1.0, 0.74, 0.36, 1.0);
uniform float resplandor : hint_range(0.0, 3.0) = 0.0;
void fragment() {
 if (UV.x < 0.0 || UV.x > 1.0 || UV.y < 0.0 || UV.y > 1.0) { discard; }
 vec2 coordenada = invertida ? vec2(1.0) - UV : UV;
 // En esta esquina está el final de la cartela Portavoz, fuera de los tres trazos.
 if (coordenada.x < 0.24 && coordenada.y < 0.27) { discard; }
 vec3 muestra = texture(lamina, region.xy + coordenada * region.zw).rgb;
 float silueta = smoothstep(0.55, 0.70, muestra.r) * smoothstep(0.08, 0.16, muestra.r - muestra.b);
 if (silueta < 0.04) { discard; }
 ALBEDO = pigmento.rgb;
 ROUGHNESS = 0.86;
 METALLIC = 0.0;
 ALPHA = silueta * pigmento.a;
 EMISSION = luz.rgb * resplandor;
}
