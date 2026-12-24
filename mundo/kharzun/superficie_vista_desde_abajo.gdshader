shader_type spatial;
render_mode unshaded,cull_front,depth_draw_never,blend_mix;
uniform vec4 tono : source_color = vec4(0.32,0.27,0.18,0.72);
void vertex(){
 VERTEX.y += sin(VERTEX.x*0.07+TIME*0.24)*0.12+cos(VERTEX.z*0.09-TIME*0.18)*0.08;
}
void fragment(){
 float ondas=sin(UV.x*95.0+sin(UV.y*45.0+TIME*0.16)*2.0+TIME*0.22)*0.5+0.5;
 float reflejo=pow(ondas,8.0)*0.22;
 ALBEDO=tono.rgb+vec3(0.23,0.21,0.15)*reflejo;
 ALPHA=tono.a;
}
