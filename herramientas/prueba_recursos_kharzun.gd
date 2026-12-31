extends SceneTree
## Verifica la colocación del lote y el paso físico en el escenario habitual.
const RECURSOS := preload("res://mundo/kharzun/recursos_recibidos.gd")
var controles := 0
var fallos := 0

func _initialize() -> void:
	probar.call_deferred()

func verificar(condicion: bool, descripcion: String) -> void:
	controles += 1
	if not condicion:
		fallos += 1
		push_error(descripcion)

func libre(escena: Node3D, base: Vector3) -> bool:
	var consulta := PhysicsShapeQueryParameters3D.new()
	var silueta := CapsuleShape3D.new()
	silueta.radius = .46
	silueta.height = 2.26
	consulta.shape = silueta
	consulta.transform = Transform3D(Basis.IDENTITY, base + Vector3.UP * 1.18)
	consulta.collision_mask = 1
	return escena.get_world_3d().direct_space_state.intersect_shape(consulta, 1).is_empty()

func probar() -> void:
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.nombre_protagonista = "Revision de recursos"
	Sonido.silencio = true
	var ciudad := load("res://mundo/kharzun/kharzun.tscn").instantiate() as Node3D
	root.add_child(ciudad)
	current_scene = ciudad
	if not ciudad.preparados:
		push_error("El prólogo no terminó de iniciar.")
		quit(1)
		return
	ciudad.vida_del_distrito.automatico = false
	for i in 8:
		await physics_frame
	for nombre in ["cama","silla","mesa_forjador","mesa_ayudante","yunque","horno","latigo","roca_1","roca_2","roca_4","puerta_cueva","pocion"]:
		verificar(RECURSOS.disponible(nombre), "Falta el recurso preparado " + nombre)
	var sala: Node3D = ciudad.habitacion
	verificar(sala.has_node("CamaRecibida") and not sala.has_node("LechoDePiedra"), "Sustitución de la cama y sus volúmenes anteriores")
	verificar(sala.has_node("SillaRecibida") and not sala.has_node("Banco"), "La silla ocupa el lugar del banco")
	for z in [-2.0,-.5,1.5,3.0,4.5]:
		verificar(libre(ciudad, sala.to_global(Vector3(0,0,z))), "Pasillo de la habitación transitable " + str(z))
	var forja: Node3D = ciudad.interior
	verificar(forja.get_node("Horno").has_meta("medidas"), "Horno recibido en lugar del volumen original")
	var mesa := forja.get_node("BancoDeForja") as Node3D
	var yunque := forja.get_node("YunqueDeTrabajo") as Node3D
	var auxiliar := ciudad.vida_del_distrito.banco.get_node("MesaDelAyudante") as Node3D
	var principal: Vector3 = mesa.get_meta("medidas")
	var secundaria: Vector3 = auxiliar.get_meta("medidas")
	verificar(principal.x > secundaria.x and principal.x > secundaria.z, "El tablero más amplio corresponde al Forjador")
	var latigo := mesa.get_node("LatigoSobreLaMesa") as Node3D
	var medida_latigo: Vector3 = latigo.get_meta("medidas")
	verificar(absf(latigo.position.y - float(mesa.get_meta("altura_tablero"))) < .01 and medida_latigo.y < medida_latigo.x*.25,
		"El látigo está tendido sobre la mesa a la altura del tablero")
	verificar(absf(yunque.position.y - float(mesa.get_meta("altura_tablero"))) < .015, "Yunque apoyado sobre el tablero")
	verificar(ciudad.forjador.punto_de_trabajo.global_position.y > yunque.global_position.y, "Punto de trabajo sobre el yunque")
	for punto: Vector3 in [Vector3(0,0,4.5),Vector3(0,0,2),Vector3(0,0,-.5),Vector3(-2.75,0,1.8),Vector3(2.3,0,-1.7)]:
		verificar(libre(ciudad, forja.to_global(punto)), "Paso libre en la forja " + str(punto))
	var boca := ciudad.get_node("AccesoCuevaProhibida") as Node3D
	verificar(boca.has_node("EntradaRocosaRecibida") and not boca.has_node("BovedaDeLaCueva"), "Una sola fachada activa en la boca")
	for x: float in [-.8,0,.8]:
		for z: float in [0,1,2,3,5]:
			verificar(libre(ciudad, boca.to_global(Vector3(x,0,z))), "Vano y aproximación transitables " + str(Vector2(x,z)))
	verificar(ciudad.has_node("FormacionesRecibidas") and not ciudad.has_node("RocaPerimetral"), "Macizos reemplazan las rocas anteriores")
	var marcado: Node3D = ciudad.cueva.figura
	var enlace := marcado.find_child("ArmaDelDuelo", true, false) as BoneAttachment3D
	verificar(enlace != null and enlace.bone_name == "ManoDerecho" and enlace.has_node("ModeloMeshy"),
		"El Marcado sostiene su espada en el recinto")
	var copia := marcado.duplicate() as Node3D
	ciudad.cueva.recinto.add_child(copia)
	copia.activar_equipo_del_duelo()
	verificar(copia.find_children("ArmaDelDuelo*", "BoneAttachment3D", true, false).size() == 1,
		"La copia de combate conserva una sola espada")
	guardado.automatico = false
	ciudad.queue_free()
	await process_frame
	print("RECURSOS_KHARZUN_FINAL controles=", controles, " fallos=", fallos)
	quit(0 if fallos == 0 else 1)
