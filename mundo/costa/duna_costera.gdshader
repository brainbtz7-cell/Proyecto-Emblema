shader_type spatial;
render_mode blend_mix, depth_prepass_alpha;
#include "res://shaders/datos_terreno.gdshaderinc"
#include "res://mundo/costa/paleta_bajios_junco.gdshaderinc"
#include "res://mundo/costa/arena_recibida.gdshaderinc"
uniform sampler2D color_modelo : source_color, filter_linear_mipmap;
uniform sampler2D textura_suelo : source_color, filter_linear_mipmap, repeat_enable;
varying vec3 lugar;
varying vec3 normal_original;
void vertex(){lugar=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;normal_original=normalize(MODEL_NORMAL_MATRIX*NORMAL);}
void fragment(){
 vec2 p=lugar.xz;
 float alto=altura_terreno(p);
 float contacto=lugar.y-alto;
 float transicion=smoothstep(.025,.55,contacto);
 vec3 detalle=texture(textura_suelo,p*.22).rgb;
 vec3 base=suelo_bajios_junco(p,detalle,0.0);
 base=color_detalle_arena(base,p,1.0);
 vec3 arena=texture(color_modelo,UV).rgb;
 ALBEDO=mix(base,arena,transicion);
 ROUGHNESS=.96;
 float paso=terreno_paso*.5;
 vec2 d=vec2(altura_terreno(p+vec2(paso,0.0))-altura_terreno(p-vec2(paso,0.0)),altura_terreno(p+vec2(0.0,paso))-altura_terreno(p-vec2(0.0,paso)));
 vec3 n=normalize(vec3(-d.x/terreno_paso,1.0,-d.y/terreno_paso));
 NORMAL=normalize((VIEW_MATRIX*vec4(normalize(mix(n,normal_original,transicion)),0.0)).xyz);
 ALPHA=smoothstep(.025,.16,contacto);
}
