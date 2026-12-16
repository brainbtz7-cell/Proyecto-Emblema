extends SceneTree
## Figuras reales sin abrir el mundo; verifica escala, colisión, arena y cadencia.
var controles := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles+=1
	if not valor:fallos+=1
	print("TAMANO_CACERIAS: ",texto," = ",valor)
func correr() -> void:
	root.get_node("Guardado").automatico=false
	Sonido.silencio=true
	var mundo:=Node3D.new()
	root.add_child(mundo)
	current_scene=mundo
	for especie in ["uscita","escarion","krabchio","desgarracarnes"]:
		var animal: Node3D=load("res://fauna/%s_especial.tscn"%especie).instantiate()
		var original: Node3D=animal.modelo_visual.instantiate()
		var escala_original:=original.scale
		original.free()
		var colision: Node3D=animal.get_node("Colision")
		var posicion_previa:=colision.position
		var escala_previa:=colision.scale
		mundo.add_child(animal)
		animal.set_physics_process(false)
		animal._modelo.set_process(false)
		verificar(animal._modelo.scale.is_equal_approx(escala_original*1.3),especie+" figura 30 % mayor")
		verificar(colision.scale.is_equal_approx(escala_previa*1.3) and colision.position.is_equal_approx(posicion_previa*1.3),especie+" colisión y altura acompañan el tamaño")
		var copia: Node3D=animal._modelo.duplicate()
		mundo.add_child(copia)
		copia.set_process(false)
		verificar(copia.scale.is_equal_approx(animal._modelo.scale),especie+" copia de combate conserva tamaño sin duplicar aumento")
		animal.velocity=Vector3(1.3,0,0)
		await physics_frame
		animal.move_and_slide()
		animal._animar(0)
		var real: Vector3=animal.get_real_velocity()
		var esperada:=Vector2(real.x,real.z).length()/1.3
		verificar(real.length()>1.0 and absf(animal._modelo._rapidez-esperada)<.01,especie+" cadencia usa el desplazamiento físico con tamaño mayor")
		copia.queue_free()
		animal.queue_free()
		await process_frame
	var comun: Node3D=load("res://fauna/uscita.tscn").instantiate()
	mundo.add_child(comun)
	comun.set_physics_process(false)
	verificar(comun.caceria_de_clase==&"" and comun.get_node("Colision").scale.is_equal_approx(Vector3.ONE),"fauna común conserva tamaño y colisión")
	current_scene=null
	mundo.queue_free()
	await process_frame
	print("TAMANO_CACERIAS_FINAL controles=",controles," fallos=",fallos)
	quit(fallos)
