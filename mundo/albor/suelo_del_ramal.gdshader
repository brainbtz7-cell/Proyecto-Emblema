shader_type spatial;
render_mode blend_mix,depth_prepass_alpha;
uniform sampler2D textura: source_color,filter_linear_mipmap,repeat_enable;
uniform vec2 desfase=vec2(0);
uniform float centro_x=0.0;
varying vec3 lugar;
void vertex(){lugar=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 p=lugar.xz-desfase;
 vec3 detalle=texture(textura,p*.24).rgb;
 float avance=smoothstep(160.0,189.0,-p.y);
 vec3 arena=vec3(.62,.54,.39)*(0.90+detalle.r*.28);
 vec3 tierra=vec3(.46,.44,.30)*(0.90+detalle.r*.28);
 ALBEDO=mix(arena,tierra,avance);
 float borde=abs(lugar.x-centro_x);
 ALPHA=(1.0-smoothstep(2.1,3.5,borde))*smoothstep(158.0,160.0,-p.y);
 ROUGHNESS=.95;
}
