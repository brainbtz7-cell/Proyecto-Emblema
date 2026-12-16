extends "res://herramientas/prueba_domador_integrado.gd"
## Prepara avistamientos y N3 de Canteras; ejecuta puntos físicos, cuatro duelos y carga reales.
func variante_prueba() -> String:return "domador"
func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.clase_inicial="Explorador"
	guardado.subclase_inicial=variante_prueba()
	guardado.ruta="res://.godot/cacerias_%s_%d.json"%[variante_prueba(),OS.get_process_id()]
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(45)
	enlazar()
	jugador.get_node("AvistamientoDeFauna").set_physics_process(false)
	var c: CaceriasDelExplorador=jugador.estilo_de_pelea.cacerias
	var puesto: Node3D=mundo.get_node("CaceriaDeClase")
	for ficha: Resource in c.kit.definiciones_de_caceria:
		if str(ficha.especie)=="desgarracarnes":
			jugador.progreso.nivel=3
			jugador.nivel_de_prueba=3
		jugador.pv_actuales=jugador.salud_maxima()
		jugador.avistar_fauna(CaceriasDelExplorador.ESPECIES[ficha.especie])
		if ficha.encargo_de_desbloqueo!=&"":
			var encargos_guardados: Dictionary=gestor.a_diccionario()
			encargos_guardados.encargos.append({"id":str(ficha.encargo_de_desbloqueo),"estado":gestor.Estado.COMPLETADO})
			gestor.desde_diccionario(encargos_guardados)
		var clave: String=str(ficha.clave)
		await esperar(func() -> bool:return is_instance_valid(puesto.ejemplares.get(clave)),"aparece el especial descubierto: "+str(ficha.especie))
		var animal: CharacterBody3D=puesto.ejemplares[clave]
		verificar(animal._hogar.distance_to(animal.global_position)<2,"su paseo toma como hogar el punto de aparición: "+clave)
		animal._pausa=100
		var region := mundo.get_node(ficha.region) as Node3D
		var suelo := region.get_node("Terreno") as Terreno
		var punto: Vector3=region.to_global(Vector3(ficha.sitio.x,0,ficha.sitio.y))
		verificar(Vector2(animal.global_position.x,animal.global_position.z).distance_to(Vector2(punto.x,punto.z))<2,"punto fijo en su región: "+clave)
		verificar(animal.global_position.y>.15 and animal.encuentro_unico and not animal.anomala and animal.ficha_de_combate.permite_retirada,"tierra firme, sin respawn ni ficha Anómala: "+clave)
		var contador := 0
		for otra: Node in get_nodes_in_group("criaturas_de_caza"):
			if otra.caceria_de_clase==ficha.clave:contador+=1
		verificar(contador==1,"no duplica el ejemplar: "+clave)
		var consulta := PhysicsShapeQueryParameters3D.new()
		var esfera := SphereShape3D.new()
		esfera.radius=.35
		consulta.shape=esfera
		consulta.transform=Transform3D(Basis.IDENTITY,animal.global_position+Vector3.UP*.7)
		consulta.collision_mask=1
		consulta.exclude=[animal.get_rid(),jugador.get_rid()]
		verificar(animal.get_world_3d().direct_space_state.intersect_shape(consulta).is_empty(),"no aparece dentro de roca o árbol: "+clave)
		var inicio: Vector3=animal.global_position+Vector3(-3,0,0)
		inicio.y=suelo.altura_en(inicio.x,inicio.z)+.15
		var destino: Vector3=animal.global_position+Vector3(-1.5,0,0)
		await andar(inicio,destino,"acceso al especial "+str(ficha.especie))
		await abrir(animal)
		if ficha.especie in [&"uscita",&"escarion"]:
			verificar(combate.arena.modelo_rival.get_meta("modelo_recibido","")==str(ficha.especie)+"_especial","modelo especial recibido también en arena: "+str(ficha.especie))
		else:
			var rasgos: Array[Node]=combate.arena.modelo_rival.find_children("RasgoEspecialDeCaceria","BoneAttachment3D",true,false)
			verificar(rasgos.size()==1,"rasgo provisional conservado en arena: "+str(ficha.especie))
		await ganar()
		verificar(c.completada(clave),"victoria real registra la cacería: "+clave)
		var esperadas := c.objetivos_vencidos.size()
		combate._registrar_victoria()
		verificar(c.objetivos_vencidos.size()==esperadas,"notificación repetida no duplica la recompensa")
	verificar(c.objetivos_vencidos.size()==4 and c.recompensas_aprendidas(3).size()==4,"cuatro desafíos enseñan una pasiva y tres técnicas de la variante")
	var datos: Dictionary=load("res://nucleo/combate/reglas_especialista.tres").leer()
	jugador.configurar_duelo(datos)
	verificar(datos.player.abilities.size()==4,"configuración real lleva insignia y tres técnicas")
	var progreso: Dictionary=jugador.progreso.a_diccionario()
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar con todas las cacerías")
	await scene_changed
	await cuadros(60)
	enlazar()
	c=jugador.estilo_de_pelea.cacerias
	verificar(c.objetivos_vencidos.size()==4 and c.recompensas_aprendidas(3).size()==4,"se conservan todos los premios, sin inventar elecciones")
	verificar(jugador.progreso.a_diccionario()==progreso,"cargar premios no concede EXP adicional")
	verificar(mundo.get_node("CaceriaDeClase").ejemplares.is_empty(),"los cuatro vencidos no reaparecen al cargar")
	interfaz._pausa.show()
	interfaz._pausa.mostrar_pagina(interfaz._pausa.DIARIO)
	var completadas := 0
	for rotulo: Label in interfaz._pausa._lista.find_children("*","Label",true,false):
		if "· Completada" in rotulo.text:completadas+=1
	verificar(completadas==4,"Diario conserva las cuatro cacerías en el grupo completado")
	interfaz._pausa.hide()
	for ruta: String in [guardado.ruta,guardado.ruta+".bak",guardado.ruta+".tmp"]:
		if FileAccess.file_exists(ruta):DirAccess.remove_absolute(ruta)
	print("CACERIAS_",variante_prueba().to_upper(),"_INTEGRADAS_FINAL: ",fallos==0," · ",total," comprobaciones")
	quit(0 if fallos==0 else 1)
