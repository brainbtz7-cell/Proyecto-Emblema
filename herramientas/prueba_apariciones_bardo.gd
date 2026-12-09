extends SceneTree
## Secuencia ambiental, guardado anterior/nuevo, manos musicales y compañía original.
var mundo: Node3D
var jugador: CharacterBody3D
var bardo: CharacterBody3D
var apariciones: Node
var interfaz: Node
var guardado: Node
var total := 0
var fallos := 0

func _initialize() -> void:call_deferred("correr")
func comprobar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("APARICIONES_BARDO: ",texto," = ",valor)
func fisica(n := 10) -> void:
	for i in n:await physics_frame
func enlazar() -> void:
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	bardo = mundo.get_node("Bardo")
	apariciones = bardo.get_node("Apariciones")
func avanzar() -> void:
	interfaz.dialogo._terminar_de_escribir()
	interfaz.dialogo._avanzado.emit()
	await fisica(5)
func elegir(indice: int) -> void:
	interfaz.dialogo._terminar_de_escribir()
	await fisica(2)
	var opciones: Node = interfaz.dialogo.get_node("Caja/Columna/Opciones")
	comprobar(opciones.get_child_count()>indice,"opción de compañía disponible")
	if opciones.get_child_count()>indice:opciones.get_child(indice).pressed.emit()
	await fisica(5)

func registrar_pose(figura: FiguraHabitante,base: Node3D,nombre: String) -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():return
	DirAccess.make_dir_recursive_absolute(args[0])
	var superficies: Array[Dictionary] = []
	for malla: MeshInstance3D in figura.find_children("*","MeshInstance3D",true,false):
		for s in malla.mesh.get_surface_count():
			var datos := malla.mesh.surface_get_arrays(s)
			var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
			var huesos: PackedInt32Array = datos[Mesh.ARRAY_BONES]
			var pesos: PackedFloat32Array = datos[Mesh.ARRAY_WEIGHTS]
			var puntos: Array = []
			var enlaces := pesos.size()/vertices.size()
			for v in vertices.size():
				var p := Vector3.ZERO
				for k in enlaces:
					var peso := pesos[v*enlaces+k]
					if peso <= 0:continue
					var enlace := huesos[v*enlaces+k]
					var i := figura.esqueleto.find_bone(malla.skin.get_bind_name(enlace))
					p += (figura.esqueleto.get_bone_global_pose(i)*malla.skin.get_bind_pose(enlace)*vertices[v])*peso
				p = base.to_local(figura.esqueleto.to_global(p))
				puntos.append([p.x,-p.z,p.y])
			var material := malla.get_active_material(s) as StandardMaterial3D
			var color := material.albedo_color.srgb_to_linear() if material else Color.WHITE
			var indices: PackedInt32Array = datos[Mesh.ARRAY_INDEX]
			superficies.append({"vertices":puntos,"indices":Array(indices),"color":[color.r,color.g,color.b,1.0]})
	FileAccess.open(args[0].path_join(nombre+".json"),FileAccess.WRITE).store_string(JSON.stringify(superficies))

