class_name Jugador
extends CharacterBody3D
## El protagonista: se mueve en tercera persona, salta y hace doble salto.
##
## Todos los valores se pueden ajustar en el Inspector sin tocar el código.
## Cómo se ve y cómo se anima lo decide la figura (ver figura.gd).

var progreso := ProgresoJugador.new()
## El nivel también se refleja en la progresión y en los datos del próximo combate.
@export var nivel_de_prueba := 2:
	set(valor):
		nivel_de_prueba = clampi(valor, 1, 10)
		progreso.nivel = nivel_de_prueba
var pv_actuales := -1
var estilo_de_pelea := EstiloDelGuerrero.new()
var equipo := EquipoJugador.new()
var consumibles := BolsaConsumibles.new()
var llaves := LlavesJugador.new()
var monedero := Monedero.new()
var _arma_visible: ArmaDelGuerrero
## Presentación provisional: manos libres en aventura; el arma equipada conserva sus reglas.
@export var mostrar_arma_en_exploracion := false:
	set(valor):
		mostrar_arma_en_exploracion = valor
		if is_instance_valid(_arma_visible):_arma_visible.en_manos = valor
var acompanante_domador: CharacterBody3D
## Los archivos anteriores sin campo conservan su compañero. El origen nuevo exige su rescate.
var whiskerwolf_reclutado := true
var nombre_whiskerwolf := ""

@export_group("Movimiento")
## Velocidad máxima al caminar, en metros por segundo.
@export var velocidad := 3.0
## Aumento de velocidad al mantener Correr en tierra firme.
@export_range(1.0, 3.0, 0.01) var ritmo_de_carrera := 2.6033333333
## Fracción de velocidad que conserva al vadear con el agua a la cintura.
@export_range(0.3, 1.0, 0.01) var ritmo_en_agua := 0.58
## Qué tan rápido alcanza la velocidad máxima.
@export var aceleracion := 45.0
## Qué tan rápido se detiene al soltar los controles.
@export var frenado := 55.0
## Cuánto control queda en el aire (0 = ninguno, 1 = igual que en el suelo).
@export_range(0.0, 1.0) var control_en_el_aire := 0.55

## Altura máxima de un canto que puede subir caminando; no permite trepar muros.
@export_range(0.0,0.4,0.01) var altura_de_escalon := 0.32

@export_group("Natación de superficie")
## Permite nadar donde hay agua y un fondo del escenario válido.
@export var puede_nadar := true
## Velocidad en el agua, en metros por segundo; provisional.
@export var velocidad_de_nado := 3.2
## Profundidad de agua necesaria para comenzar a nadar.
@export var profundidad_para_nadar := 0.75
## Profundidad donde recupera el apoyo al acercarse a la orilla.
@export var profundidad_para_salir := 0.5
## Distancia de los pies a la superficie mientras flota.
@export var inmersion_al_nadar := 0.65
## Alcance para apoyar el cuerpo al salir por una orilla baja.
@export var alcance_de_orilla := 0.7
## No trepa acantilados al salir del agua.
@export var altura_maxima_de_orilla := 0.65
var nadando := false
## Una secuencia puede guiar la carrera sin simular teclas ni mover el cuerpo por fuera de su física.
var recorrido_guiado := false
var destino_guiado := Vector3.ZERO

@export_group("Salto")
## Altura máxima del salto, en metros.
@export var altura_de_salto := 1.5
## Segundos que tarda en llegar al punto más alto.
@export var tiempo_de_subida := 0.36
## Segundos que tarda en caer desde el punto más alto.
@export var tiempo_de_caida := 0.3
## Margen para saltar justo después de pisar fuera de un borde.
@export var tiempo_coyote := 0.12
## Margen para que cuente un salto pulsado justo antes de aterrizar.
@export var memoria_de_salto := 0.12
## Al soltar el botón antes de tiempo, el salto se acorta a esta fracción.
@export_range(0.0, 1.0) var corte_de_salto := 0.45
@export var velocidad_maxima_de_caida := 22.0

@export_group("Estribos del Risco")
## Permite impulsarse una segunda vez en el aire.
@export var doble_salto := true
## Altura que gana el segundo impulso, en metros.
@export var altura_de_doble_salto := 1.3

