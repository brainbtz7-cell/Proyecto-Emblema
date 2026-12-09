extends "res://herramientas/prueba_exploracion_bajios.gd"
## Modelos, contratos de gestos y encuentro del bardo en un suelo aislado de prueba.
const ROSTRO := preload("res://encargos/puerto_albor_rostro_del_engano.tres")
const ENCUENTRO := "res://personajes/encuentro_bardo.tscn"

func elegir(indice: int) -> void:
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	var opciones: Control = interfaz.dialogo.get_node("Caja/Columna/Opciones")
	if opciones.get_child_count()<=indice:
		verificar(false,"opción de encuentro disponible")
		return
	opciones.get_child(indice).pressed.emit()
	await cuadros()
	await create_timer(.25).timeout

func revisar_modelo(modelo: FiguraHabitante, nombre: String) -> void:
	verificar(modelo.esqueleto.get_bone_count()==21,nombre+": articulación compartida de 21 huesos")
	verificar(modelo.find_children("*","CollisionObject3D",true,false).is_empty(),nombre+": visual sin colisiones nuevas")
	var caja := RasgoAnomalo._caja_del_modelo(modelo)
	verificar(caja.size.y>2.0 and caja.size.y<2.6,nombre+": escala completa de ropa y accesorios")
	var pesos_validos := true
	var superficies := 0
	for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		for i in malla.mesh.get_surface_count():
			superficies += 1
			var datos := malla.mesh.surface_get_arrays(i)
			var pesos: PackedFloat32Array = datos[Mesh.ARRAY_WEIGHTS]
			var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
			if pesos.is_empty() or pesos.size()%vertices.size()!=0:pesos_validos = false;continue
			var por_vertice := floori(float(pesos.size())/vertices.size())
			for j in vertices.size():
				var suma := 0.0
				for k in por_vertice:suma += pesos[j*por_vertice+k]
				if not is_equal_approx(suma,1):pesos_validos = false
	verificar(superficies>5 and pesos_validos,nombre+": todos los vértices conservan pesos de piel válidos")

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	ruta = "res://.godot/profeta_bardo_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	var registros: Array[Dictionary] = []
	for cadena: CadenaDeEncargos in [preload("res://encargos/cadenas/puerto_junco.tres"),preload("res://encargos/cadenas/puerto_albor.tres")]:
		for id: StringName in cadena.encargos:registros.append({"id":str(id),"estado":1 if id==ROSTRO.id else 3,"avance":0 if id==ROSTRO.id else 100})
	registros.append({"id":"la_voz_desenmascara_al_impostor","estado":1,"avance":0})
	root.get_node("Encargos").desde_diccionario({"encargos":registros})
	change_scene_to_file(ESCENA)
	await scene_changed
	await fisica(35)
	jugador = current_scene.get_node("Jugador")
	var profeta: CharacterBody3D = current_scene.get_node("IntrigaAlbor/Profeta")
	var figura: FiguraProfeta = profeta.get_node("Modelo")
	verificar(profeta.vida_de_combate==22 and profeta.dano_de_combate==5 and profeta.limite_de_turnos==15 and profeta.ficha_de_combate!=null and profeta.ficha_de_combate.es_jefe,"profeta conserva PV y límite con ficha del motor actual")
	revisar_modelo(figura,"Profeta")
	var posicion := profeta.global_transform
	figura.ajustar_relieve = false
	figura.preparar_golpe(.04,.04,.06,1)
	figura._golpe.pause()
	figura._golpe.custom_step(.065)
	verificar(figura._gesto>.1,"gesto de ataque responde al contrato existente")
	figura._golpe.custom_step(.15)
	verificar(absf(figura._gesto)<.001 and profeta.global_transform.is_equal_approx(posicion),"gesto vuelve al reposo sin mover cuerpo físico")
	figura.poner_guardia(true)
	await cuadros()
	verificar(figura._guardia==1,"guardia visual disponible")
	figura.preparar_postura(0)
	figura.recibir_impacto(2,false)
	verificar(figura._guardia==0 and figura._retroceso>0,"bajar guardia y reacción visual compartidos")
	await create_timer(.4).timeout
	verificar(absf(figura._retroceso)<.001,"impacto regresa sin pose retenida")
	var campana := current_scene.get_node("Bardo")
	var sitio: Vector2 = campana.apariciones.punto_bosque
	verificar(campana.visible and not campana.unido and campana.bonos_de_cancion().is_empty() and Vector2(campana.position.x,campana.position.z).distance_to(sitio)<.2,"partida avanzada en Albor conserva al Bardo en el bosque sin reclutar")
	var bardo: CharacterBody3D = load(ENCUENTRO).instantiate()
	bardo.name = "BardoDePrueba"
	current_scene.add_child(bardo)
	await cuadros()
	revisar_modelo(bardo.get_node("Modelo"),"Bardo")
	verificar(not bardo.visible and not bardo.get_node("Interactuable").disponible,"encuentro respeta la misión de viaje requerida")
	# Suelo independiente: ninguna geometría de la campaña se modifica para esta comprobación.
	var piso := StaticBody3D.new()
	piso.position = Vector3(1000,4.5,1000)
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(20,1,20)
	forma.shape = caja
	piso.add_child(forma)
	current_scene.add_child(piso)
	jugador.set_physics_process(false)
	jugador.teletransportar(Vector3(1000,5,1000))
	bardo.position = Vector3(1001.1,5,1000)
	bardo.encargo_requerido = null
	bardo._actualizar()
	await fisica(20)
	await tecla(KEY_E)
	verificar(interfaz.dialogo.abierto and interfaz.dialogo.get_node("Caja/Columna/Texto").text.contains("Tableta"),"E presenta el sueño desde el lugar del encuentro")
	await elegir(1)
	verificar(not bardo.unido,"rechazar de momento no recluta")
	await tecla(KEY_E)
	await elegir(0)
	await elegir(2)
	verificar(bardo.unido and not interfaz.dialogo.abierto,"aceptar incorpora al acompañante del encuentro preparado")
	var antes := bardo.global_position
	bardo._jugador = null
	jugador.teletransportar(Vector3(1006,5,1000))
	await fisica(100)
	verificar(bardo.global_position.x>antes.x+1.5 and bardo.global_position.distance_to(jugador.global_position)<3,"acompaña por huellas sin obstaculizar al jugador")
	verificar(bardo.collision_layer==0 and bardo.is_on_floor(),"acompañante apoyado que no bloquea personaje o cámara")
	var datos: Dictionary = bardo.a_diccionario()
	var copia: CharacterBody3D = load(ENCUENTRO).instantiate()
	current_scene.add_child(copia)
	copia.desde_diccionario(datos)
	verificar(copia.unido and copia.position.is_equal_approx(bardo.position) and copia.visible,"estado de encuentro y apoyo restaurables")
	copia.desde_diccionario({"unido":"si","posicion":[NAN,0,0]})
	verificar(not copia.unido and copia.position.is_finite(),"datos inválidos no reclutan ni introducen posiciones no finitas")
	copia.queue_free()
	guardado.automatico = false
	current_scene.queue_free()
	await cuadros()
	Sonido._cache.clear()
	print("PROFETA_BARDO_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