func correr() -> void:
	Sonido.silencio = true
	interfaz = root.get_node("Interfaz")
	guardado = root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/apariciones_bardo_%d.json"%OS.get_process_id()
	root.get_node("Encargos").desde_diccionario({})
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(50)
	enlazar()
	interfaz.establecer_en_menu_principal(false)
	comprobar(apariciones.preparada and apariciones.momento == apariciones.Momento.JUNCO,"primera aparición preparada en Junco")
	comprobar(bardo.global_position.distance_to(mundo.get_node("Pescador").global_position)<2.5,"Bardo conversando junto al pescador")
	comprobar(not bardo.unido and bardo.bonos_de_cancion().is_empty(),"aparición temprana no recluta ni otorga beneficios")
	comprobar(not interfaz.dialogo.abierto,"no interrumpe a distancia")
	var inicio := bardo.global_position
	jugador.teletransportar(inicio+Vector3(0,.1,2.7))
	await fisica(30)
	comprobar(interfaz.dialogo.abierto and apariciones.saludo_junco,"aproximarse inicia el saludo automático")
	comprobar(root.get_node("Encargos").historial().is_empty(),"saludo conserva las misiones sin aceptar ninguna")
	await avanzar()
	var limite := Time.get_ticks_msec()+17000
	while apariciones.momento != apariciones.Momento.ESPERANDO and Time.get_ticks_msec()<limite:await physics_frame
	comprobar(apariciones.momento == apariciones.Momento.ESPERANDO and not bardo.visible,"sale de Junco y espera la primera entrega")
	comprobar(apariciones._paso == apariciones._ruta_salida.size(),"completa físicamente su ruta sin necesitar el respaldo de salida")
	var lomos: Resource = load("res://encargos/puerto_junco_pescador_lomos.tres")
	root.get_node("Encargos").aceptar(lomos)
	for i in 7:root.get_node("Encargos").contar(lomos.clave_de_conteo,StringName("lomo%d"%i))
	comprobar(not bardo.visible,"cumplido sin entregar todavía no muestra al músico")
	root.get_node("Encargos").entregar(lomos)
	comprobar(apariciones.momento==apariciones.Momento.BOSQUE and bardo.visible,"entregar la primera misión habilita el bosque")
	comprobar(bardo.global_position.distance_to(inicio)>50,"segunda aparición en otro lugar")
	comprobar(apariciones._musical.visible and not bardo.get_node("Modelo").visible,"una sola figura visible, sentada y musical")
	jugador.teletransportar(bardo.global_position+Vector3(0,.1,2.5))
	await fisica(15)
	var figura := apariciones._musical as FiguraHabitante
	comprobar(figura.esqueleto.get_bone_count()==24,"copia con laúd independiente y dos apoyos de manos")
	var finitas := true
	for i in figura.esqueleto.get_bone_count():finitas = finitas and figura.esqueleto.get_bone_global_pose(i).is_finite()
	comprobar(finitas,"pose musical finita")
	comprobar(figura.esqueleto.find_bone("Cuello")>=0 and figura.esqueleto.find_bone("Cabeza")>=0,"contrato de huesos conservado al exportar")
	for sufijo: String in ["Derecho","Izquierdo"]:
		var mano := figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("Mano"+sufijo)).origin
		var apoyo := figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("ApoyoMano"+sufijo)).origin
		if sufijo == "Izquierdo":apoyo = figura.esqueleto.to_local(figura.esqueleto.to_global(apoyo)+figura.global_basis*figura.get("ajuste_mano_izquierda"))
		print("MANO_MUSICAL ",sufijo," distancia=",mano.distance_to(apoyo))
		comprobar(mano.distance_to(apoyo)<.09,"mano en el instrumento: "+sufijo)
	comprobar(apariciones._voz.stream.get_length()>10 and apariciones._voz.stream.loop_mode==1,"frase musical original en bucle")
	comprobar(apariciones.nivel_musica_en(12)<apariciones.nivel_musica_en(3) and apariciones.nivel_musica_en(3)<-18,"música suave con distancia horizontal")
	comprobar(not apariciones._voz.playing,"prueba silenciosa no reproduce audio")
	registrar_pose(figura,bardo,"bardo_sentado")
	bardo.get_node("Interactuable").usar(jugador)
	await fisica(5)
	comprobar(interfaz.dialogo.abierto and apariciones.saludo_bosque,"E permite hablar en el bosque")
	await avanzar()
	comprobar(not bardo.unido and bardo.bonos_de_cancion().is_empty(),"charla del bosque conserva el reclutamiento para Riscabruna")
	comprobar(guardado.guardar() and guardado.cargar(),"guardado y carga reales aislados")
	await scene_changed
	await fisica(50)
	enlazar()
	comprobar(apariciones.saludo_junco and apariciones.saludo_bosque and apariciones.momento == apariciones.Momento.BOSQUE,"continuar conserva las dos apariciones")
	jugador.teletransportar(mundo.get_node("Pescador").global_position+Vector3(0,.1,2.5))
	await fisica(30)
	comprobar(not interfaz.dialogo.abierto,"volver a Junco no repite el saludo")
	root.get_node("Encargos").desde_diccionario({"encargos":[{"id":"puerto_junco_pescador_lomos","estado":1,"avance":0}]})
	bardo.desde_diccionario({"unido":false})
	await fisica(5)
	comprobar(apariciones.saludo_junco and apariciones.momento == apariciones.Momento.ESPERANDO,"partida con misión sin entregar espera sin repetir la llegada")
	var entregas: Array[Dictionary] = []
	for cadena: String in ["puerto_junco","puerto_albor"]:
		for id: StringName in load("res://encargos/cadenas/%s.tres"%cadena).encargos:
			entregas.append({"id":str(id),"estado":3,"avance":load("res://encargos/%s.tres"%id).cantidad})
	entregas.append({"id":"la_voz_misterios_de_la_montana","estado":1,"avance":0})
	root.get_node("Encargos").desde_diccionario({"encargos":entregas})
	await fisica(5)
	comprobar(root.get_node("Encargos").cadena_completa(preload("res://encargos/cadenas/puerto_albor.tres")),"siete entregas de Albor conservadas al habilitar el encuentro")
	comprobar(apariciones.momento == apariciones.Momento.DEFINITIVO and not apariciones._musical.visible,"misión posterior devuelve al encuentro definitivo")
	comprobar(Vector2(bardo.position.x,bardo.position.z).distance_to(TrazadoSalbruma.BARDO)<.2,"posición original rumbo a Riscabruna")
	jugador.teletransportar(bardo.global_position+Vector3(0,.1,1))
	await fisica(30)
	bardo.get_node("Interactuable").usar(jugador)
	await fisica(5)
	await elegir(0)
	comprobar(not bardo.visible and not bardo.get_node("Interactuable").disponible,"compañero unido aparece solo en HUD, sin robar E")
	comprobar(bardo.unido and not bardo.bonos_de_cancion().is_empty(),"compañía y canción original siguen funcionando")
	comprobar(get_nodes_in_group("acompanantes").filter(func(n: Node) -> bool:return mundo.is_ancestor_of(n)).size()==1,"una sola identidad del Bardo, sin compañeros duplicados")
	var instructor := mundo.get_node("InstructorJunco/Modelo").get_child(0)
	comprobar(instructor.scene_file_path.ends_with("instructor_albatros.tscn") and instructor.esqueleto.get_bone_count()==21,"instructor usa su copia refinada y conserva el rig")
	registrar_pose(instructor,instructor,"instructor_refinado")
	guardado.borrar()
	mundo.queue_free()
	await fisica(2)
	print("APARICIONES_BARDO_FINAL: ",total," comprobaciones, fallos=",fallos)
	quit(0 if fallos == 0 else 1)
