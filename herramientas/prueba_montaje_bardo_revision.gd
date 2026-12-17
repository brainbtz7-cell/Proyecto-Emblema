extends "res://herramientas/prueba_bardo_profeta_krabchio.gd"
func correr() -> void:
	root.get_node("Guardado").automatico=false
	Sonido.silencio=true
	var mundo:=Node3D.new()
	root.add_child(mundo)
	current_scene=mundo
	var suelo:=StaticBody3D.new()
	var c:=CollisionShape3D.new()
	var forma:=BoxShape3D.new()
	forma.size=Vector3(100,.2,100)
	c.shape=forma
	c.position.y=-.1
	suelo.add_child(c)
	mundo.add_child(suelo)
	await physics_frame
	await revisar_bardo(mundo)
	print("BARDO_REVISION_VISUAL_FINAL controles=",controles," fallos=",fallos)
	quit(fallos)

## Los clips musicales se revisan con su estado de interpretación activo, como en la aventura.
func pose(figura: Node3D,clip: StringName,t: float) -> void:
	figura.interpretacion_musical=str(clip).begins_with("Tocar")
	figura.interpretacion_sentado=clip==&"TocarSentado"
	figura._process(0)
	await super.pose(figura,clip,t)
