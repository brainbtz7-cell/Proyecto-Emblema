extends "res://herramientas/prueba_decision_del_constructor.gd"
var cierre: Node3D
const SECTORES_DE_MINA := [
	"BordesClausurados", "TerrazasRotas", "FrenteProfundo", "BocaDeMina",
	"GaleriasDeRescate", "CamaraDelRemanente", "VetaHerida", "NidalHerido",
]
const PASOS_DE_MINA := [
	"HaciaCanteras", "HaciaCanteras", "HaciaGalerias", "HaciaGalerias",
	"HaciaInvestigacion", "HaciaInvestigacion", "HaciaInvestigacion",
]
func enlazar() -> void:
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	ciudad=mundo.get_node("Riscabruna")
	obra=ciudad.get_node("Reconstruccion")
	cierre=ciudad.get_node("CierreDelActo")
	obra.escenas.assign(["aviso","llegada","plan","convocar","cierre"])
func esperar(condicion: Callable,texto: String,demora := 8000) -> bool:
	var fin := Time.get_ticks_msec()+demora
	while not condicion.call() and Time.get_ticks_msec()<fin:await process_frame
	verificar(condicion.call(),texto)
	return condicion.call()
func elegir(indice: int) -> void:
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(indice).pressed.emit()
	await process_frame
func listo_para_misiones() -> void:
	var datos := registros_previos()
	for id: String in obra.IDS:
		var e: Encargo=obra.ficha(id)
		datos.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	gestor.desde_diccionario({"encargos":datos})
	await cuadros(5)
	await drenar()
	await cuadros(20)
func iniciar_pelea() -> void:
	jugador.teletransportar(cierre.cumbre.to_global(Vector3(-7,1.5,0)))
	await cuadros(20)
	cierre.cumbre.get_node("EncuentroDeSerrabeak").usar(jugador)
	await hasta_opciones()
	await elegir(0)
	await esperar(func() -> bool:return interfaz.combate.visible,"Serrabeak inicia en el combate habitual")
func avanzar_vinetas(cerrar := true) -> void:
	var vista: Control = cierre.pagina_tableta
	vista.set_process(false)
	vista._process(.71)
	while not vista.pagina.todas_aparecieron():
		vista._process(2)
		if not vista.pagina.todas_aparecieron():
			vista.pagina.avanzar.pressed.emit()
	vista._process(.5)
	if cerrar:
		vista.pagina.avanzar.pressed.emit()
		vista._process(.66)
	await process_frame

## Usa la zona automática y el fundido real. En la mina se toma carrera cerca de cada boca.
func cruzar_a_pie(paso: Node3D, region: Node3D, desde_llegada := false, lado := 1.0) -> bool:
	if not desde_llegada:
		var inicio := paso.global_position + paso.global_basis.z * 4.5 * lado
		jugador.teletransportar(inicio)
		await cuadros(12)
	jugador.camara.rotation.y = 0
	var fin := Time.get_ticks_msec() + (32000 if desde_llegada else 5000)
	while not interfaz.en_travesia and Time.get_ticks_msec() < fin:
		var direccion := paso.global_position - jugador.global_position
		direccion.y = 0
		mover(direccion.normalized())
		await physics_frame
	mover(Vector3.ZERO)
	var trayecto_activo: bool = interfaz.en_travesia
	verificar(trayecto_activo,"cruce físico: " + str(paso.name))
	if not trayecto_activo: return false
	return await esperar(func() -> bool:
		return not interfaz.en_travesia and region.contiene(jugador.global_position) and jugador.is_on_floor(),
		"llegada sobre suelo firme: " + str(region.name))

func llegar_al_nidal() -> bool:
	var sector: Node3D = ciudad.etapas[1]
	var bordes := ciudad.get_node("BordesClausurados") as Node3D
	if not await cruzar_a_pie(sector.get_node("HaciaCanteras"),bordes): return false
	sector = bordes
	for i in PASOS_DE_MINA.size():
		var siguiente := ciudad.get_node(SECTORES_DE_MINA[i + 1]) as Node3D
		if not await cruzar_a_pie(sector.get_node(PASOS_DE_MINA[i]),siguiente): return false
		sector = siguiente
	return true

