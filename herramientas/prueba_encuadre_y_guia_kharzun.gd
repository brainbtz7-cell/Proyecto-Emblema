extends SceneTree
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("ENCUADRE_KHARZUN: ",texto," = ",ok)
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	var ciudad: Node3D=load("res://herramientas/dobles/kharzun_antico_acotado.tscn").instantiate();root.add_child(ciudad)
	var nodo:=Node3D.new();var modelo:=PackedScene.new();modelo.pack(nodo);nodo.free()
	for i in 3:
		var puesto: Node3D=load("res://mundo/kharzun/puesto_kharzun.gd").new();puesto.modelo=modelo;puesto.position=Vector3(64,0,18) if i==2 else Vector3(i*13,0,13);ciudad.add_child(puesto);ciudad.duelos.append(puesto)
	ciudad.duelos[2].mirar_hacia(Vector3(46,0,18));ciudad.actualizar_puestos()
	verificar(not ciudad.duelos[2].visible,"veterano ausente antes de las pruebas")
	ciudad.estado.aplicar("encargo_forja");ciudad.estado.aplicar("duelo_0");ciudad.actualizar_puestos()
	verificar(not ciudad.duelos[2].visible,"primera victoria todavía no hace aparecer al veterano")
	ciudad.estado.aplicar("duelo_1");ciudad.actualizar_puestos()
	verificar(ciudad.duelos[2].visible and not ciudad.duelos[2].zona.disponible,"segunda victoria hace aparecer al veterano sin saltar la forja")
	ciudad.estado.aplicar("forjar");ciudad.actualizar_puestos()
	verificar(ciudad.duelos[2].zona.disponible,"veterano disponible al recibir el arma")
	var frente: Vector3=-ciudad.duelos[2].figura.global_basis.z
	verificar(frente.dot(Vector3.LEFT)>.99,"veterano orientado hacia la puerta oeste")
	var combate:=CombateDomador.new()
	verificar(not combate.puede({"datos":{"level":1},"turno":0},{"id":"marca_rastreo"}),"motor también rechaza Rastreo en nivel uno")
	verificar(combate.puede({"datos":{"level":2},"turno":0},{"id":"marca_rastreo"}),"motor permite Rastreo al alcanzar nivel dos")
	var arena:=ArenaDeCombate.new();root.add_child(arena)
	var escenario:=Node3D.new();root.add_child(escenario)
	var terreno: Node3D=load("res://mundo/kharzun/suelo_kharzun.gd").new();terreno.name="Terreno";escenario.add_child(terreno)
	var piso:=MeshInstance3D.new();piso.mesh=PlaneMesh.new();terreno.add_child(piso)
	var coliseo:=Node3D.new();coliseo.position=Vector3(64,0,18);escenario.add_child(coliseo)
	load("res://mundo/kharzun/graderio.gd").construir(coliseo,StandardMaterial3D.new())
	var propio:=Node3D.new();var rival:=Node3D.new();escenario.add_child(propio);escenario.add_child(rival)
	propio.position=Vector3(-4,.05,13);rival.position=Vector3(13,.05,13)
	var a:=propio.global_transform;var b:=rival.global_transform;var centro:=Vector3(64,.05,18)
	rival.set_meta("encuadre_combate",{"centro":centro});arena.presentar(propio,rival)
	verificar(arena.entorno.origen.is_equal_approx(centro),"decorado se centra dentro del coliseo")
	verificar(arena.entorno.has_node("GradasAmpliadas"),"graderío hueco no se oculta por su caja envolvente")
	verificar(arena.modelo_propio.position.is_equal_approx(Vector3(centro.x,0,centro.z)+arena.posicion_propia) and arena.modelo_rival.position.is_equal_approx(Vector3(centro.x,0,centro.z)+arena.posicion_rival),"copias de combatientes sobre la arena")
	verificar(propio.global_transform==a and rival.global_transform==b,"encuentro exterior conserva sus cuerpos y posiciones")
	arena.limpiar();rival.remove_meta("encuadre_combate");arena.presentar(propio,rival)
	verificar(arena.entorno.origen.is_equal_approx((a.origin+b.origin)*.5),"otros encuentros mantienen el encuadre original")
	arena.limpiar();arena.free();escenario.free();ciudad.free()
	for i in 6:await process_frame
	print("ENCUADRE_KHARZUN_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
