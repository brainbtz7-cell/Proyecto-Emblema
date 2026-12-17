extends DadorDeEncargos
## Un mismo contacto entrega desafíos de clase y la introducción a los Anómalos.
const RAROS := preload("res://encargos/animales_raros.tres")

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

func _actualizar() -> void:
	if _zona==null:return
	_zona.disponible=visible
	var jugador:=get_tree().get_first_node_in_group("protagonista") as Node3D
	var estado:=Encargos.estado_de(RAROS)
	_globo.visible=visible and (not ofertas_de_clase(jugador).is_empty() or estado in [Encargos.Estado.DISPONIBLE,Encargos.Estado.CUMPLIDO])
	_globo.texture=preload("res://personajes/globo_de_entrega.svg") if estado==Encargos.Estado.CUMPLIDO else preload("res://personajes/globo_de_encargo.svg")

func _al_hablar(jugador: Jugador) -> void:
	_mirar_a(jugador.global_position)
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
	var eleccion: int=await Interfaz.dialogo.preguntar(nombre,"Los rastros cuentan historias. ¿Qué querés saber?",opciones,opciones.size()-1)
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
