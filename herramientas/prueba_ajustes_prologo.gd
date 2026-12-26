extends SceneTree
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("AJUSTES_PROLOGO: ",texto," = ",ok)
func correr() -> void:
	var ui:=root.get_node("Interfaz");root.get_node("Guardado").automatico=false;Sonido.silencio=true
	var actor:=load("res://mundo/kharzun/jugador_de_kharzun.gd").new() as CharacterBody3D
	verificar(actor.nivel_de_prueba==1 and actor.progreso.nivel==1,"controlador del prólogo nace en nivel uno")
	var viejo:={"nivel":2,"progreso":{"nivel":2,"porcentaje":0.0},"equipo_guerrero":{"clase":"Explorador"}}
	var adaptados: Dictionary=actor.datos_del_prologo(viejo)
	verificar(adaptados.nivel==1 and adaptados.progreso.nivel==1 and viejo.nivel==2 and adaptados.equipo_guerrero==viejo.equipo_guerrero,"muestra antigua baja a N1 sin mutar el original ni el equipo")
	for clase: String in CatalogoDeClases.CLASES:
		for variante: String in CatalogoDeClases.CLASES[clase]:
			var estilo:=CatalogoDeClases.crear(clase,variante);var datos: Dictionary=ui.combate.reglas.leer();estilo.aplicar_al_duelo(datos,1)
			verificar(datos.player.level==1 and datos.player.hpMax==estilo.salud_maxima(1),"vida y datos de combate N1: "+variante)
			if variante=="domador":
				verificar(datos.player.abilities.all(func(h: Dictionary)->bool:return h.id!="marca_rastreo"),"Rastreo no se equipa en nivel uno")
				estilo.aplicar_al_duelo(datos,2)
				verificar(datos.player.abilities.any(func(h: Dictionary)->bool:return h.id=="marca_rastreo"),"Rastreo vuelve a nivel dos")
	for ficha: String in ["aspirante_1","aspirante_2","veterano"]:verificar(load("res://mundo/kharzun/"+ficha+".tres").nivel==1,"rival en nivel uno: "+ficha)
	var estado: Node=load("res://mundo/kharzun/estado_bloque.gd").new();root.add_child(estado)
	var guia:=load("res://mundo/kharzun/guia_del_origen.gd")
	verificar(guia.destino(estado,Vector3.ZERO,true,false,Vector3.ZERO).nombre=="Salida","habitación guía a la salida")
	verificar(guia.destino(estado,Vector3.ZERO,false,false,Vector3.ZERO).nombre=="Forja","calle guía hacia la forja")
	verificar(guia.destino(estado,Vector3.ZERO,false,true,Vector3.ZERO).nombre=="Forjador","forja guía al forjador")
	estado.aplicar("encargo_forja")
	verificar(guia.destino(estado,Vector3.ZERO,false,false,Vector3.ZERO).nombre=="Primer aspirante","guía al primer aspirante")
	estado.aplicar("duelo_0")
	verificar(guia.destino(estado,Vector3.ZERO,false,false,Vector3.ZERO).nombre=="Segundo aspirante","guía al segundo aspirante")
	estado.aplicar("duelo_1");estado.aplicar("forjar")
	verificar(guia.destino(estado,Vector3.ZERO,false,false,Vector3.ZERO).nombre=="Entrada al coliseo","guía al acceso y no a través de una pared")
	verificar(guia.destino(estado,Vector3(64,0,18),false,false,Vector3.ZERO).nombre=="Veterano","dentro de arena guía al veterano")
	estado.aplicar("coliseo");estado.aplicar("segunda_vision")
	verificar(guia.destino(estado,Vector3.ZERO,false,false,Vector3(33,0,-9)).nombre=="Antico","guía al consejero")
	estado.aplicar("marca_reconocida");estado.aplicar("encargo_antico")
	verificar(guia.destino(estado,Vector3.ZERO,false,false,Vector3.ZERO).posicion==Vector2(30,-53),"guía al acceso construido de la cueva aprobada")
	verificar(guia.destino(estado,Vector3.ZERO,false,false,Vector3.ZERO,Vector3(31,0,-52)).posicion==Vector2(31,-52),"la brújula respeta la posición editable de la cueva")
	var cuerpo:=Node3D.new();root.add_child(cuerpo)
	var mat:=StandardMaterial3D.new();var materiales:={"clara":mat,"oscura":mat,"brillo":mat}
	load("res://mundo/kharzun/construccion_kharzun.gd")._puerta_interior(cuerpo,materiales)
	verificar(cuerpo.has_node("PuertaSalida") and cuerpo.has_node("TiradorPuerta"),"forja dispone de hoja y tirador visibles")
	var graderio: MeshInstance3D=load("res://mundo/kharzun/graderio.gd").construir(cuerpo,mat)
	verificar(graderio.mesh.get_surface_count()==1 and graderio.get_child_count()>0,"gradas agrupadas con colisión")
	var peces:=load("res://mundo/kharzun/peces_de_ambiente.gd").new() as MultiMeshInstance3D;root.add_child(peces);peces.set_process(false)
	var antes: Transform3D=peces.transformacion_de(0);peces.actualizar(1.0)
	verificar(peces.multimesh.instance_count==20 and antes!=peces.transformacion_de(0),"peces pequeños agrupados y en movimiento")
	var shader:=load("res://mundo/kharzun/superficie_vista_desde_abajo.gdshader") as Shader
	verificar(shader!=null and load("res://mundo/kharzun/ajustes_kharzun.tres").altura_superficie>12,"superficie prevista por encima de edificios")
	for i in 4:await physics_frame
	var espacio:=cuerpo.get_world_3d().direct_space_state
	var grada:=espacio.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(16.8,5,0),Vector3(16.8,-1,0)))
	var entrada:=espacio.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-16.8,5,0),Vector3(-16.8,-1,0)))
	verificar(not grada.is_empty() and is_equal_approx(grada.position.y,2.55),"gradas transitables en el nivel superior")
	verificar(entrada.is_empty(),"acceso oeste libre de colisión del graderío")
	actor.free();estado.free();cuerpo.free();peces.free()
	for i in 5:await process_frame
	print("AJUSTES_PROLOGO_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
