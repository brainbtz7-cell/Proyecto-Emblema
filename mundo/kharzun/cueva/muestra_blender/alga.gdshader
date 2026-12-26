shader_type spatial;
render_mode cull_disabled;
uniform float nivel_del_suelo = -130.0;
void vertex(){
 float h=max(0.0,(MODEL_MATRIX*vec4(VERTEX,1.0)).y-nivel_del_suelo);
 VERTEX.x+=sin(TIME*.65+VERTEX.x*.29+VERTEX.z*.18)*.055*clamp(h,0.0,1.3);
}
void fragment(){if(!FRONT_FACING){NORMAL=-NORMAL;}ALBEDO=vec3(.12,.20,.065);ROUGHNESS=.84;}
