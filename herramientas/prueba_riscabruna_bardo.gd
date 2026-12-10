extends "res://herramientas/prueba_redisenio_salbruma.gd"
## Rutas físicas, admisión, servicios, canciones reales y continuidad de partidas temporales.
const MONTANA := preload("res://encargos/la_voz_misterios_de_la_montana.tres")
const GRUTA := preload("res://encargos/puerto_albor_gruta_olvidada.tres")
const REGLAS := preload("res://nucleo/combate/reglas_especialista.tres")

func elegir(indice: int) -> void:
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	var opciones: Control = interfaz.dialogo.get_node("Caja/Columna/Opciones")
	verificar(opciones.get_child_count()>indice,"opción de diálogo disponible: %d"%indice)
	if opciones.get_child_count()>indice: opciones.get_child(indice).pressed.emit()
	await cuadros()

func cruzar(paso: Node3D,inicio: Vector3,region: Node3D) -> void:
	jugador.teletransportar(inicio)
	jugador.camara.rotation.y = 0
	await fisica(12)
	var d := Vector2(paso.global_position.x-inicio.x,paso.global_position.z-inicio.z).normalized()
	mover(d)
	Input.action_press("correr")
	var fin := Time.get_ticks_msec()+4000
	while not interfaz.en_travesia and Time.get_ticks_msec()<fin: await physics_frame
	mover(Vector2.ZERO)
	Input.action_release("correr")
	verificar(interfaz.en_travesia,"cruce físico inicia fundido: "+str(paso.name))
	while interfaz.en_travesia and Time.get_ticks_msec()<fin+3000: await physics_frame
	await fisica(12)
	verificar(Suelo.region_en(jugador,jugador.global_position)==region,"entrada de destino correcta: "+str(paso.name))
	verificar(jugador.is_on_floor() and not jugador.nadando,"aparición sobre suelo firme, sin nado: "+str(paso.name))