@export_group("Caídas")
## Por debajo de esta altura, el protagonista vuelve al último lugar seguro.
@export var altura_minima := -1.1
## Un lugar cuenta como seguro si está al menos esta distancia por encima.
@export var margen_seguro := 0.5

var _coyote := 0.0
var _memoria := 0.0
var _saltos_en_el_aire := 0
var _estaba_en_el_suelo := true
var _ultimo_lugar_seguro := Vector3.ZERO

@onready var modelo: Figura = $Modelo
@onready var camara: Node3D = $Camara
@onready var polvo: CPUParticles3D = $Polvo


func _ready() -> void:
	var escena_actual:=get_parent()
	while escena_actual!=null and escena_actual.scene_file_path.is_empty():escena_actual=escena_actual.get_parent()
	if escena_actual!=null:
		var previo: Dictionary=Guardado._datos.get("escenarios",{}).get(escena_actual.scene_file_path,{}).get("Jugador",{})
		whiskerwolf_reclutado=previo.get("whiskerwolf_reclutado",true)==true
		nombre_whiskerwolf = str(previo.get("nombre_whiskerwolf", ""))
	var inicial := CatalogoDeClases.crear(Guardado.clase_inicial,Guardado.subclase_inicial)
	if inicial!=null:estilo_de_pelea=inicial
	if pv_actuales < 0:
		pv_actuales = salud_maxima()
	add_to_group(&"persistentes")
	add_to_group(&"protagonista")
	progreso.nivel = nivel_de_prueba
	progreso.cambiado.connect(_al_cambiar_progreso)
	Encargos.hito.connect(_al_hito_de_experiencia)
	equipo.cambiado.connect(_al_cambiar_equipo)
	consumibles.cambiado.connect(_al_cambiar_equipo)
	llaves.cambiado.connect(_al_cambiar_equipo)
	monedero.cambiado.connect(_al_cambiar_equipo)
	_ultimo_lugar_seguro = global_position
	_actualizar_arma_visible()
	if modelo.has_method("mostrar_equipo"):modelo.mostrar_equipo(equipo)
	_recuperar_recompensas_de_encargos.call_deferred()
	_conectar_cacerias()
	var observador: Node=load("res://jugador/observador_de_fauna.gd").new()
	observador.name="AvistamientoDeFauna"
	add_child(observador)


