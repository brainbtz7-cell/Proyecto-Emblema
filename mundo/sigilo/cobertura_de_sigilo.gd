@tool
extends StaticBody3D
## Caja original con volumen real de cobertura; mover el nodo mueve también su colisión.
@export var tamano := Vector3(4,1.9,2.2):
	set(valor):
		tamano = valor.max(Vector3.ONE*.2)
		_reconstruir.call_deferred()
@export var color := Color("785743"):
	set(valor):
		color = valor
		_reconstruir.call_deferred()
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
const ACABADO := preload("res://shaders/material_costero.gdshader")

func _ready() -> void: _reconstruir.call_deferred()

func _reconstruir() -> void:
	if not is_node_ready(): return
	for hijo in get_children():
		if hijo.name!="Forma" and not String(hijo.name).begins_with("CajaConFlejes"): continue
		remove_child(hijo)
		hijo.queue_free()
	var forma := CollisionShape3D.new()
	forma.name = "Forma"
	var caja := BoxShape3D.new()
	caja.size = tamano
	forma.shape = caja
	add_child(forma)
	var madera := ShaderMaterial.new()
	madera.shader = ACABADO
	madera.set_shader_parameter("color",color)
	madera.set_shader_parameter("acabado",0)
	var taller := TALLER.new()
	taller.bloque(Vector3.ZERO,tamano,madera)
	var fleje := StandardMaterial3D.new()
	fleje.albedo_color = Color("ad845d")
	fleje.roughness = 1
	for lado in [-1,1]:
		taller.bloque(Vector3(0,tamano.y*.31,lado*(tamano.z*.5+.015)),Vector3(tamano.x*.92,.09,.04),fleje)
		taller.bloque(Vector3(0,-tamano.y*.31,lado*(tamano.z*.5+.015)),Vector3(tamano.x*.92,.09,.04),fleje)
	taller.terminar(self,"CajaConFlejes")