func recorrer_sector(sector: Node3D) -> void:
	jugador.teletransportar(sector.global_position+Vector3(26,1.4,0))
	jugador.camara.rotation.y = 0
	await fisica()
	mover(Vector2.LEFT)
	Input.action_press("correr")
	var fin := Time.get_ticks_msec()+10000
	while jugador.global_position.x>sector.global_position.x-25 and Time.get_ticks_msec()<fin: await physics_frame
	mover(Vector2.ZERO)
	Input.action_release("correr")
	verificar(Time.get_ticks_msec()<fin and jugador.is_on_floor() and not jugador.nadando,"calzada completa libre a pie: "+str(sector.name))

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	ruta = "res://.godot/riscabruna_bardo_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(30)
	enlazar()
	var ciudad: Node3D = current_scene.get_node("Riscabruna")
	var bardo: CharacterBody3D = current_scene.get_node("Bardo")
	verificar(ciudad.etapas.size()==2,"dos distritos urbanos de Riscabruna")
	verificar(not ciudad.acceso._zona.disponible and not ciudad.acceso_gruta._zona.disponible,"ciudad y pasaje del fondo cerrados antes de las entregas de Albor")
	verificar(CancionesDelBardo.bonos_en(self).is_empty(),"sin Bardo unido no hay bonificación")
	var modelos: Array[String] = ["PuertaDeCarga/Minero/Modelo/Figura","PlazaDeTalleres/Herrero/Modelo/Figura","PlazaDeTalleres/Mercader/Modelo/Figura","PlazaDeTalleres/Taberna/Tabernera","BarrioDeCanteros/Jefe/Modelo/Figura","BarrioDeCanteros/Aldeana/Modelo/Figura","CaminoMinero/Artesano/Modelo/Figura"]
	for ruta_modelo in modelos:
		var figura := ciudad.get_node(ruta_modelo) as FiguraHabitante
		verificar(figura!=null and figura.esqueleto.get_bone_count()==21,"modelo articulado cargado: "+ruta_modelo)
		verificar(figura.find_children("*","MeshInstance3D",true,false).size()>0,"malla presente: "+ruta_modelo)
	for i in 2:
		verificar(ciudad.etapas[i].is_in_group("regiones_de_ambiente"),"región física propia: %d"%i)
		if i>0: verificar(ciudad.etapas[i].position.distance_to(ciudad.etapas[i-1].position)>300,"aislamiento visual entre sectores: %d"%i)
		if i<1: verificar(not ciudad.etapas[i].get_node("PasoOeste").has_node("DestinoEnSuelo"),"sin rótulo de destino entre sectores: %d"%i)
	verificar(ciudad.acceso_gruta.get_node("DestinoEnSuelo").text=="RISCABRUNA","rótulo de ciudad al fondo de la Gruta")
	verificar(ciudad.acceso.get_node("DestinoEnSuelo").global_position.x>ciudad.acceso.global_position.x,"rótulo de ciudad antes del límite al avanzar al oeste")
	var salida_ciudad := ciudad.etapas[0].get_node("PasoEste") as Node3D
	verificar(salida_ciudad.get_node("DestinoEnSuelo").global_position.x<salida_ciudad.global_position.x,"rótulo de retorno antes del límite al avanzar al este")
	var herrero := ciudad.get_node("PlazaDeTalleres/Herrero") as Node3D
	verificar(absf(herrero.global_position.y-1.64)<.1,"herrero dentro de su taller, apoyado sobre el piso")
	# La exploración temprana de la Gruta no depende de completar su propia cadena.
	gestor.desde_diccionario({"encargos":[{"id":String(GRUTA.id),"estado":1,"avance":0}]})
	await fisica()
	await caminar([T.GRUTA+Vector2(0,1.5),T.GRUTA+Vector2(0,-8.7)],"visita temprana de Gruta")
	verificar(gestor.estado_de(GRUTA)==2,"el fondo cumple el encargo antes de habilitar Riscabruna")
	verificar(not ciudad.acceso_gruta._zona.disponible and not interfaz.en_travesia,"visitar no permite saltarse Albor")
	# No habilitar el paso con el personaje encima: iniciaría el viaje durante la preparación.
	colocar(T.GRUTA+Vector2(0,4))
	await fisica()
	progresion_completa()
	await fisica()
	verificar(ciudad.acceso._zona.disponible and ciudad.acceso_gruta._zona.disponible,"siete entregas abren ambos accesos a la ciudad")
	colocar(T.BARDO+Vector2(1,0))
	await fisica(18)
	await create_timer(.25).timeout
	await tecla()
	verificar(interfaz.dialogo.abierto,"Bardo ofrece su compañía por E")
	await elegir(0)
	interfaz._abrir_pausa(3)
	interfaz.get_node("Pausa")._cambiar_cancion(bardo,&"ataque")
	interfaz._cerrar_pausa()
	verificar(bardo.unido and bardo.cancion==&"ataque" and not interfaz.dialogo.abierto,"aceptar y elegir Ataque incorpora una sola canción")
	var bonos := CancionesDelBardo.bonos_en(self)
	verificar(bonos.ataque==1 and bonos.iniciativa==0,"Ataque no acumula Iniciativa")
	var datos := REGLAS.leer()
	var base := MotorDeCombate.new(REGLAS,datos)
	datos.player["bonos_companero"] = bonos
	var cantado := MotorDeCombate.new(REGLAS,datos)
	verificar(cantado.jugador.ataque()==base.jugador.ataque()+1 and cantado.probabilidad_acierto()>base.probabilidad_acierto(),"+1 aplicado al ataque y a su porcentaje de acierto")
	verificar(cantado.jugador.bono_dano()==base.jugador.bono_dano() and cantado.jugador.defensa()==base.jugador.defensa(),"canción no altera daño o defensa")
	verificar(bardo.equipar_cancion(&"iniciativa"),"cambiar canción fuera de combate")
	datos = REGLAS.leer()
	datos.enemy.attributes.agilidad = int(datos.player.attributes.agilidad)+1
	base = MotorDeCombate.new(REGLAS,datos)
	datos.player["bonos_companero"] = CancionesDelBardo.bonos_en(self)
	cantado = MotorDeCombate.new(REGLAS,datos)
	verificar(base.fase==MotorDeCombate.Fase.RIVAL and cantado.fase==MotorDeCombate.Fase.JUGADOR,"Iniciativa puede cambiar quién actúa primero")
	verificar(cantado.jugador.atributo("agilidad")==base.jugador.atributo("agilidad") and cantado.jugador.ataque()==base.jugador.ataque(),"Iniciativa no aumenta Agilidad ni Ataque")
	bardo.desde_diccionario({"unido":true,"posicion":[bardo.position.x,bardo.position.y,bardo.position.z],"cancion":"inventada"})
	verificar(bardo.cancion==&"iniciativa","canción inválida migra a una alternativa válida")
	verificar(not bardo.equipar_cancion(&"otra"),"no equipa canciones inexistentes")
	# Acceso exterior, dos distritos y regreso por los pasajes con recodo.
	var acceso := ciudad.acceso as Node3D
	await cruzar(acceso,acceso.global_position+Vector3(5,.15,0),ciudad.etapas[0])
	verificar(gestor.estado_de(MONTANA)==3,"llegada constata el objetivo existente")
	verificar(not bardo.visible and not bardo.get_node("Interactuable").disponible,"el Bardo permanece en el HUD al cruzar")
	# Este ensayo mide pasos y canciones; prepara la apertura histórica de la ciudad.
	ciudad.get_node("Reconstruccion").apertura_historica=true
	ciudad.get_node("Reconstruccion").escenas.assign(["aviso","llegada","plan","convocar","cierre"])
	ciudad.get_node("Reconstruccion")._actualizar()
	var paso := ciudad.etapas[0].get_node("PasoOeste") as Node3D
	await cruzar(paso,paso.global_position-Vector3(0,-.15,3),ciudad.etapas[1])
	paso = ciudad.etapas[1].get_node("PasoEste") as Node3D
	await cruzar(paso,paso.global_position-Vector3(0,-.15,3),ciudad.etapas[0])
	var taberna: Node3D = ciudad.get_node("PlazaDeTalleres/Taberna")
	var entrada: Vector3 = taberna.punto_de_entrada()
	jugador.teletransportar(entrada)
	jugador.camara.rotation.y = 0
	await fisica()
	var direccion := -Vector2(entrada.x-taberna.global_position.x,entrada.z-taberna.global_position.z).normalized()
	mover(direccion)
	var fin := Time.get_ticks_msec()+4500
	while not taberna.contiene(jugador.global_position) and Time.get_ticks_msec()<fin: await physics_frame
	mover(Vector2.ZERO)
	await fisica(8)
	verificar(taberna.en_interior and not taberna._exterior.visible,"entrada física a taberna y recorte de techo")
	jugador.teletransportar(taberna.punto_de_atencion())
	await fisica()
	jugador.pv_actuales = 5
	taberna.get_node("Interactuable").usar(jugador)
	await cuadros()
	await elegir(0)
	verificar(jugador.pv_actuales==jugador.salud_maxima(),"descanso existente cura dentro de la taberna caprina")
	interfaz.dialogo._avanzado.emit()
	await cuadros()
	interfaz.dialogo.cerrar()
	jugador.teletransportar(ciudad.etapas[0].global_position+Vector3(46,1.4,0))
	await fisica()
	bardo.equipar_cancion(&"ataque")
	jugador.pv_actuales = 19
	var p_guardada := jugador.position
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar dentro de la ciudad")
	await scene_changed
	await fisica(30)
	enlazar()
	ciudad = current_scene.get_node("Riscabruna")
	bardo = current_scene.get_node("Bardo")
	verificar(jugador.position.distance_to(p_guardada)<1 and jugador.pv_actuales==19,"continuar conserva posición de ciudad y PV")
	verificar(bardo.unido and bardo.cancion==&"ataque" and CancionesDelBardo.bonos_en(self).ataque==1,"continuar conserva compañía y canción sin duplicar el bono")
	await probar_combate(bardo)
	var regreso := ciudad.retorno_gruta as Node3D
	await cruzar(regreso,regreso.global_position-Vector3(4,-.15,0),current_scene)
	verificar(Vector2(jugador.position.x,jugador.position.z).distance_to(T.GRUTA+Vector2(0,-6.5))<1,"retorno al interior de la Gruta")
	await cruzar(ciudad.acceso_gruta,ciudad.acceso_gruta.global_position+Vector3(0,.15,3),ciudad.etapas[0])
	verificar(not interfaz.en_travesia,"pasaje bidireccional termina sin bucle ni bloqueo de controles")
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo): DirAccess.remove_absolute(ruta+sufijo)
	print("RISCABRUNA_BARDO_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)

func probar_combate(bardo: CharacterBody3D) -> void:
	var rival: CharacterBody3D = load("res://fauna/uscita.tscn").instantiate()
	rival.name = "RivalDeCanciones"
	current_scene.add_child(rival)
	rival.set_physics_process(false)
	rival.global_position = jugador.global_position+Vector3(5,0,0)
	var ficha := FichaRival.new()
	ficha.agilidad = 0
	var combate: Control = interfaz.combate
	await combate.iniciar(jugador.modelo,rival.get_node("Modelo"),"Prueba de canciones",18,1,ManiobrasDeCombate.Estilo.USCITA,0,ficha)
	await cuadros()
	verificar(combate.motor.jugador.datos.bonos_companero.ataque==1 and combate._cancion.visible and combate._cancion.text.contains("Ataque"),"duelo real recibe y muestra la canción equipada")
	verificar(not bardo.equipar_cancion(&"iniciativa") and bardo.cancion==&"ataque","no cambia canciones durante el combate")
	var probabilidad: float = combate.motor.probabilidad_acierto()
	verificar(combate._atacar.tooltip_text.contains("%.1f"%probabilidad),"ayuda del botón refleja el porcentaje real con el Bardo")
	combate._ficha_propia = true
	combate._pestana = 0
	combate._refrescar_ficha()
	verificar(combate._texto_ficha.text.contains("Acompañante: Canción de Ataque"),"la ficha explica el bono sin confundirlo con atributos permanentes")
	bardo.canciones.bono_ataque = 4
	verificar(combate.motor.jugador.datos.bonos_companero.ataque==1,"el duelo conserva su copia de los bonos hasta terminar")
	bardo.canciones.bono_ataque = 1
	combate._finalizar_encuentro(false,false)
	await cuadros()
	# Los dos encuentros todavía anteriores a v2 reciben también el mismo beneficio exclusivo.
	combate.iniciar(jugador.modelo,rival.get_node("Modelo"),"Prueba anterior",18,1,ManiobrasDeCombate.Estilo.CAPITAN)
	var fin := Time.get_ticks_msec()+6000
	while (combate._legado==null or combate._legado._turno==0 or combate._legado._en_animacion) and Time.get_ticks_msec()<fin: await physics_frame
	var legado: Control = combate._legado
	verificar(legado._bonos_companero.ataque==1 and legado._cancion.visible,"encuentro anterior conserva la canción y su indicación")
	verificar(is_equal_approx(legado.probabilidad_acierto(),80),"porcentaje del ataque anterior incluye el +1")
	legado._resuelto = true
	legado._victoria = false
	legado._cerrar()
	await cuadros()
	verificar(not combate.visible and bardo.equipar_cancion(&"iniciativa"),"cerrar el combate devuelve el cambio de canción a exploración")
	bardo.equipar_cancion(&"ataque")
	rival.queue_free()
