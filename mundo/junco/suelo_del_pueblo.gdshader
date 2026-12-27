shader_type spatial;
#include "res://mundo/costa/arena_recibida.gdshaderinc"
#include "res://shaders/datos_terreno.gdshaderinc"
#include "res://mundo/costa/paleta_bajios_junco.gdshaderinc"
uniform sampler2D color_suelo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_suelo : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D camino_bajios : filter_linear, repeat_disable;
varying vec3 lugar;
void vertex(){lugar=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 p=lugar.xz-vec2(0.0,900.0);
 float centro=8.0*(1.0-smoothstep(22.0,43.0,p.x));
 vec2 nativo=p+vec2(82.0,26.0);
 vec3 detalle=texture(color_suelo,nativo*.22).rgb;
 float calle=1.0-smoothstep(3.2,5.6,abs(p.y-centro));
 float traza=texture(camino_bajios,((nativo+196.0)/(392.0/256.0)+.5)/257.0).r;
 calle=mix(calle,smoothstep(.16,.78,traza),1.0-smoothstep(-58.0,-38.0,p.x));
 float plaza=1.0-smoothstep(6.0,13.0,length((p-vec2(42.0,1.0))*vec2(.7,1.0)));
 ALBEDO=suelo_bajios_junco(nativo,detalle,max(calle,plaza));
 ALBEDO=color_detalle_arena(ALBEDO,nativo,max(calle,plaza));
 float humedad=(1.0-smoothstep(.0,.6,lugar.y))*.42;
 ALBEDO*=1.0-humedad; ROUGHNESS=mix(.93,.40,humedad);
 if(p.x< -38.0){
  float paso=terreno_paso*.5;
  vec2 d=vec2(altura_terreno(nativo+vec2(paso,0.0))-altura_terreno(nativo-vec2(paso,0.0)),altura_terreno(nativo+vec2(0.0,paso))-altura_terreno(nativo-vec2(0.0,paso)));
  NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(-d.x/terreno_paso,1.0,-d.y/terreno_paso)),0.0)).xyz);
 }
 vec3 detalle_normal=texture(normal_suelo,nativo*.22).rgb*2.0-1.0;
 vec3 arena_normal=normal_detalle_arena(nativo)*max(calle,plaza);
 NORMAL=normalize(NORMAL+(VIEW_MATRIX*vec4(detalle_normal.x*.05+arena_normal.x*.12,0.0,detalle_normal.y*.05+arena_normal.y*.12,0.0)).xyz);
}
