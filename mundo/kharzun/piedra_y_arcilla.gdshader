shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 tono : source_color = vec4(.45,.36,.25,1.0);
uniform float tamano_bloque = 1.2;
uniform float juntas = .010;
varying vec3 punto;
varying vec3 normal_mundo;
float azar(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
void vertex() {
	punto=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	normal_mundo=normalize((MODEL_NORMAL_MATRIX*NORMAL));
}
void fragment() {
	vec3 n=abs(normal_mundo);
	vec2 uv=n.y>.6?punto.xz:(n.z>n.x?punto.xy:punto.zy);
	uv/=tamano_bloque;
	uv.y*=1.6;
	uv.x+=mod(floor(uv.y),2.0)*.5;
	vec2 celda=floor(uv);
	vec2 borde=min(fract(uv),1.0-fract(uv));
	float filtro=max(fwidth(uv.x),fwidth(uv.y));
	float junta=(1.0-smoothstep(juntas-filtro,juntas+filtro,min(borde.x,borde.y)))*(1.0-smoothstep(.16,.5,filtro));
	float grano=azar(floor(punto.xz*31.0)+floor(punto.y*31.0));
	float variacion=mix(.84,1.08,azar(celda));
	ALBEDO=tono.rgb*variacion*mix(.97,1.025,grano)*mix(1.0,.68,junta);
	ROUGHNESS=.94;
	NORMAL_MAP=vec3(.5+(sin(uv.x*6.283)*.025),.5+(cos(uv.y*6.283)*.025),1.0);
	NORMAL_MAP_DEPTH=.4;
}