func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta="res://.godot/cierre_del_acto_%d.json"%OS.get_process_id()
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(45)
	enlazar()
	verificar(not jugador.doble_salto,"partida nueva reserva doble salto para los Estribos")
	var anterior: Dictionary=jugador.a_diccionario()
	anterior.erase("doble_salto")
	jugador.desde_diccionario(anterior)
	verificar(jugador.doble_salto,"partida histórica sin bandera conserva el doble salto")
	jugador.doble_salto=false
	var albor: Node3D=mundo.get_node("Albor")
	var salida: Node3D=albor.get_node("SenderoDeSalidaAPraderas")
	verificar(albor.get_node("SalidaAPraderas").position.z<albor.distribuir(Vector3(0,0,-180)).z,"salida norte alejada de las fachadas")
	verificar(not salida.bloqueo.get_child(0).disabled and salida.guardia.is_visible_in_tree(),"guardia corta el paso antes de completar Albor")
	verificar(not ciudad.get_node("NidalHerido/HaciaLaCumbre")._zona.disponible,"la cumbre exige los catorce encargos")
	await listo_para_misiones()
	await cuadros(4)
	verificar(salida.bloqueo.get_child(0).disabled and not salida.valla.visible,"el guardia abre al cumplir Albor")
	verificar(ciudad.get_node("NidalHerido/HaciaLaCumbre")._zona.disponible,"cadena completa habilita el ascenso")
	await andar(salida.punto_en(-160)+Vector3.UP*.15,salida.punto_en(-170),"nuevo sendero de Albor, sin saltar")
	await andar(salida.punto_en(-171)+Vector3.UP*.15,salida.punto_en(-181),"puesto abierto de Praderas, sin saltar")
	if not await llegar_al_nidal() or not await cruzar_a_pie(ciudad.get_node("NidalHerido/HaciaLaCumbre"),cierre.ascenso,false,-1.0):
		quit(1)
		return
	await cuadros(90)
	await drenar()
	await esperar(func() -> bool:return cierre.bienvenida and not cierre._ocupado,"bienvenida del guía terminada")
	await cuadros(20)
	verificar(ciudad.get_node("BarrioDeCanteros/Jefe").get_meta("guiando_cumbre",false),"el jefe real abandona temporalmente su puesto")
	verificar(not cierre.paso_cumbre._zona.disponible,"no se saltea la preparación de pasos")
	cierre.paso_cumbre._actualizar()
	await cuadros(2)
	verificar(not cierre.paso_cumbre._zona.disponible and not cierre.paso_cumbre._forma_cerco.disabled,
		"refrescar el paso conserva el bloqueo mientras falten pasarelas")
	for i in 3:
		var zona: Area3D=cierre.ascenso.consultas[i]
		jugador.teletransportar(zona.global_position+Vector3(.2,.15,1))
		await cuadros(20)
		zona.usar(jugador)
		await drenar()
		await esperar(func() -> bool:return not cierre._ocupado,"instalación asistida %d"%(i+1))
		verificar(cierre.ascenso.puentes[i].visible,"pasarela visible %d"%(i+1))
		if i==0:
			verificar(guardado.guardar(),"guarda durante el ascenso")
			verificar(guardado.cargar(),"carga real durante el ascenso")
			await scene_changed
			await cuadros(45)
			enlazar()
			verificar(cierre.ascenso.puentes[0].visible and not cierre.ascenso.puentes[1].visible,"solo se restaura el paso instalado")
			verificar(not cierre.paso_cumbre._zona.disponible,"una sola pasarela guardada no abre la meseta")
	verificar(cierre.paso_cumbre._zona.disponible,"tres pasos habilitan la meseta")
	if not await cruzar_a_pie(cierre.paso_cumbre,cierre.cumbre):
		quit(1)
		return
	await cuadros(75)
	await iniciar_pelea()
	var combate: Control=interfaz.combate
	combate.pausa_de_resultado=.01
	combate.pausa_de_victoria=.01
	var motor: MotorDeCombate=combate.motor
	motor.tirar=func(_caras: int) -> int:return 1
	for i in 12:
		if motor.fase == MotorDeCombate.Fase.JUGADOR:
			motor.cubrirse()
			motor.avanzar()
		if motor.fase == MotorDeCombate.Fase.RIVAL:
			motor.responder()
			motor.avanzar()
	combate._actualizar()
	verificar(combate._anclaje.visible and motor.encuentro.rondas==12 and motor.encuentro.inmovilizaciones==4,
		"la cuarta inmovilización en la ronda 12 ofrece piedad")
	combate._anclaje.pressed.emit()
	await esperar(func() -> bool:return cierre.resolucion=="piedad" and not cierre._ocupado,"piedad vuelve a exploración y registra el desenlace")
	verificar(jugador.llaves.tiene("lagrimas_cumbre") and not jugador.llaves.tiene("recursos_serrabeak"),"premio pacífico único y excluyente")
	verificar(cierre.madre.visible and not jugador.doble_salto,"la Madre vive y los Estribos esperan la visión")
	verificar(not mundo.get_node("Bardo").unido,"testigo no se recluta automáticamente")
	jugador.teletransportar(cierre.cumbre.to_global(Vector3(27,1.5,0)))
	await cuadros(20)
	cierre.cumbre.get_node("LecturaDeLaTableta").usar(jugador)
	await esperar(func() -> bool:return cierre.vision_paso==1 and is_instance_valid(cierre.pagina_tableta),"la Tableta inicia su visión")
	verificar(interfaz.dialogo.manifestacion_publica,"la manifestación de la Tableta no se rotula como voz privada")
	await avanzar_vinetas(false)
	verificar(cierre.pagina_tableta.pagina.todas_aparecieron(),"cinco viñetas visibles antes de salir de la visión")
	verificar(guardado.guardar(),"guarda en mitad de la visión")
	verificar(guardado.cargar(),"carga real dentro de la visión")
	await scene_changed
	await cuadros(45)
	enlazar()
	await esperar(func() -> bool:return is_instance_valid(cierre.pagina_tableta),"reabre la página guardada")
	await avanzar_vinetas()
	# La ceremonia vuelve al diálogo habitual.
	var limite_vision := Time.get_ticks_msec()+20000
	while not cierre.finalizado and Time.get_ticks_msec()<limite_vision:
		await drenar(1)
	verificar(cierre.finalizado,"visión completa tras reanudar")
	await drenar(1)
	await cuadros(30)
	verificar(jugador.doble_salto and jugador.llaves.tiene("estribos_del_risco"),"Estribos únicos habilitan capacidad permanente")
	verificar(gestor.estado_de(cierre.PIEDAD)==gestor.Estado.COMPLETADO,"misión dorada entregada sin buscar un cuerpo de La Voz")
	verificar(not interfaz.dialogo.manifestacion_publica,"la Voz vuelve a su presentación privada después de la ceremonia")
	verificar(not mundo.get_node("Bardo").unido,"Bardo testigo no altera elección ni bonos")
	verificar(not ciudad.get_node("BarrioDeCanteros/Jefe").get_meta("guiando_cumbre",false),"el jefe regresa a su ciudad al terminar")
	var avance: Dictionary=jugador.progreso.a_diccionario()
	var llaves: Array=jugador.llaves.a_diccionario()
	cierre.actualizar()
	verificar(jugador.llaves.a_diccionario()==llaves and jugador.progreso.a_diccionario()==avance,"actualizar o revisitar no duplica recompensas ni EXP")
	verificar(guardado.guardar() and guardado.cargar(),"guarda y recarga el Acto 1 cerrado")
	await scene_changed
	await cuadros(45)
	enlazar()
	verificar(cierre.finalizado and jugador.doble_salto and cierre.resolucion=="piedad","persisten cierre, resolución y capacidad")
	print("CIERRE_ACTO_FINAL: ",fallos==0," · ",total," comprobaciones")
	quit(0 if fallos==0 else 1)
