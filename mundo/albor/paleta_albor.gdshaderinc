// Una misma arena y manchas orgánicas a ambos lados del acceso, sin borde rectangular.
float zona_albor(vec2 p){
 return smoothstep(-96.0,-63.0,p.x)*(1.0-smoothstep(35.0,54.0,p.x))*smoothstep(-205.0,-179.0,p.y)*(1.0-smoothstep(-119.0,-94.0,p.y));
}
vec3 suelo_albor(vec2 p,vec3 detalle,float calle,float h){
 float mancha=.5+.24*sin(p.x*.25+sin(p.y*.14))+.26*sin(p.y*.32+p.x*.08);
 float oeste=1.0-smoothstep(-64.0,-26.0,p.x);
 float matas=(smoothstep(.63,.87,mancha)*mix(.16,.70,oeste)+oeste*.36)*(1.0-calle);
 vec3 arena=vec3(.51,.42,.29)*(.92+detalle.r*.25);
 vec3 hierba=vec3(.29,.34,.18)*(.92+detalle.r*.25);
 return mix(arena,hierba,clamp(matas,0.0,1.0));
}
