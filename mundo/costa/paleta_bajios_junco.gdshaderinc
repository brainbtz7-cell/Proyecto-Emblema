// Coordenadas del continente: la vista de regreso usa el mismo desplazamiento que su relieve.
float zona_bajios(vec2 p){
 return smoothstep(-80.0,-55.0,p.x)*(1.0-smoothstep(112.0,132.0,p.x))*(1.0-smoothstep(30.0,50.0,abs(p.y-30.0)));
}
float hierba_hacia_oeste(vec2 p){
 return 1.0-smoothstep(-32.0,38.0,p.x);
}
vec3 arena_de_junco(vec3 detalle){return vec3(.51,.42,.29)*(.92+detalle.r*.25);}
vec3 suelo_bajios_junco(vec2 p,vec3 detalle,float calle){
 float oeste=hierba_hacia_oeste(p);
 float mancha=.5+.24*sin(p.x*.25+sin(p.y*.14))+.26*sin(p.y*.32+p.x*.08);
 float hierba=smoothstep(.64,.87,mancha)*mix(.08,.70,oeste)+oeste*.48;
 hierba*=1.0-calle;
 return mix(arena_de_junco(detalle),vec3(.29,.34,.18)*(.92+detalle.r*.25),clamp(hierba,0.0,1.0));
}
