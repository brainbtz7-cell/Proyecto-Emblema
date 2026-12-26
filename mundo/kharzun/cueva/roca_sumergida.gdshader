shader_type spatial;
render_mode cull_disabled;
uniform vec4 tono : source_color = vec4(.38,.29,.19,1.0);
uniform float corte_muestra_x = 100000.0;
varying vec3 punto;
void vertex(){punto=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 if(punto.x>corte_muestra_x){discard;}
 if(!FRONT_FACING){NORMAL=-NORMAL;}
 float veta=sin(punto.y*3.0+sin(punto.x*.42)+sin(punto.z*.37));
 float grano=fract(sin(dot(floor(punto*22.0),vec3(12.989,78.233,37.719)))*43758.5453);
 ALBEDO=tono.rgb*mix(.88,1.08,grano)*mix(.9,1.05,veta*.5+.5);
 ROUGHNESS=.97;
}
