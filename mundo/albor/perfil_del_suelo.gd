extends Terreno
## Meseta, laderas terrestres amplias y hombros del ramal comparten la misma altura física.
@export var meseta:=Rect2(-37,-162,56,43)
@export var transicion:=4.0
@export var transicion_terrestre:=14.0
var fuente: Terreno
var cota:=1.0
func _ready() -> void:pass
func preparar(original: Terreno) -> void:
	fuente=original;cota=maxf(.8,fuente.altura_en(-8,-140))
	_malla=fuente._malla;_alturas=fuente._alturas;material=fuente.material
func altura_en(x: float,z: float) -> float:
	return _altura_del_recinto(fuente,x,z,meseta,transicion,transicion_terrestre,cota)
static func calcular(original: Terreno,x: float,z: float) -> float:
	return _altura_del_recinto(original,x,z,Rect2(-37,-162,56,43),4,14,maxf(.8,original.altura_en(-8,-140)))
static func _altura_del_recinto(original: Terreno,x: float,z: float,area: Rect2,borde: float,tierra: float,nivel: float) -> float:
	var fuera:=maxf(maxf(area.position.x-x,x-area.end.x),maxf(area.position.y-z,z-area.end.y))
	var amplitud:=tierra if x<area.position.x or z<area.position.y else borde
	var alto:=lerpf(nivel,original.altura_en(x,z),smoothstep(0,amplitud,fuera))
	# Sustituye el antiguo corte vertical del fondo por una loma amplia de tierra.
	var relieve:=(Vector2(x,z)-Vector2(-82,-151))/Vector2(34,21)
	var ladera:=nivel+8*exp(-relieve.length_squared())
	var suavizar:=smoothstep(37,47,-x)*(1-smoothstep(105,130,-x))*(1-smoothstep(15,30,absf(z+151)))
	alto=lerpf(alto,ladera,suavizar)
	var t:=clampf((-158-z)/32.0,0,1)
	var ramal:=lerpf(nivel,3.5,smoothstep(0,1,t))
	var mezcla:=(1-smoothstep(3.2,9,absf(x+11)))*smoothstep(156,160,-z)*(1-smoothstep(191,197,-z))
	return lerpf(alto,ramal,mezcla)
