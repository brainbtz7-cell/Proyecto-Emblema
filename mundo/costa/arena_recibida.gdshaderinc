// Proyección superior del recurso original, sobre el mismo suelo continuo.
uniform sampler2D arena_recibida : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D relieve_arena_recibida : hint_normal, filter_linear_mipmap, repeat_disable;
uniform float detalle_arena_recibida = 0.0;
vec2 uv_arena_recibida(vec2 p){return abs(fract(p*.09)*2.0-1.0);}
vec3 color_detalle_arena(vec3 original,vec2 p,float peso){
 float detalle=texture(arena_recibida,uv_arena_recibida(p)).r;
 return original*mix(1.0,.84+detalle*.26,clamp(peso*detalle_arena_recibida,0.0,1.0));
}
vec3 normal_detalle_arena(vec2 p){
 vec3 d=texture(relieve_arena_recibida,uv_arena_recibida(p)).rgb*2.0-1.0;
 d.xy*=sign(fract(p*.09)-.5);
 return d*detalle_arena_recibida;
}
