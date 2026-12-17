shader_type canvas_item;
void fragment() {
	vec4 cara=texture(TEXTURE,UV);
	float radio=length(UV-vec2(.5));
	float aro=smoothstep(.465,.48,radio);
	vec3 fondo=vec3(.035,.065,.075);
	vec3 color=mix(fondo,cara.rgb,cara.a);
	COLOR=vec4(mix(color,vec3(.64,.57,.38),aro),1.0-smoothstep(.49,.5,radio));
}
