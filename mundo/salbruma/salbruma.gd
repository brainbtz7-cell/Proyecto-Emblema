extends "res://mundo/nivel_de_prueba.gd"
## Adaptación local del guardado al reubicar Albor, Cayo y Faros.
const TRAZADO := preload("res://mundo/salbruma/trazado_salbruma.gd")
const REVISION := 1
const FAROS_ANTERIOR: Array[Vector2] = [Vector2(-33,-123),Vector2(-20,-127),Vector2(-4,-126),Vector2(11,-129),Vector2(24,-135),Vector2(36,-140),Vector2(49,-147),Vector2(62,-155),Vector2(74,-160),Vector2(84,-161),Vector2(95,-161)]

class RevisionGeografica extends Node:
	func _ready() -> void: add_to_group("persistentes")
	func a_diccionario() -> Dictionary: return {"revision":1}
	func desde_diccionario(_datos: Dictionary) -> void: pass

func _ready() -> void:
	var revision := RevisionGeografica.new()
	revision.name = "Geografia"
	add_child(revision)
	var altura := terreno.altura_en(TRAZADO.GRUTA.x,TRAZADO.GRUTA.y)
	$BloqueoGruta.position.y = altura
	$FondoGruta.position.y = altura+1.48
	super._ready()

## Recibe una copia: la lectura nunca modifica el archivo personal ni sus respaldos.
func adaptar_guardado(nodos: Dictionary) -> Dictionary:
	if nodos.is_empty() or int(nodos.get("Geografia",{}).get("revision",0))>=REVISION: return nodos
	var nuevos := nodos.duplicate(true)
	var datos: Dictionary = nuevos.get("Jugador",{})
	var valores: Variant = datos.get("posicion",[])
	if valores is Array and valores.size()==3 and valores.all(func(v: Variant) -> bool:return v is int or v is float):
		var p := Vector2(valores[0],valores[2])
		var destino := p
		var en_gruta := Rect2(20,-162,9,20).has_point(p)
		if Rect2(96,-201,35,28).has_point(p): destino = TRAZADO.cayo_desde_anterior(p)
		elif Rect2(45,-183,88,43).has_point(p): destino = TRAZADO.albor_desde_anterior(p)
		elif en_gruta: destino = p+TRAZADO.GRUTA-Vector2(24,-147)
		elif p.y < -120 and TRAZADO.distancia_a_tramo(p,FAROS_ANTERIOR)<18:
			var medida := TRAZADO.distancia_y_avance(p,FAROS_ANTERIOR)
			var longitud := _longitud(FAROS_ANTERIOR)
			destino = _punto_en(TRAZADO.HACIA_ALBOR,medida.y/longitud*_longitud(TRAZADO.HACIA_ALBOR))
		if destino!=p:
			var h := terreno.altura_en(destino.x,destino.y)
			datos["posicion"] = [destino.x,h+.15 if en_gruta else maxf(float(valores[1]),h+.15),destino.y]
	nuevos["Geografia"] = {"revision":REVISION}
	return nuevos

func _longitud(tramo: Array[Vector2]) -> float:
	var largo := 0.0
	for i in range(1,tramo.size()): largo += tramo[i-1].distance_to(tramo[i])
	return largo

func _punto_en(tramo: Array[Vector2], distancia: float) -> Vector2:
	for i in range(1,tramo.size()):
		var largo := tramo[i-1].distance_to(tramo[i])
		if distancia<=largo: return tramo[i-1].lerp(tramo[i],distancia/largo)
		distancia -= largo
	return tramo[-1]
