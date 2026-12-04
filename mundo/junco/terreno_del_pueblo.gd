@tool
extends "res://mundo/junco/terreno_de_junco.gd"
## Continente al oeste; el río comienza en el muelle y termina en la ribera opuesta.
## Coordenadas técnicas del mismo camino que se ve antes de entrar al pueblo.
const DESFASE_BAJIOS := Vector2(82,26)
@export var inicio_ribera := 103.0
@export var otra_orilla := 210.0
var nativo: Terreno
func _ready() -> void:
	nativo = get_parent().get_parent().get_node_or_null("Terreno") as Terreno
	super._ready()
func _calcular_altura(_ruido: FastNoiseLite,x: float,z: float) -> float:
	var ciudad_x := x+global_position.x
	var h := 1.25+.025*sin(ciudad_x*.4)*sin(z*.4)
	if ciudad_x < -38 and nativo:
		var original := nativo.altura_en(ciudad_x+DESFASE_BAJIOS.x,z+DESFASE_BAJIOS.y)
		h = lerpf(h,original,(1.0-smoothstep(-58,-38,ciudad_x)))
	var curva := sin(z*.012)*5.0*smoothstep(20,55,absf(z))
	var costa := inicio_ribera+curva
	var salida := smoothstep(costa,costa+10,ciudad_x)
	var llegada := smoothstep(otra_orilla+curva,otra_orilla+curva+15,ciudad_x)
	h = lerpf(h,-5.0,salida)
	var tierra_lejana := 2.6+sin(z*.025)*.6+sin(ciudad_x*.04)*.5
	return lerpf(h,tierra_lejana,llegada)
