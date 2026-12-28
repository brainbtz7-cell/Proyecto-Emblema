extends DadorDeEncargos
## Un mismo contacto entrega desafíos de clase y la introducción a los Anómalos.
const RAROS := preload("res://encargos/animales_raros.tres")
## Distancia para que el maestro salude al recibir al compañero por primera vez.
@export var distancia_para_nombrar := 2.4
var _invito_a_nombrar := false
var _nombrando := false

func cacerias_de(jugador: Node3D) -> CaceriasDelExplorador:
	if jugador!=null and jugador.estilo_de_pelea is EstiloDelExplorador:
		var c: CaceriasDelExplorador=jugador.estilo_de_pelea.cacerias
		if c.kit.asignacion_por_maestro:return c
	return null

func ofertas_de_clase(jugador: Node3D) -> Array[Resource]:
	var lista: Array[Resource]=[]
	var c:=cacerias_de(jugador)
	if c==null:return lista
	for ficha: Resource in c.kit.definiciones_de_caceria:
		var clave:=str(ficha.clave)
		if c.ofertable(clave,jugador.nivel_de_prueba) and not c.completada(clave) and not clave in c.asignadas:lista.append(ficha)
	return lista

func recibir_caceria(jugador: Node3D,clave: String) -> bool:
	var c:=cacerias_de(jugador)
	if c==null or not c.asignar(clave,jugador.nivel_de_prueba):return false
	Guardado.solicitar_guardado()
	_actualizar()
	return true

func necesita_nombre(jugador: Jugador) -> bool:
	return jugador != null and cacerias_de(jugador) != null and jugador.estilo_de_pelea.estilo == "domador" and jugador.whiskerwolf_reclutado and jugador.nombre_whiskerwolf.is_empty()


func _actualizar() -> void:
	if _zona==null:return
	_zona.disponible=visible
	var jugador:=get_tree().get_first_node_in_group("protagonista") as Jugador
	var estado:=Encargos.estado_de(RAROS)
	_globo.visible=visible and (necesita_nombre(jugador) or not ofertas_de_clase(jugador).is_empty() or estado in [Encargos.Estado.DISPONIBLE,Encargos.Estado.CUMPLIDO])
	_globo.texture=preload("res://personajes/globo_de_entrega.svg") if estado==Encargos.Estado.CUMPLIDO else preload("res://personajes/globo_de_encargo.svg")

func _physics_process(_delta: float) -> void:
	if _invito_a_nombrar or not is_visible_in_tree() or Interfaz.ocupada():
		return
	var jugador := get_tree().get_first_node_in_group("protagonista") as Jugador
	if necesita_nombre(jugador) and global_position.distance_to(jugador.global_position) <= distancia_para_nombrar:
		_invito_a_nombrar = true
		_al_hablar.call_deferred(jugador)


func _al_hablar(jugador: Jugador) -> void:
	_mirar_a(jugador.global_position)
	if necesita_nombre(jugador):
		_invito_a_nombrar = true
		await _pedir_nombre_del_companero(jugador)
		_actualizar()
		return
	if Encargos.estado_de(RAROS)==Encargos.Estado.CUMPLIDO:
		await _entregar_con_aviso(RAROS)
		Interfaz.dialogo.cerrar()
		return
	var fichas:=ofertas_de_clase(jugador)
	var opciones: Array[String]=[]
	for ficha: Resource in fichas:opciones.append("Cacería · "+str(ficha.titulo))
	var indice_raros:=-1
	if Encargos.puede_aceptar(RAROS) or Encargos.iniciada(RAROS):
		indice_raros=opciones.size()
		opciones.append("Animales raros" if not Encargos.entregado(RAROS.id) else "Las leyendas")
	opciones.append("Recordar mis cacerías")
	opciones.append("Despedirme")
	var eleccion: int=await Interfaz.dialogo.preguntar(nombre,"Acercate, te guardé un lugar. Los rastros cuentan historias y hoy tengo unas cuantas para compartir. ¿Por dónde empezamos?",opciones,opciones.size()-1)
	if eleccion>=0 and eleccion<fichas.size():
		var ficha: Resource=fichas[eleccion]
		var c:=cacerias_de(jugador)
		var aceptar: int=await Interfaz.dialogo.preguntar(nombre,"Tengo un desafío para vos: "+str(ficha.titulo)+".\n"+str(ficha.lugar)+"\nCazá un solo ejemplar especial.\n"+c.resumen_de(ficha,jugador.nivel_de_prueba),["Aceptar la cacería","Más adelante"],1)
		if aceptar==0:recibir_caceria(jugador,str(ficha.clave))
	elif eleccion==indice_raros and indice_raros>=0:
		if Encargos.puede_aceptar(RAROS):
			var aceptar: int=await Interfaz.dialogo.preguntar(nombre,RAROS.texto_de_oferta(),["Lo cazaré","Más adelante"],1)
			if aceptar==0:Encargos.aceptar(RAROS)
		else:await Interfaz.dialogo.decir(nombre,RAROS.cierre if Encargos.entregado(RAROS.id) else RAROS.indicacion)
	elif eleccion==opciones.size()-2:
		var c:=cacerias_de(jugador)
		await Interfaz.dialogo.decir(nombre,c.resumen(jugador.nivel_de_prueba) if c!=null else "Cada oficio tiene su camino. Los desafíos del compañero son para los Domadores de bestias; las leyendas sobre animales raros nos conciernen a todos.")
	Interfaz.dialogo.cerrar()


func _pedir_nombre_del_companero(jugador: Jugador) -> void:
	if _nombrando:return
	_nombrando = true
	await Interfaz.dialogo.decir(nombre, "Ese compañero eligió seguirte. Ahora le toca a él escuchar algo tuyo. ¿Cómo vas a llamarlo?")
	Interfaz.dialogo.cerrar()
	if not is_instance_valid(jugador) or not is_inside_tree():
		return
	var raton_anterior := Input.mouse_mode
	Interfaz.en_secuencia = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var pantalla := preload("res://interfaz/nombrar_acompanante.gd").new()
	Interfaz.add_child(pantalla)
	var elegido: String = await pantalla.elegido
	_nombrando = false
	Input.mouse_mode = raton_anterior
	Interfaz.en_secuencia = false
	Interfaz.registrar_cierre()
	if elegido.is_empty():return
	if jugador.nombrar_whiskerwolf(elegido):
		Interfaz.mostrar_aviso_contextual(elegido, "Tu compañero ya tiene un nombre.")
	else:
		Interfaz.mostrar_aviso_contextual("No se pudo guardar", "Hablá conmigo cuando quieras volver a intentarlo.")
