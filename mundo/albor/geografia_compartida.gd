extends RefCounted
## Relieve continental compartido por la vista exterior y el recinto de Albor.
const DISTRIBUCION=preload("res://mundo/albor/distribucion_espacial.tres")
const CAYO:=Vector2(20,-103)
static func sur(x: float) -> float:
	return lerpf(-117,-125,smoothstep(0,21,x))
static func altura(p: Vector2,original: float) -> float:
	if not Rect2(-145,-200,195,110).has_point(p):return original
	var n: Vector3=DISTRIBUCION.invertir(Vector3(p.x,0,p.y))
	var q:=Vector2(n.x,n.z)
	var distancia:=Vector2(maxf(0,maxf(-41-q.x,q.x-21)),maxf(0,maxf(-167-q.y,q.y-sur(q.x)))).length()
	var borde:=7.0 if q.x>21 or q.y>sur(q.x) else 18.0
	var peso:=1-smoothstep(0,borde,distancia)
	# Conserva el cayo y un canal de agua abierto, incluso junto a la nueva ribera.
	peso*=smoothstep(1.35,1.75,((p-CAYO)/Vector2(14.5,10)).length())
	var alto:=lerpf(original,2.0,peso)
	var relieve:=(q-Vector2(-82,-151))/Vector2(34,24)
	var loma:=2+8*exp(-relieve.length_squared())
	var suavizar:=smoothstep(40,57,-q.x)*(1-smoothstep(103,130,-q.x))*(1-smoothstep(15,33,absf(q.y+151)))
	alto=lerpf(alto,loma,suavizar)
	var t:=clampf((-158-q.y)/32.0,0,1)
	var ramal:=lerpf(2.0,3.5,smoothstep(0,1,t))
	var hombro:=(1-smoothstep(13,32,absf(q.x+11)))*smoothstep(162,174,-q.y)*(1-smoothstep(192,207,-q.y))
	alto=lerpf(alto,maxf(alto,ramal+.7*pow(absf(q.x+11)/30,2)),hombro)
	var mezcla:=(1-smoothstep(3.2,10,absf(q.x+11)))*smoothstep(156,160,-q.y)*(1-smoothstep(191,197,-q.y))
	return lerpf(alto,ramal,mezcla)
