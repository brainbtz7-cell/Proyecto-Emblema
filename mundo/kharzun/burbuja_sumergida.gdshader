shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never;
uniform vec4 tono : source_color = vec4(.78,.81,.70,1.0);
void fragment() {
	vec3 normal=normalize(NORMAL);
	float borde=pow(1.0-abs(dot(normal,normalize(VIEW))),2.1);
	float reflejo=pow(max(dot(normal,normalize(vec3(-.4,.6,.7))),0.0),36.0);
	ALBEDO=tono.rgb;
	ALPHA=.018+borde*.36+reflejo*.22;
}