func _physics_process(delta: float) -> void:
	if _actualizar_natacion(delta):
		return
	var en_el_suelo := is_on_floor()

	if en_el_suelo:
		_coyote = tiempo_coyote
		_saltos_en_el_aire = 1 if doble_salto else 0
		if global_position.y > maxf(altura_minima + margen_seguro, _superficie_agua()):
			_ultimo_lugar_seguro = global_position
	else:
		_coyote -= delta
		velocity.y = maxf(velocity.y - _gravedad() * delta, -velocidad_maxima_de_caida)

	# Durante un diálogo o combate, el protagonista no responde a los controles.
	var libre: bool = not Interfaz.ocupada()

	_memoria -= delta
	if libre and Input.is_action_just_pressed("saltar"):
		_memoria = memoria_de_salto
	if libre and _memoria > 0.0:
		if _coyote > 0.0:
			_saltar(altura_de_salto)
		elif _saltos_en_el_aire > 0:
			_saltos_en_el_aire -= 1
			_saltar(altura_de_doble_salto)
			modelo.al_doble_salto()
			_levantar_polvo()
	if Input.is_action_just_released("saltar") and velocity.y > 0.0:
		velocity.y *= corte_de_salto

	# El movimiento es relativo a la cámara: "adelante" es hacia donde mira.
	var entrada := Vector2.ZERO
	if libre:
		entrada = Input.get_vector("mover_izquierda", "mover_derecha", "mover_adelante", "mover_atras")
	var direccion := Vector3(entrada.x, 0.0, entrada.y).rotated(Vector3.UP, camara.rotation.y)
	var guiado: bool = recorrido_guiado and not Interfaz.dialogo.abierto and not Interfaz.combate.visible and not Interfaz.en_travesia
	if guiado:
		direccion = Vector3(destino_guiado.x-global_position.x,0,destino_guiado.z-global_position.z).normalized()
	var profundidad := clampf(-global_position.y / 0.90, 0.0, 1.0)
	var impulso := ritmo_de_carrera if guiado or (libre and Input.is_action_pressed(&"correr")) else 1.0
	var velocidad_objetivo := velocidad * lerpf(impulso, ritmo_en_agua, profundidad)
	var cambio := aceleracion if direccion.length_squared()>.001 else frenado
	if not en_el_suelo:
		cambio *= control_en_el_aire
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).move_toward(direccion * velocidad_objetivo, cambio * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z

	var velocidad_de_caida := -velocity.y
	if (libre or guiado) and en_el_suelo and velocity.y<=0:
		_subir_canto(Vector3(velocity.x,0,velocity.z)*delta)
	move_and_slide()

	if is_on_floor() and not _estaba_en_el_suelo and velocidad_de_caida > 4.0:
		modelo.al_aterrizar()
		_levantar_polvo()
	_estaba_en_el_suelo = is_on_floor()

	if global_position.y < altura_minima:
		teletransportar(_ultimo_lugar_seguro)

	var desplazamiento := get_real_velocity()
	var rapidez := Vector2(desplazamiento.x, desplazamiento.z).length()
	var carrera := clampf((rapidez - velocidad) / maxf(0.01, velocidad * (ritmo_de_carrera - 1.0)), 0.0, 1.0)
	camara.impulso_de_carrera = carrera if libre or guiado else 0.0
	modelo.animar(delta, desplazamiento, velocidad, is_on_floor(), direccion, carrera)


## Detiene el desplazamiento y hace que la figura mire al otro combatiente.
func encarar(destino: Vector3) -> void:
	_memoria = 0.0
	velocity.x = 0.0
	velocity.z = 0.0
	camara.impulso_de_carrera = 0.0
	var hacia := destino - global_position
	modelo.global_rotation.y = atan2(-hacia.x, -hacia.z)


## Mueve al protagonista de golpe a otro lugar, sin deslizarlo hasta allí.
func teletransportar(destino: Vector3) -> void:
	global_position = destino
	velocity = Vector3.ZERO
	camara.impulso_de_carrera = 0.0
	if destino.y >= _superficie_agua():
		_ultimo_lugar_seguro = destino
	reset_physics_interpolation()
	camara.centrar()
	if is_instance_valid(acompanante_domador):acompanante_domador.reunirse()


# La gravedad sale de la altura y los tiempos de salto elegidos. Se cae más
# rápido de lo que se sube: el salto se siente más firme.
func _gravedad() -> float:
	var tiempo := tiempo_de_subida if velocity.y > 0.0 else tiempo_de_caida
	return 2.0 * altura_de_salto / (tiempo * tiempo)


func _saltar(altura: float) -> void:
	var gravedad_de_subida := 2.0 * altura_de_salto / (tiempo_de_subida * tiempo_de_subida)
	velocity.y = sqrt(2.0 * gravedad_de_subida * altura)
	_coyote = 0.0
	_memoria = 0.0
	modelo.al_saltar()


func _levantar_polvo() -> void:
	# El nodo Agua dibuja la salpicadura bajo el nivel de la ribera.
	if global_position.y < 0.0:
		return
	polvo.global_position = global_position + Vector3.UP * 0.1
	polvo.restart()


## Se guarda el último apoyo seguro, nunca la posición en pleno salto o caída.
func a_diccionario() -> Dictionary:
	return {"posicion": [_ultimo_lugar_seguro.x, _ultimo_lugar_seguro.y, _ultimo_lugar_seguro.z],
		"whiskerwolf_reclutado":whiskerwolf_reclutado, "nombre_whiskerwolf":nombre_whiskerwolf, "doble_salto": doble_salto, "nivel": nivel_de_prueba, "progreso": progreso.a_diccionario(), "pv": pv_actuales, "armaduras": equipo.a_diccionario(), "equipo_guerrero": estilo_de_pelea.a_diccionario(), "consumibles":consumibles.a_diccionario(), "llaves":llaves.a_diccionario(), "monedero":monedero.a_diccionario()}


func desde_diccionario(datos: Dictionary) -> void:
	var posicion_guardada: Variant = datos.get("posicion", [])
	if posicion_guardada is Array and posicion_guardada.size() == 3:
		if posicion_guardada.all(func(valor: Variant) -> bool: return valor is float or valor is int):
			var destino := Vector3(posicion_guardada[0], posicion_guardada[1], posicion_guardada[2])
			if destino.is_finite() and destino.y > altura_minima + margen_seguro:
				teletransportar(destino + Vector3.UP * 0.05)
	doble_salto = bool(datos.get("doble_salto", true))
	nivel_de_prueba = maxi(1, int(datos.get("nivel", nivel_de_prueba)))
	var progreso_guardado: Variant = datos.get("progreso", {})
	progreso.restaurar(progreso_guardado if progreso_guardado is Dictionary else {}, nivel_de_prueba)
	var estilo_guardado: Variant = datos.get("equipo_guerrero", {})
	estilo_de_pelea = CatalogoDeClases.restaurar(estilo_guardado if estilo_guardado is Dictionary else {})
	whiskerwolf_reclutado=datos.get("whiskerwolf_reclutado",true)==true
	nombre_whiskerwolf = str(datos.get("nombre_whiskerwolf", ""))
	_conectar_cacerias()
	var pv_guardados: Variant = datos.get("pv")
	if (pv_guardados is int or pv_guardados is float) and is_finite(float(pv_guardados)):
		pv_actuales = clampi(int(pv_guardados), 0, salud_maxima())
	var armaduras: Variant = datos.get("armaduras", {})
	equipo.restaurar(armaduras if armaduras is Dictionary else {}, nivel_de_prueba, estilo_de_pelea.clase)
	var bolsa: Variant = datos.get("consumibles",{})
	consumibles.restaurar(bolsa if bolsa is Dictionary else {})
	var llaves_guardadas: Variant = datos.get("llaves",[])
	llaves.restaurar(llaves_guardadas if llaves_guardadas is Array else [])
	var dinero: Variant = datos.get("monedero",{})
	monedero.restaurar(dinero if dinero is Dictionary else {})
	_recuperar_recompensas_de_encargos()
	_actualizar_arma_visible()


func entrenar_estilo(instructor: Node3D, estilo: String, tecnica := "") -> bool:
	if estilo_de_pelea.clase != "Guerrero":return false
	if not is_instance_valid(instructor) or not instructor.is_in_group("instructores_de_estilos"):
		return false
	if global_position.distance_to(instructor.global_position) > 3.2 or Interfaz.combate.visible:
		return false
	if nivel_de_prueba < 2 or not KitGuerrero.ALTERNATIVAS.has(estilo) or not tecnica in KitGuerrero.ALTERNATIVAS[estilo]:
		return false
	if not estilo_de_pelea.entrenar(estilo):
		return false
	estilo_de_pelea.elegir_tecnica(tecnica)
	_actualizar_arma_visible()
	Guardado.solicitar_guardado()
	return true


func equipar_arma(id: String) -> bool:
	if Interfaz.combate.visible or Interfaz.en_secuencia or not estilo_de_pelea.equipar(id):
		return false
	_actualizar_arma_visible()
	Guardado.solicitar_guardado()
	return true


func _actualizar_arma_visible() -> void:
	if not modelo is FiguraKlaimyr:
		return
	if is_instance_valid(_arma_visible):
		_arma_visible.free()
	_arma_visible = ArmaDelGuerrero.new()
	_arma_visible.instalar(modelo, estilo_de_pelea.arma)
	_arma_visible.name = "ArmaEquipada"
	_arma_visible.en_manos = mostrar_arma_en_exploracion


func elegir_tecnica(instructor: Node3D, id: String) -> bool:
	if not is_instance_valid(instructor) or not instructor.is_in_group("instructores_de_estilos"):
		return false
	if nivel_de_prueba < 2 or global_position.distance_to(instructor.global_position) > 3.2 or Interfaz.combate.visible:
		return false
	return estilo_de_pelea.elegir_tecnica(id)


## Elegir una pasiva no cambia clase, arma ni la configuración de habilidades activas.
func elegir_pasiva(id: String) -> bool:
	if Interfaz.combate.visible or not estilo_de_pelea.elegir_pasiva(id, nivel_de_prueba):
		return false
	Guardado.solicitar_guardado()
	return true


## La clase fija determina la Salud; equipar otro estilo no cambia este crecimiento.
func salud_maxima() -> int:
	return estilo_de_pelea.salud_maxima(nivel_de_prueba)

func _al_cambiar_progreso() -> void:
	nivel_de_prueba = progreso.nivel
	Guardado.solicitar_guardado()

func _al_hito_de_experiencia(encargo: Encargo, estado: int) -> void:
	if estado == Encargos.Estado.COMPLETADO:
		progreso.por_encargo(encargo.nivel_objetivo_de_zona, encargo.titulo, encargo.peso_experiencia)
		_recibir_recompensas_de_encargo(encargo,true)

func _recibir_recompensas_de_encargo(encargo: Encargo, avisar: bool) -> bool:
	var nuevas := false
	for i in encargo.recompensas_consumibles.size():
		var ficha := encargo.recompensas_consumibles[i]
		if ficha == null:continue
		if consumibles.reclamar("encargo:%s:consumible:%d"%[encargo.id,i],ficha.id,1):
			nuevas = true
			if avisar:Interfaz.mostrar_hallazgo(ficha.nombre,1,"Consumibles")
	if monedero.recibir(encargo.recompensa_monedas,"encargo:"+str(encargo.id)):
		nuevas = true
		if avisar:Interfaz.mostrar_aviso_contextual("Recompensa de encargo","%s +%d"%[monedero.reglas.nombre_moneda,encargo.recompensa_monedas])
	if encargo.recompensa_llave!=null and llaves.recibir(encargo.recompensa_llave.id):
		nuevas = true
		if avisar:Interfaz.mostrar_hallazgo(encargo.recompensa_llave.nombre,1,"Objetos clave")
	for pieza: PiezaArmadura in encargo.recompensas_equipo:
		if pieza == null:continue
		var origen := "encargo:%s:%s"%[encargo.id,pieza.id]
		if equipo.recibir(pieza.id,1,origen):
			nuevas = true
			if avisar:Interfaz.mostrar_hallazgo(pieza.nombre,1,"Equipo")
	return nuevas

func _recuperar_recompensas_de_encargos() -> void:
	var nuevas := false
	for encargo: Encargo in Encargos.historial():
		if Encargos.estado_de(encargo)==Encargos.Estado.COMPLETADO:
			if _recibir_recompensas_de_encargo(encargo,false):nuevas = true
	# Se espera al final de la restauración de todos los nodos, sin repetir EXP ni avisos.
	if nuevas:Guardado.solicitar_guardado.call_deferred()


func configurar_duelo(datos: Dictionary) -> void:
	estilo_de_pelea.aplicar_al_duelo(datos, nivel_de_prueba)
	if estilo_de_pelea is EstiloDelExplorador and estilo_de_pelea.estilo=="domador":
		datos.player["whiskerwolf_reclutado"]=whiskerwolf_reclutado
		if not whiskerwolf_reclutado:datos.player["vinculo_persecucion"]=false
	datos.player.armor = equipo.para_combate()
	datos.player.hpInitial = clampi(pv_actuales, 0, salud_maxima())

func nombrar_whiskerwolf(nombre_elegido: String) -> bool:
	var validador := preload("res://interfaz/narrativa/nombre_de_personaje.gd")
	if not whiskerwolf_reclutado or not validador.es_valido(nombre_elegido):
		return false
	var anterior := nombre_whiskerwolf
	nombre_whiskerwolf = nombre_elegido
	if not Guardado.guardar():
		nombre_whiskerwolf = anterior
		return false
	_actualizar_acompanante_domador()
	return true


func _actualizar_acompanante_domador() -> void:
	modelo.set_meta("whiskerwolf_reclutado",whiskerwolf_reclutado)
	modelo.set_meta("nombre_whiskerwolf", nombre_whiskerwolf)
	var corresponde := whiskerwolf_reclutado and estilo_de_pelea is EstiloDelExplorador and estilo_de_pelea.estilo=="domador"
	if not corresponde:
		if is_instance_valid(acompanante_domador):
			remove_child(acompanante_domador)
			acompanante_domador.queue_free()
		acompanante_domador = null
		return
	if is_instance_valid(acompanante_domador):
		acompanante_domador.actualizar_nombre(nombre_whiskerwolf)
		return
	acompanante_domador = load("res://fauna/companeros/acompanante_del_domador.gd").new()
	acompanante_domador.name = "AcompananteDelDomador"
	add_child(acompanante_domador)
	acompanante_domador.actualizar_nombre(nombre_whiskerwolf)

func _conectar_cacerias() -> void:
	_actualizar_acompanante_domador()
	if not estilo_de_pelea is EstiloDelExplorador:return
	var cacerias: CaceriasDelExplorador=estilo_de_pelea.cacerias
	if not cacerias.cambiado.is_connected(_al_cambiar_cacerias):cacerias.cambiado.connect(_al_cambiar_cacerias)
	if not cacerias.vinculo_obtenido.is_connected(_al_obtener_vinculo):cacerias.vinculo_obtenido.connect(_al_obtener_vinculo)
	if not cacerias.recompensa_obtenida.is_connected(_al_obtener_orden):cacerias.recompensa_obtenida.connect(_al_obtener_orden)

func avistar_fauna(nombre: String) -> void:
	if not estilo_de_pelea is EstiloDelExplorador:return
	var id := CaceriasDelExplorador.identificar(nombre)
	if estilo_de_pelea.cacerias.avistar(id):
		for ficha: Resource in estilo_de_pelea.kit.definiciones_de_caceria:
			if str(ficha.especie)==id and ficha.encargo_de_desbloqueo==&"":Interfaz.mostrar_aviso_contextual(str(ficha.titulo),estilo_de_pelea.cacerias.resumen_de(ficha,nivel_de_prueba)+"\nTab → Diario")

func registrar_victoria_de_caceria(nombre: String,objetivo := "") -> void:
	if not estilo_de_pelea is EstiloDelExplorador:return
	estilo_de_pelea.cacerias.registrar_victoria(CaceriasDelExplorador.identificar(nombre),nivel_de_prueba,objetivo)

func _al_cambiar_cacerias() -> void:Guardado.solicitar_guardado()

func _al_obtener_vinculo() -> void:
	Interfaz.mostrar_aviso_contextual("Vínculo de Persecución aprendido","El compañero responderá a una Marca de Rastreo acertada en la próxima pelea.\nI → Habilidades")

func _al_obtener_orden(id: String) -> void:
	if id=="vinculo_persecucion":return
	var detalle: String="Pasiva disponible en la próxima pelea; potencia el disparo que consume En la mira." if id=="pulso_cazador" else "Disponible y equipada en la próxima pelea, sin requerir En la mira." if estilo_de_pelea.estilo=="cazador" else "Disponible en la próxima pelea contra un rival Rastreado."
	Interfaz.mostrar_aviso_contextual("Aprendiste "+str(estilo_de_pelea.kit.nombres().get(id,id)),detalle+"\nI → Habilidades")

func recuperar_vida(cantidad := -1) -> int:
	if Interfaz.combate.visible or Interfaz.en_secuencia:
		return 0
	var antes := pv_actuales
	pv_actuales = salud_maxima() if cantidad < 0 else clampi(pv_actuales + cantidad, 0, salud_maxima())
	Guardado.solicitar_guardado()
	return pv_actuales - antes

func motivo_bloqueo_consumible(id: String) -> String:
	if not consumibles.catalogo.has(id) or consumibles.cantidad(id)<=0:return "No llevás ese consumible."
	if Interfaz.combate.visible or Interfaz.en_secuencia:return "Se usa durante la exploración."
	if Interfaz.dialogo.abierto or pv_actuales<=0:return "No podés usarlo en este momento."
	if pv_actuales>=salud_maxima():return "Ya tenés toda tu vida; no se consumirá el objeto."
	return ""

func usar_consumible(id: String) -> int:
	if not motivo_bloqueo_consumible(id).is_empty():return 0
	var ficha: Consumible = consumibles.catalogo[id]
	if ficha.curacion<=0 or not consumibles.consumir(id):return 0
	# Sin esperas entre consumo y curación: el guardado diferido recibe ambos cambios juntos.
	return recuperar_vida(ficha.curacion)

func _al_cambiar_equipo() -> void:
	if is_instance_valid(modelo) and modelo.has_method("mostrar_equipo"):modelo.mostrar_equipo(equipo)
	Guardado.solicitar_guardado()

func _superficie_agua() -> float:
	var agua := get_parent().get_node_or_null("Agua") as Node3D
	return agua.global_position.y if agua != null else -INF

func _actualizar_natacion(delta: float) -> bool:
	var nivel := _superficie_agua()
	var activo := false
	if puede_nadar and is_finite(nivel) and global_position.y < nivel - .25:
		# Consulta bajo los puentes: una pasarela por encima no es el fondo del agua.
		var desde := Vector3(global_position.x, maxf(global_position.y + .2, nivel + .1), global_position.z)
		var consulta := PhysicsRayQueryParameters3D.create(desde, desde - Vector3.UP * 100.0, Suelo.CAPA_DEL_MUNDO)
		consulta.exclude = [get_rid()]
		var fondo := get_world_3d().direct_space_state.intersect_ray(consulta)
		if not fondo.is_empty():
			var profundidad: float = nivel - fondo.position.y
			activo = profundidad > (profundidad_para_salir if nadando else profundidad_para_nadar)
	nadando = activo
	modelo.nadando = activo
	if not activo:
		return false
	_memoria = 0
	_coyote = 0
	_saltos_en_el_aire = 0
	var libre: bool = not Interfaz.ocupada()
	var entrada := Input.get_vector("mover_izquierda", "mover_derecha", "mover_adelante", "mover_atras") if libre else Vector2.ZERO
	var direccion := Vector3(entrada.x, 0, entrada.y).rotated(Vector3.UP, camara.rotation.y)
	var horizontal := Vector3(velocity.x, 0, velocity.z).move_toward(direccion * velocidad_de_nado, aceleracion * delta)
	velocity = horizontal
	# Apoya el cuerpo al llegar a una orilla baja; las colisiones siguen activas.
	var destino_y := nivel - inmersion_al_nadar
	if direccion.length_squared() > .01:
		var adelante := global_position + direccion * alcance_de_orilla
		var consulta_orilla := PhysicsRayQueryParameters3D.create(Vector3(adelante.x,nivel + 1.0,adelante.z),Vector3(adelante.x,nivel - 5.0,adelante.z),Suelo.CAPA_DEL_MUNDO)
		consulta_orilla.exclude = [get_rid()]
		var orilla := get_world_3d().direct_space_state.intersect_ray(consulta_orilla)
		if not orilla.is_empty() and orilla.position.y <= nivel + altura_maxima_de_orilla:
			destino_y = maxf(destino_y, orilla.position.y + .12)
	velocity.y = clampf((destino_y - global_position.y) * 8.0, -3.0, 4.0)
	move_and_slide()
	_estaba_en_el_suelo = false
	camara.impulso_de_carrera = 0
	modelo.animar(delta, velocity, velocidad_de_nado, false, direccion, 0)
	return true

## Comprueba espacio sobre la cápsula y apoyo firme antes de salvar un escalón bajo.
func _subir_canto(movimiento: Vector3) -> void:
	if altura_de_escalon<=0 or movimiento.length_squared()<.00001:return
	var choque := KinematicCollision3D.new()
	if not test_move(global_transform,movimiento,choque):return
	if choque.get_normal().y>.65:return
	var elevado := global_transform
	if test_move(elevado,Vector3.UP*altura_de_escalon):return
	elevado.origin.y += altura_de_escalon
	var avance := movimiento.normalized()*maxf(movimiento.length(),.18)
	if test_move(elevado,avance):return
	elevado.origin += avance
	var apoyo := KinematicCollision3D.new()
	if not test_move(elevado,Vector3.DOWN*(altura_de_escalon+.05),apoyo):return
	if apoyo.get_normal().y<cos(floor_max_angle):return
	var subida := altura_de_escalon+apoyo.get_travel().y
	if subida<.015 or subida>altura_de_escalon:return
	global_position.y += subida+.002
	velocity.y = 0

func guiar_hacia(destino: Vector3) -> void:
	destino_guiado = destino
	recorrido_guiado = true

func detener_recorrido_guiado() -> void:
	recorrido_guiado = false
	velocity.x = 0
	velocity.z = 0
