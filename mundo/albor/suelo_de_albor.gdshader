shader_type spatial;
#include "res://mundo/costa/arena_recibida.gdshaderinc"
render_mode blend_mix,depth_prepass_alpha;
uniform sampler2D textura : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D relieve : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec4 recinto = vec4(-42.0,-165.0,76.0,46.0);
uniform vec2 desfase = vec2(0.0);
uniform vec4 caminos[20];
uniform int cantidad_caminos = 0;
uniform vec2 centro_plaza = vec2(-8.0,-140.0);
varying vec3 lugar;
float distancia_segmento(vec2 p,vec2 a,vec2 b){vec2 d=b-a;return length(p-a-d*clamp(dot(p-a,d)/max(dot(d,d),.001),0.0,1.0));}
void vertex(){lugar=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 p=lugar.xz-desfase;
 vec2 borde=min(p-recinto.xy,recinto.xy+recinto.zw-p);
 float distancia=min(borde.x,borde.y);
 float ruido=sin(p.x*1.2+sin(p.y*.7))*sin(p.y*1.7)*.6;
 if(distancia< -2.0 || lugar.y<.08){discard;}
 ALPHA=smoothstep(-2.0,4.0,distancia-ruido);
 vec3 detalle=texture(textura,p*.24).rgb;
 float distancia_calle=1000.0;
 for(int i=0;i<20;i++){if(i>=cantidad_caminos){break;}distancia_calle=min(distancia_calle,distancia_segmento(p,caminos[i].xy,caminos[i].zw));}
 float calle=1.0-smoothstep(2.8,5.5,distancia_calle);
 float plaza=1.0-smoothstep(4.0,9.0,length((p-centro_plaza)*vec2(.75,1.0)));
 float camino=max(calle,plaza);
 float costero=smoothstep(-10.0,13.0,p.x);
 vec3 arena=vec3(.62,.54,.39)*(0.90+detalle.r*.28);
 vec3 hierba=vec3(.30,.35,.19)*(0.86+detalle.r*.35);
 ALBEDO=mix(hierba,arena,max(camino,costero*.85));
 // El borde recupera el verde del terreno existente sin cambiar su altura ni colisión.
 ALBEDO=mix(vec3(.45,.46,.31)*(0.90+detalle.r*.22),ALBEDO,smoothstep(.0,5.0,distancia));
 ALBEDO=color_detalle_arena(ALBEDO,p,max(camino,costero));
 float mojado=(1.0-smoothstep(.1,1.2,lugar.y))*.32;
 ALBEDO*=1.0-mojado;
 ROUGHNESS=mix(.95,.55,mojado);
 NORMAL_MAP=texture(relieve,p*.24).rgb;
 NORMAL_MAP_DEPTH=.35;
}
