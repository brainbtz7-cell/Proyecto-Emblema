// Fondo y oclusión del título consultan exactamente el mismo punto de la ilustración.
vec2 coordenadas_cueva(vec2 uv,float tiempo,float velocidad,float amplitud) {
	vec2 margen=smoothstep(vec2(0.0),vec2(0.04),uv)*(vec2(1.0)-smoothstep(vec2(0.96),vec2(1.0),uv));
	float corriente=tiempo*velocidad;
	vec2 onda=vec2(sin(uv.y*13.0+corriente)+0.35*sin(uv.x*9.0-uv.y*7.0-corriente*0.63),sin(uv.x*11.0-corriente*0.71)+0.35*sin(uv.y*8.0+uv.x*5.0+corriente*0.47))/1.35;
	return clamp(uv+onda*amplitud*margen.x*margen.y,vec2(0.0),vec2(1.0));
}
