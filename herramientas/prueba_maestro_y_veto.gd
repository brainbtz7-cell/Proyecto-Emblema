extends SceneTree
## Integración sobre la aventura real, con perfil y guardado de prueba independientes.
var total:=0
var fallos:=0
var gestor: Node
var interfaz: Node
var mundo: Node3D
var jugador: Node3D
var guardado: Node
var raros: Resource
var leyendas: Node3D
var veto: Node3D

func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	total+=1
	if not valor:fallos+=1
	print("MAESTRO_VETO ",texto," = ",valor)
func cuadros(n:=5) -> void:
	for i in n:await physics_frame
func esperar(condicion: Callable,texto: String) -> void:
	var fin:=Time.get_ticks_msec()+18000
	while not condicion.call() and Time.get_ticks_msec()<fin:await process_frame
	verificar(condicion.call(),texto)
func registros_junco() -> Array[Dictionary]:
	var registros: Array[Dictionary]=[]
	var cadena: Resource=load("res://encargos/cadenas/puerto_junco.tres")
	for id: StringName in cadena.encargos:registros.append({"id":str(id),"estado":3})
	return registros
func enlazar() -> void:
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	leyendas=mundo.get_node("MaestroYLeyendas")
	veto=mundo.get_node("Albor/ControlDeIngreso")

