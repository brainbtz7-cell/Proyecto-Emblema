shader_type spatial;
uniform sampler2D color_suelo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_suelo : hint_normal, filter_linear_mipmap, repeat_enable;
varying vec3 lugar;
void vertex(){lugar=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
 vec2 p=lugar.xz-vec2(0.0,900.0);
 float centro=8.0*(1.0-smoothstep(22.0,43.0,p.x));
 vec3 detalle=texture(color_suelo,p*.22).rgb;
 float calle=1.0-smoothstep(3.2,5.6,abs(p.y-centro));
 float plaza=1.0-smoothstep(6.0,13.0,length((p-vec2(42.0,1.0))*vec2(.7,1.0)));
 ALBEDO=mix(vec3(.29,.34,.18),vec3(.51,.42,.29),max(calle,plaza))*(.92+detalle.r*.25);
 float humedad=(1.0-smoothstep(.0,.6,lugar.y))*.42;
 ALBEDO*=1.0-humedad; ROUGHNESS=mix(.93,.40,humedad);
 NORMAL_MAP=texture(normal_suelo,p*.22).rgb; NORMAL_MAP_DEPTH=.5;
}
