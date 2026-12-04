shader_type spatial;
uniform sampler2D textura : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D relieve : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec4 recinto = vec4(-42.0,-165.0,76.0,46.0);
uniform vec2 desfase = vec2(0.0);
varying vec3 lugar;
void vertex(){lugar=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 p=lugar.xz-desfase;
 vec2 borde=min(p-recinto.xy,recinto.xy+recinto.zw-p);
 float distancia=min(borde.x,borde.y);
 float ruido=sin(p.x*1.2+sin(p.y*.7))*sin(p.y*1.7)*.6;
 if(distancia<ruido || lugar.y<.08){discard;}
 vec3 detalle=texture(textura,p*.24).rgb;
 float calle=1.0-smoothstep(3.0,6.8,abs(p.y+142.0));
 float plaza=1.0-smoothstep(4.0,9.0,length((p-vec2(-5.0,-142.0))*vec2(.65,1.0)));
 float camino=max(calle,plaza);
 float costero=smoothstep(-10.0,13.0,p.x);
 vec3 arena=vec3(.50,.42,.29)*(0.90+detalle.r*.28);
 vec3 hierba=vec3(.30,.35,.19)*(0.86+detalle.r*.35);
 ALBEDO=mix(hierba,arena,max(camino,costero*.85));
 // El borde recupera el verde del terreno existente sin cambiar su altura ni colisión.
 ALBEDO=mix(vec3(.32,.43,.23),ALBEDO,smoothstep(.0,5.0,distancia));
 float mojado=(1.0-smoothstep(.1,1.2,lugar.y))*.32;
 ALBEDO*=1.0-mojado;
 ROUGHNESS=mix(.95,.55,mojado);
 NORMAL_MAP=texture(relieve,p*.24).rgb;
 NORMAL_MAP_DEPTH=.35;
}