func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta="user://maestro_veto_prueba.json"
	guardado.clase_inicial="Explorador"
	guardado.subclase_inicial="domador"
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	raros=load("res://encargos/animales_raros.tres")
	var anomalias: Resource=load("res://nucleo/fauna_anomala.gd")
	anomalias.probabilidad=1.0
	verificar(not anomalias.tirar(),"ni probabilidad forzada salta la introducción")
	verificar(gestor.estado_de(raros)==-1,"Animales raros espera las siete entregas")
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	enlazar()
	await esperar(func() -> bool:return leyendas._lista and veto._lista,"Maestro y entradas preparados en la aventura")
	verificar(mundo.get_node("Terreno").preparado_en_uso and mundo.get_node("Junco/Terreno").preparado_en_uso and mundo.get_node("Albor/Terreno").preparado_en_uso,"tres terrenos siguen usando geometría preparada tras la redistribución")
	jugador.get_node("AvistamientoDeFauna").set_physics_process(false)
	verificar(leyendas.maestro.global_position.distance_to(mundo.get_node("Tablon").global_position)<7,"Maestro junto al tablón de Junco")
	var cadena: Resource=load("res://encargos/cadenas/puerto_junco.tres")
	verificar(cadena.encargos.size()==7 and not raros.id in cadena.encargos,"encargo adicional sin alterar la cadena de siete")
	verificar(not is_instance_valid(leyendas.ejemplar),"leyenda ausente antes de aceptar")
	verificar(veto.puede_ingresar() and not veto.conceder_paso(),"visita inicial abierta; no inventa el respaldo del jefe")
	var registros:=registros_junco()
	gestor.desde_diccionario({"encargos":registros.slice(0,6)})
	verificar(not gestor.puede_aceptar(raros),"seis entregas todavía no ofrecen la leyenda")
	gestor.desde_diccionario({"encargos":registros})
	verificar(gestor.puede_aceptar(raros) and mundo.get_node("Tablon").publicaciones().has(raros),"séptima entrega publica Animales raros")
	var maestro: Node3D=leyendas.maestro
	verificar(maestro.ofertas_de_clase(jugador).size()==2,"ofrece Uscita y Escarión por sus hitos")
	var c: RefCounted=jugador.estilo_de_pelea.cacerias
	verificar(not c.pendiente("uscita_especial_bajios",2),"el hito llama al Maestro sin asignar a distancia")
	verificar(maestro.recibir_caceria(jugador,"uscita_especial_bajios") and not maestro.recibir_caceria(jugador,"uscita_especial_bajios"),"NPC entrega una sola vez la cacería de clase")
	await esperar(func() -> bool:return is_instance_valid(mundo.get_node("CaceriaDeClase").criatura),"asignación crea el especial existente")
	gestor.aceptar(raros)
	verificar(gestor.estado_de(raros)==1,"se acepta la leyenda")
	leyendas._sincronizar()
	await cuadros()
	var animal: Node3D=leyendas.ejemplar
	verificar(is_instance_valid(animal) and animal.anomala and animal.encuentro_unico,"un ejemplar azul único aparece al aceptar")
	verificar(animal.ficha_de_combate.salud==24 and animal.ficha_de_combate.nivel==2 and animal.caceria_de_clase==&"","ficha N2 en rango sin confundir recompensa Domador")
	verificar(animal.get_node("Modelo").get_meta("modelo_recibido","")=="uscita_anomalo","usa el Uscita anómalo recibido de Meshy")
	var consulta:=PhysicsShapeQueryParameters3D.new()
	var esfera:=SphereShape3D.new()
	esfera.radius=.35
	consulta.shape=esfera
	consulta.transform=Transform3D(Basis.IDENTITY,animal.global_position+Vector3.UP*.7)
	consulta.collision_mask=1
	consulta.exclude=[animal.get_rid(),jugador.get_rid()]
	verificar(animal.global_position.y>.1 and animal.get_world_3d().direct_space_state.intersect_shape(consulta).is_empty(),"colina firme sin aparición dentro de rocas")
	var instancia:=animal.get_instance_id()
	leyendas._sincronizar()
	verificar(leyendas.ejemplar.get_instance_id()==instancia and not anomalias.tirar(),"sin duplicados ni anómalos aleatorios antes de entregar")
	jugador.teletransportar(animal.global_position+Vector3(2,.2,0))
	await cuadros(20)
	interfaz.combate.pausa_de_resultado=.01
	interfaz.combate.pausa_de_victoria=.01
	animal.entrar_en_combate(jugador)
	await esperar(func() -> bool:return interfaz.combate.visible and interfaz.combate.motor!=null,"leyenda abre combate habitual")
	interfaz.combate.motor.rival.pv=1
	interfaz.combate.motor.tirar=func(caras: int) -> int:return caras
	interfaz.combate._accion("atacar")
	await esperar(func() -> bool:return not interfaz.combate.visible,"victoria retorna automáticamente a la aventura")
	await cuadros(12)
	verificar(gestor.estado_de(raros)==2 and anomalias.fichas==1,"victoria cuenta una leyenda y una ficha")
	verificar(not c.vinculo and not anomalias.apariciones_habilitadas,"leyenda no regala Vínculo ni habilita apariciones sin entrega")
	leyendas._sincronizar()
	await cuadros()
	verificar(not is_instance_valid(leyendas.ejemplar),"leyenda cazada no reaparece")
	gestor.entregar(raros)
	verificar(gestor.entregado(raros.id) and anomalias.tirar(),"entregar al Maestro habilita las apariciones")
	var copiada: Dictionary=anomalias.a_diccionario()
	anomalias.desde_diccionario({"fichas":4,"coleccion":{"Uscita":4}})
	verificar(anomalias.fichas==4 and not anomalias.tirar(),"partida antigua conserva fichas y espera introducción")
	anomalias.desde_diccionario(copiada)
	verificar(anomalias.apariciones_habilitadas and anomalias.fichas==1,"desbloqueo y ficha sobreviven a restaurar")
	registros=gestor.a_diccionario().encargos
	registros.append({"id":"puerto_albor_testigo_silenciado","estado":3,"elementos":["acusacion"]})
	gestor.desde_diccionario({"encargos":registros})
	veto.actualizar()
	verificar(not veto.puede_ingresar() and not veto.conceder_paso(),"expulsión impide entrar sin el jefe")
	verificar(veto.entradas.all(func(entrada: Node3D) -> bool:return not entrada._zona.disponible),"ambas entradas respetan el veto")
	verificar(veto.guardias.all(func(guardia: Node3D) -> bool:return guardia.visible and guardia.get_node("Interactuable").disponible),"guardias físicos ofrecen diálogo de rechazo")
	verificar(mundo.get_node("Albor/SalidaAlSendero")._zona.disponible,"el veto no bloquea salir")
	verificar(mundo.get_node("BoteAAlbor").destino==mundo.get_node("RetornoDeAlbor"),"bote desde Cayo desembarca fuera del veto")
	var luz: Resource=load("res://encargos/puerto_albor_echa_luz.tres")
	gestor.aceptar(luz)
	gestor.contar(luz.clave_de_conteo,&"jefe")
	verificar(gestor.contado(luz,&"jefe"),"el jefe acompaña tras reconocer la nota")
	verificar(not veto.puede_ingresar() and veto.conceder_paso() and veto.puede_ingresar(),"hablar con el guardia concede el paso con el jefe")
	verificar(gestor.avance_de(luz)==1 and gestor.estado_de(luz)==1,"permiso no cuenta como uno de los tres aldeanos")
	verificar(veto.entradas[0]._zona.disponible and not veto.entradas[1]._zona.disponible,"abre entrada principal; montaña conserva sus siete encargos")
	verificar(mundo.get_node("BoteAAlbor").destino==mundo.get_node("LlegadaAlbor"),"bote recupera su muelle normal")
	verificar(mundo.get_node("IntrigaAlbor")._bloqueadores.all(func(vecino: Node3D) -> bool:return vecino.get_node("Interactuable").disponible),"tres conversaciones interiores siguen pendientes")
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar el permiso, la leyenda y la asignación")
	await scene_changed
	enlazar()
	await esperar(func() -> bool:return leyendas._lista and veto._lista,"reconstrucción completa tras cargar")
	verificar(veto.permiso_concedido and veto.puede_ingresar(),"el guardia recuerda el permiso")
	verificar(gestor.entregado(raros.id) and anomalias.apariciones_habilitadas and not is_instance_valid(leyendas.ejemplar),"leyenda entregada conserva desbloqueo sin repetirse")
	verificar(jugador.estilo_de_pelea.cacerias.pendiente("uscita_especial_bajios",2),"encargo del Maestro conserva asignación al cargar")
	for i in 3:gestor.contar(luz.clave_de_conteo,StringName("habitante_%d"%i))
	verificar(gestor.estado_de(luz)==2,"tres aldeanos completan el objetivo original de cuatro pasos")
	gestor.entregar(luz)
	veto.permiso_concedido=false
	verificar(veto.puede_ingresar(),"investigación entregada abre definitivamente sin permiso antiguo")
	anomalias.probabilidad=anomalias.PROBABILIDAD
	for archivo: String in [guardado.ruta,guardado.ruta+".bak",guardado.ruta+".tmp"]:
		if FileAccess.file_exists(archivo):DirAccess.remove_absolute(archivo)
	print("MAESTRO_VETO_FINAL controles=",total," fallos=",fallos)
	quit(fallos)
