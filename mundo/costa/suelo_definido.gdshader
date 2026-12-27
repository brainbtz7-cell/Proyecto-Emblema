shader_type spatial;
#include "res://mundo/costa/arena_recibida.gdshaderinc"
#include "res://shaders/datos_terreno.gdshaderinc"
#include "res://mundo/costa/paleta_bajios_junco.gdshaderinc"
#include "res://mundo/albor/paleta_albor.gdshaderinc"
uniform sampler2D mascara_costa : filter_linear, repeat_disable;
uniform sampler2D mascara_camino : filter_linear, repeat_disable;
uniform bool dibujar_costa = true;
uniform bool dibujar_caminos = true;
uniform sampler2D textura_suelo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_suelo : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D textura_roca : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 tono_arena : source_color = vec3(.51,.43,.30);
uniform vec3 tono_hierba_baja : source_color = vec3(.36,.40,.22);
uniform vec3 tono_hierba_alta : source_color = vec3(.26,.34,.19);
varying vec3 lugar;
uniform vec2 desfase = vec2(0.0);
void vertex(){lugar=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 p=lugar.xz-desfase;
 vec2 uv=((p-terreno_origen)/terreno_paso+vec2(.5))/terreno_puntos;
 float h=altura_terreno(p);
 float paso=terreno_paso*.5;
 vec2 d=vec2(altura_terreno(p+vec2(paso,0.0))-altura_terreno(p-vec2(paso,0.0)),altura_terreno(p+vec2(0.0,paso))-altura_terreno(p-vec2(0.0,paso)));
 NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(-d.x/terreno_paso,1.0,-d.y/terreno_paso)),0.0)).xyz);
 float costa=texture(mascara_costa,uv).r;
 float camino=smoothstep(.16,.78,texture(mascara_camino,uv).r);
 vec3 detalle=texture(textura_suelo,p*.22).rgb;
 vec3 arena=tono_arena*(0.91+detalle.r*.28);
 vec3 hierba=mix(tono_hierba_baja,tono_hierba_alta,smoothstep(1.0,10.0,h))*(.93+detalle.r*.22);
 vec3 base=mix(hierba,arena,max(smoothstep(.1,.88,costa),1.0-smoothstep(.3,1.0,h)));
 base=mix(base,arena*1.04,camino);
 base=mix(base,suelo_bajios_junco(p,detalle,camino),zona_bajios(p));
 base=mix(base,suelo_albor(p,detalle,camino,h),zona_albor(p));
 float roca=smoothstep(.52,.85,length(d)/terreno_paso)*(1.0-camino);
 ALBEDO=mix(base,texture(textura_roca,p*.18).rgb*vec3(.78,.78,.73),roca);
 ALBEDO=color_detalle_arena(ALBEDO,p,max(costa,camino));
 float humedad=(1.0-smoothstep(.0,.45,h))*.32;
 ALBEDO*=1.0-humedad; ROUGHNESS=mix(.94,.5,humedad);
 vec3 detalle_normal=texture(normal_suelo,p*.22).rgb*2.0-1.0;
 vec3 arena_normal=normal_detalle_arena(p)*max(costa,camino);
 NORMAL=normalize(NORMAL+(VIEW_MATRIX*vec4(detalle_normal.x*.05+arena_normal.x*.12,0.0,detalle_normal.y*.05+arena_normal.y*.12,0.0)).xyz);
}
