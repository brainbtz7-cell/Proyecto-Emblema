shader_type spatial;
render_mode cull_back;
uniform sampler2D color_suelo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_suelo : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec2 desfase = vec2(0.0);
uniform float centro_camino = 8.0;
varying vec3 lugar;
float ruido(vec2 p) {return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void vertex(){lugar=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 p=lugar.xz-desfase; vec3 detalle=texture(color_suelo,p*.22).rgb;
 vec3 base=vec3(.39,.32,.22)*(0.9+detalle.r*.35);
 float camino=1.0-smoothstep(3.0,5.6,abs(p.y-(centro_camino+sin(p.x*.12)*1.2)));
 float patio=1.0-smoothstep(5.2,9.8,length((p-vec2(0,1.8))*vec2(.65,1.0)));
 float paso=max(camino,patio);
 ALBEDO=mix(base*vec3(.69,.83,.51),vec3(.51,.42,.29)*(0.92+detalle.r*.25),paso);
 float humedad=(1.0-smoothstep(.0,.6,lugar.y))*.42;
 ALBEDO*=1.0-humedad;
 ROUGHNESS=mix(.93,.40,humedad);
 NORMAL_MAP=texture(normal_suelo,p*.22).rgb; NORMAL_MAP_DEPTH=.5;
}
