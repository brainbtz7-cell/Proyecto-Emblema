shader_type spatial;
render_mode blend_mix,depth_prepass_alpha;
#include "res://mundo/albor/paleta_albor.gdshaderinc"
uniform sampler2D textura:source_color,filter_linear_mipmap,repeat_enable;
uniform vec2 desfase=vec2(0);
varying vec3 local;
varying vec3 lugar;
void vertex(){local=VERTEX;lugar=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 p=lugar.xz-desfase;
 vec3 detalle=texture(textura,p*.22).rgb;
 vec3 tierra=vec3(.29,.34,.18)*(.92+detalle.r*.25);
 ALBEDO=mix(suelo_albor(p,detalle,0.0,lugar.y),tierra,smoothstep(8.0,70.0,-local.z));
 ALPHA=(1.0-smoothstep(-10.0,10.0,local.z))*(1.0-smoothstep(72.0,96.0,abs(local.x)));
 ROUGHNESS=.95;
}
