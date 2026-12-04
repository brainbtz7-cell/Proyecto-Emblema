@tool
extends RefCounted
## Biblioteca original compartida. Cambia el exterior sin reemplazar servicios ni sus colisiones.
const BIBLIOTECA := "res://mundo/junco_muestra/modelos/"

static func modelo(nombre: String,planta: Vector2,alto: float,base: Vector2) -> Node3D:
	var visual := (load(BIBLIOTECA+nombre+".glb") as PackedScene).instantiate() as Node3D
	visual.scale = Vector3(planta.x/base.x,alto/2.85,planta.y/base.y)
	visual.position.y = .23-.82*visual.scale.y
	return visual

static func adaptar_servicio(servicio: Node3D,nombre: String,base: Vector2) -> void:
	var exterior: Node3D = servicio.get("_exterior")
	for hijo in exterior.get_children():hijo.queue_free()
	var planta: Vector2 = servicio.get("planta")
	var visual := modelo(nombre,planta,servicio.get("altura"),base)
	visual.rotation.y = PI
	exterior.add_child(visual)
	var corte := preload("res://mundo/junco/corte_de_galeria.gd").new()
	corte.set("servicio",servicio)
	corte.set("modelo",visual)
	servicio.add_child(corte)
	galeria(servicio,planta,-1)

static func galeria(padre: Node3D,planta: Vector2,frente: int) -> void:
	var fisica := Node3D.new()
	fisica.name = "GaleriaDeJunco"
	padre.add_child(fisica)
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "Plataforma"
	cuerpo.position = Vector3(0,.15,frente*(planta.y/2+1))
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(planta.x+.8,.16,2.6)
	forma.shape = caja
	fisica.add_child(cuerpo)
	cuerpo.add_child(forma)
	cuerpo = StaticBody3D.new()
	cuerpo.name = "Rampa"
	forma = CollisionShape3D.new()
	var rampa := ConvexPolygonShape3D.new()
	var puntos := PackedVector3Array()
	for x in [-1.4,1.4]:
		puntos.append(Vector3(x,0,frente*(planta.y/2+3.8)))
		puntos.append(Vector3(x,.24,frente*(planta.y/2+2.5)))
		puntos.append(Vector3(x,.24,frente*(planta.y/2+.4)))
		puntos.append(Vector3(x,0,frente*(planta.y/2+.4)))
	rampa.points = puntos
	forma.shape = rampa
	fisica.add_child(cuerpo)
	cuerpo.add_child(forma)
