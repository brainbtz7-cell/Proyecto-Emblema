extends Terreno
## El recinto muestrea el mismo suelo que sostiene las fachadas de la vista exterior.
const DISTRIBUCION=preload("res://mundo/albor/distribucion_espacial.tres")
var fuente: Terreno
var cota:=2.0
func _ready() -> void:pass
func preparar(original: Terreno) -> void:
	fuente=original
	_malla=fuente._malla;_alturas=fuente._alturas;material=fuente.material
func altura_en(x: float,z: float) -> float:
	return calcular(fuente,x,z)
static func calcular(original: Terreno,x: float,z: float) -> float:
	var p: Vector3=DISTRIBUCION.distribuir(Vector3(x,0,z))
	return original.altura_en(p.x,p.z)
