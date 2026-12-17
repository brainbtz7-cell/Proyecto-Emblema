extends Terreno
## Referencia local de Albor: terrazas firmes y transición suave hacia el río.
## No modifica el continente ni sus actores originales.
@export var meseta := Rect2(-37,-162,56,43)
@export var transicion := 4.0
var fuente: Terreno
var cota := 1.0
func _ready() -> void:pass
func preparar(original: Terreno) -> void:
	fuente=original
	cota=maxf(.8,fuente.altura_en(-8,-140))
	_malla=fuente._malla
	_alturas=fuente._alturas
	material=fuente.material
func altura_en(x: float,z: float) -> float:
	var fuera:=maxf(maxf(meseta.position.x-x,x-meseta.end.x),maxf(meseta.position.y-z,z-meseta.end.y))
	return lerpf(cota,fuente.altura_en(x,z),smoothstep(0,transicion,fuera))

static func calcular(original: Terreno,x: float,z: float) -> float:
	var area:=Rect2(-37,-162,56,43)
	var fuera:=maxf(maxf(area.position.x-x,x-area.end.x),maxf(area.position.y-z,z-area.end.y))
	return lerpf(maxf(.8,original.altura_en(-8,-140)),original.altura_en(x,z),smoothstep(0,4,fuera))
