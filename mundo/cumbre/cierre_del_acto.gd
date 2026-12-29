extends Node3D
## Orquesta el cierre sobre la aventura, el guardado y el motor de combate existentes.
const PARAJE := preload("res://mundo/cumbre/paraje_de_cumbre.gd")
const VISION := preload("res://mundo/cumbre/vision_de_tableta.gd")
const LINEAS_DEL_ASCENSO := [
	"Probá las tablas cuando tense la cuerda. Yo me quedo de este lado hasta que cruces.",
	"Pasame el extremo de la cuerda. Si repartimos el peso entre los dos apoyos, aguanta.",
	"Reconozco el hierro de este anclaje. El que hirió a la Madre salió de nuestra mina. Al llegar, buscaré cómo sujetar el mecanismo.",
]
const PIEDAD := preload("res://encargos/la_voz_piedad.tres")
const CADENA := preload("res://encargos/cadenas/riscabruna.tres")
const FICHA := preload("res://nucleo/combate/serrabeak_prueba.tres")
## Guion de ensayo aprobado, sustituible sin alterar el estado de la secuencia.
@export_file("*.json") var archivo_de_guion := "res://mundo/cumbre/vision_tableta.json"
## Coordenadas técnicas de recortes aislados; su geografía canónica continúa al sur y luego al este del Nidal.
@export var origen_ascenso := Vector3(-4660,40,-240)
@export var origen_cumbre := Vector3(-4300,54,-240)
## Tiempo del despliegue visible, sin modificar la velocidad del personaje.
@export var tiempo_del_anclaje := .65
var ascenso: Node3D
var cumbre: Node3D
var madre: Node3D
var testigo: Node3D
var viaje_ciudad: BoteDeViaje
var paso_cumbre: BoteDeViaje
var resolucion := ""
var vision_paso := 0
var vision_en_vinetas_completa := false
var pagina_tableta: Control
var _raton_antes_de_tableta := Input.MOUSE_MODE_CAPTURED
var preguntar_por_profeta := false
var finalizado := false
var bienvenida := false
var _ocupado := false
var _listo := false
var _guia_fuera := false
var _guion: Dictionary
var _jefe: Node3D
var _modelo_jefe: Node3D
var _modelo_procesando := true
var _doblamiento := Transform3D.IDENTITY
var _ultimo_mecanismo := 0
var _cable_combate: MeshInstance3D
var _guia_combate: Node3D
var _colision_madre: StaticBody3D
@onready var ciudad: Node3D=get_parent()
@onready var mundo: Node3D=ciudad.get_parent()
@onready var jugador: CharacterBody3D=mundo.get_node("Jugador")

func _ready() -> void:
	add_to_group("persistentes")
	_guion=JSON.parse_string(FileAccess.get_file_as_string(archivo_de_guion))
	_jefe=ciudad.get_node("BarrioDeCanteros/Jefe")
	_modelo_jefe=_jefe.get_node("Modelo")
	_doblamiento=_modelo_jefe.transform
	ascenso=PARAJE.new()
	ascenso.name="Ascenso"
	ascenso.ascenso=true
	ascenso.position=origen_ascenso
	add_child(ascenso)
	cumbre=PARAJE.new()
	cumbre.name="Cumbre"
	cumbre.position=origen_cumbre
	add_child(cumbre)
	var nidal: Node3D=ciudad.get_node("NidalHerido")
	nidal.set_meta("etapa_final",false)
	nidal.set_meta("paso_siguiente_pos",Vector2(15,8))
	var llegada: Marker3D=ciudad._entrada(ascenso,"EntradaDesdeNidal",Vector3(-29,1.9,0),-PI/2)
	var regreso: Marker3D=ciudad._entrada(nidal,"RetornoDeCumbre",Vector3(15,1.4,3.5),PI)
	var acceso: BoteDeViaje=ciudad._paso(nidal,"HaciaLaCumbre",Vector3(15,1.25,8),0,llegada,"Cumbre de la Tableta",true)
	acceso.cadena_requerida=CADENA
	acceso._actualizar()
	ciudad._paso(ascenso,"RegresoAlNidal",Vector3(-35,1.25,0),PI/2,regreso,"Nidal Herido",true)
	var entrada_cumbre: Marker3D=ciudad._entrada(cumbre,"EntradaDesdeAscenso",Vector3(-29,1.45,0),-PI/2)
	var vuelta: Marker3D=ciudad._entrada(ascenso,"RetornoDeLaMeseta",Vector3(29,15.1,0),PI/2)
	paso_cumbre=ciudad._paso(ascenso,"HaciaLaMeseta",Vector3(35,15.25,0),-PI/2,entrada_cumbre,"",false)
	paso_cumbre.permiso_de_acceso=_puede_cruzar_a_la_meseta
	paso_cumbre._actualizar()
	ciudad._paso(cumbre,"RegresoAlAscenso",Vector3(-35,1.25,0),PI/2,vuelta,"",false)
	viaje_ciudad=BoteDeViaje.new()
	viaje_ciudad.name="RetornoARiscabruna"
	viaje_ciudad.destino=ciudad.entradas_este[1]
	viaje_ciudad.efecto_de_travesia=&"paso_roca"
	var zona := Interactuable.new()
	zona.name="Interactuable"
	zona.disponible=false
	viaje_ciudad.add_child(zona)
	add_child(viaje_ciudad)
	madre=preload("res://fauna/modelos/serrabeak/serrabeak.tscn").instantiate()
	madre.name="Serrabeak"
	madre.position=Vector3(0,1.25,0)
	cumbre.add_child(madre)
	preload("res://mundo/edificios/interior_de_taberna.gd").colision(cumbre,"VolumenDeLaMadre",Vector3(0,2.5,0),Vector3(2.5,2.5,4))
	_colision_madre=cumbre.get_node("VolumenDeLaMadre")
	var encuentro: Interactuable=cumbre._interaccion(Vector3(-7,1.25,0),"Acercarse a Serrabeak")
	encuentro.name="EncuentroDeSerrabeak"
	encuentro.usado.connect(func(_quien: Jugador) -> void:encontrar_madre())
	ascenso.preparar_paso.connect(preparar_paso)
	cumbre.leer_tableta.connect(iniciar_vision)
	Encargos.cambiado.connect(func() -> void:actualizar.call_deferred())
	_iniciar.call_deferred()

func _iniciar() -> void:
	await get_tree().process_frame
	_listo=true
	actualizar()

func actualizar() -> void:
	if not _listo:return
	if vision_paso>=3:cumbre.luz_tableta.light_energy=3
	madre.visible=resolucion!="muerte"
	(_colision_madre.get_child(0) as CollisionShape3D).set_deferred("disabled",not resolucion.is_empty())
	cumbre.get_node("EncuentroDeSerrabeak").disponible=resolucion.is_empty()
	for i in ascenso.consultas.size():
		if finalizado and not ascenso.puentes[i].visible:
			# Un Acto 1 cerrado siempre deja instalados los pasos, incluso en guardados antiguos.
			ascenso.mostrar_paso(i,true)
		ascenso.consultas[i].disponible=not finalizado and not ascenso.puentes[i].visible
	paso_cumbre._actualizar()
	if not resolucion.is_empty():_premio_del_encuentro()
	if finalizado:
		jugador.llaves.recibir("estribos_del_risco")
		jugador.doble_salto=true
		_restaurar_jefe()

func _puede_cruzar_a_la_meseta() -> bool:
	return ascenso.puentes.all(func(puente: Node3D) -> bool: return puente.visible)

func _physics_process(_delta: float) -> void:
	if not _listo or Guardado._restaurando:return
	var en_ascenso: bool=ascenso.contiene(jugador.global_position)
	var en_cumbre: bool=cumbre.contiene(jugador.global_position)
	if not finalizado and (en_ascenso or en_cumbre) and Encargos.cadena_completa(CADENA):
		_colocar_jefe(en_cumbre)
		if en_ascenso and not bienvenida and not _ocupado and not Interfaz.ocupada():_dar_bienvenida.call_deferred()
	else:_restaurar_jefe()
	if _ocupado and Interfaz.combate.visible:
		var ciclo: EncuentroCiclico=Interfaz.combate.motor.encuentro
		if is_instance_valid(_cable_combate):_cable_combate.visible=ciclo!=null and ciclo.inmovilizado
		if ciclo!=null and ciclo.inmovilizaciones<_ultimo_mecanismo:_ultimo_mecanismo=ciclo.inmovilizaciones
		if ciclo!=null and ciclo.inmovilizaciones>_ultimo_mecanismo:
			_ultimo_mecanismo=ciclo.inmovilizaciones
			var cuerda: Node3D=cumbre.get_node("CuerdaDelMecanismo")
			cuerda.visible=true
			create_tween().tween_property(cuerda,"scale:z",.95,.2).from(.5)
	if vision_paso>0 and not finalizado and not _ocupado and not Interfaz.ocupada():iniciar_vision.call_deferred()

func _colocar_jefe(en_cumbre: bool) -> void:
	_guia_fuera=true
	_jefe.set_meta("guiando_cumbre",true)
	var p := Vector3(29,1.25,2) if vision_paso>0 else Vector3(-8,1.25,-5.8)
	if not en_cumbre:
		var ultimo := -28.0
		for i in ascenso.puentes.size():
			if ascenso.puentes[i].visible:ultimo=float(ascenso.RELIEVE.CORTES[i])+5
		p=Vector3(ultimo,ascenso.terreno.call("altura_del_camino",ultimo),-3)
	_jefe.global_position=(cumbre if en_cumbre else ascenso).to_global(p)
	var objetivo: Vector3=cumbre.to_global(Vector3(27.5,1.25,-3.7)) if vision_paso>0 else cumbre.to_global(Vector3(0,1.25,0)) if en_cumbre else jugador.global_position
	objetivo.y=_modelo_jefe.global_position.y
	if _modelo_jefe.global_position.distance_squared_to(objetivo)>.01:_modelo_jefe.look_at(objetivo)
	_jefe.get_node("Interactuable").disponible=false
	_jefe.get_node("Globo").visible=false

func _restaurar_jefe() -> void:
	if not _guia_fuera:return
	_guia_fuera=false
	_jefe.set_meta("guiando_cumbre",false)
	_modelo_jefe.transform=_doblamiento
	_jefe._actualizar()
	ciudad.get_node("Reconstruccion")._actualizar()

func _dar_bienvenida() -> void:
	if _ocupado or bienvenida:return
	_ocupado=true
	await Interfaz.dialogo.decir("Jefe de Riscabruna","Cumpliré mi promesa. Este era el camino antiguo: pedime ayuda junto a cada anclaje y aseguraré un paso. La Madre sigue herida; al llegar a la meseta, preparemos bien el mecanismo.")
	Interfaz.dialogo.cerrar()
	bienvenida=true
	_ocupado=false
	Guardado.solicitar_guardado()

func preparar_paso(indice: int) -> void:
	if finalizado or _ocupado or Interfaz.ocupada() or not Encargos.cadena_completa(CADENA) or ascenso.puentes[indice].visible:return
	if indice>0 and not ascenso.puentes[indice-1].visible:return
	_ocupado=true
	Interfaz.en_secuencia=true
	await Interfaz.dialogo.decir("Jefe de Riscabruna", LINEAS_DEL_ASCENSO[indice])
	Interfaz.dialogo.cerrar()
	var puente: Node3D=ascenso.puentes[indice]
	puente.visible=true
	var visual: Node3D=puente.get_child(0)
	visual.scale.x=.02
	await create_tween().tween_property(visual,"scale:x",1.0,tiempo_del_anclaje).finished
	ascenso.mostrar_paso(indice,true)
	actualizar()
	Interfaz.en_secuencia=false
	_ocupado=false
	Guardado.solicitar_guardado()

func encontrar_madre() -> void:
	if _ocupado or Interfaz.ocupada() or not resolucion.is_empty() or not Encargos.cadena_completa(CADENA):return
	_ocupado=true
	var opcion: int=await Interfaz.dialogo.preguntar("La Madre de las Cumbres","Serrabeak protege el nidal. El anclaje minero sigue clavado en su cuerpo. El guía accionará el mecanismo cada tres rondas: aprovechá el golpe certero. En la cuarta inmovilización podrás retirar el anclaje en lugar de atacar. La carga potente no se puede interrumpir, pero sí defender. ¿Estás preparado?",["Enfrentar a la Madre","Volver a prepararme"],1)
	Interfaz.dialogo.cerrar()
	if opcion!=0:
		_ocupado=false
		return
	while Interfaz.ocupada():await get_tree().process_frame
	Interfaz.en_secuencia=true
	_ultimo_mecanismo=0
	jugador.encarar(madre.global_position)
	Interfaz.combate.iniciar(jugador.modelo,madre,"Serrabeak · Madre de las Cumbres",FICHA.salud,FICHA.dano_fijo,0,0,FICHA,{"nivel":FICHA.nivel,"clave":"cumbre_serrabeak","repetible":false,"incluido_en_hito":true})
	var contexto: Node3D=Interfaz.combate.arena.crear_contexto()
	_guia_combate=_jefe.get_node("Modelo").duplicate() as Node3D
	contexto.add_child(_guia_combate)
	_guia_combate.position=cumbre.to_global(Vector3(-8,1.25,-5.8))
	_guia_combate.look_at(Interfaz.combate.arena.modelo_rival.global_position)
	_cable_combate=MeshInstance3D.new()
	var cable := BoxMesh.new()
	var origen := _guia_combate.position+Vector3.UP*1.5
	var fin: Vector3=Interfaz.combate.arena.modelo_rival.global_position+Vector3.UP*3
	cable.size=Vector3(.08,.08,origen.distance_to(fin))
	_cable_combate.mesh=cable
	var material := StandardMaterial3D.new()
	material.albedo_color=Color("d6c197")
	_cable_combate.material_override=material
	contexto.add_child(_cable_combate)
	_cable_combate.position=origen.lerp(fin,.5)
	_cable_combate.look_at(fin)
	_cable_combate.visible=false
	var motor: MotorDeCombate=Interfaz.combate.motor
	var gano: bool=await Interfaz.combate.terminado
	Interfaz.en_secuencia=false
	if gano:
		resolucion=motor.encuentro.resolucion
		_premio_del_encuentro()
		actualizar()
		Interfaz.mostrar_aviso_contextual("La meseta está libre","Acercate a la Tableta. El jefe caprino y el Bardo serán testigos.")
	else:jugador.teletransportar(cumbre.to_global(Vector3(-25,1.5,0)))
	cumbre.get_node("CuerdaDelMecanismo").visible=false
	_ocupado=false
	Guardado.solicitar_guardado()

func _premio_del_encuentro() -> void:
	jugador.llaves.recibir("lagrimas_cumbre" if resolucion=="piedad" else "recursos_serrabeak")
	if resolucion=="piedad":
		for pieza: MeshInstance3D in madre.find_children("*","MeshInstance3D",true,false):
			if str(pieza.name).contains("Anclaje") or str(pieza.name).contains("Argolla"):pieza.hide()
		madre.position=Vector3(5,1.25,-5)

func _testigo() -> void:
	if is_instance_valid(testigo):return
	testigo=mundo.get_node("Bardo/Modelo").duplicate() as Node3D
	testigo.name="BardoTestigo"
	cumbre.add_child(testigo)
	testigo.position=Vector3(24,1.25,2)
	testigo.look_at(cumbre.to_global(Vector3(27.5,1.25,-3.7)))

func _hablar(clave: String) -> void:
	for linea: Array in _guion[clave]:await Interfaz.dialogo.decir(str(linea[0]),str(linea[1]))

func _presentar_tableta() -> void:
	_raton_antes_de_tableta = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	pagina_tableta = VISION.new()
	pagina_tableta.resolucion = resolucion
	pagina_tableta.presencia_revelada.connect(_iluminar_tableta)
	Interfaz.add_child(pagina_tableta)
	await pagina_tableta.terminada
	_cerrar_pagina_tableta()

func _iluminar_tableta() -> void:
	create_tween().tween_property(cumbre.luz_tableta, "light_energy", 3.0, 1.15)

func _cerrar_pagina_tableta() -> void:
	if not is_instance_valid(pagina_tableta):
		return
	pagina_tableta.hide()
	pagina_tableta.queue_free()
	pagina_tableta = null
	Input.mouse_mode = _raton_antes_de_tableta

func iniciar_vision() -> void:
	if _ocupado or Interfaz.ocupada():return
	if finalizado:
		await Interfaz.dialogo.decir("Tableta","El llamado de Salbruma fue descubierto. Los Estribos del Risco permiten volver a esta cumbre. La Marca permanece en silencio. El llamado conduce más allá de Salbruma; podés seguir recorriendo estas tierras antes de partir.")
		Interfaz.dialogo.cerrar()
		return
	if resolucion.is_empty():
		await Interfaz.dialogo.decir("Jefe de Riscabruna","Primero debemos resolver el encuentro con la Madre. El anclaje que la hiere es obra de la mina.")
		Interfaz.dialogo.cerrar()
		return
	_ocupado=true
	Interfaz.en_secuencia=true
	_testigo()
	Interfaz.dialogo.manifestacion_publica=true
	_jefe.global_position=cumbre.to_global(Vector3(29,1.25,2))
	if vision_paso==0:vision_paso=1
	while vision_paso<7:
		Guardado.solicitar_guardado()
		match vision_paso:
			1, 2:
				await _presentar_tableta()
				vision_en_vinetas_completa = true
				# Un guardado anterior en el paso 2 vuelve a ver la página completa.
				vision_paso = 2
			3:
				var opcion: int=await Interfaz.dialogo.preguntar("Portavoz","La Voz se manifiesta ante los tres.",["Preguntar por el falso profeta","Escuchar el llamado"],1)
				preguntar_por_profeta=opcion==0
				if preguntar_por_profeta:await _hablar("profeta")
			4:
				if not vision_en_vinetas_completa:
					await _hablar("llamado")
			5:
				_modelo_jefe.rotation.x=-.35
				await _hablar("jefe")
				_modelo_jefe.transform=_doblamiento
			6:
				jugador.llaves.recibir("estribos_del_risco")
				jugador.doble_salto=true
				await _hablar("cierre")
		vision_paso+=1
		Guardado.solicitar_guardado()
	if Encargos.puede_aceptar(PIEDAD):Encargos.aceptar(PIEDAD)
	if Encargos.estado_de(PIEDAD)==Encargos.Estado.ACTIVO:Encargos.contar(PIEDAD.clave_de_conteo,&"tableta")
	if Encargos.estado_de(PIEDAD)==Encargos.Estado.CUMPLIDO:Encargos.entregar(PIEDAD)
	finalizado=true
	actualizar()
	Guardado.solicitar_guardado()
	var eleccion: int=await Interfaz.dialogo.preguntar("Acto 1 completado · Tierras de Salbruma","Descubriste el llamado del Portavoz. Recibiste los Estribos del Risco: ya podés impulsarte una segunda vez en el aire. La aventura continúa hacia la próxima región. Podés regresar a Riscabruna o seguir explorando Salbruma.",["Volver a Riscabruna","Seguir explorando la cumbre"],0)
	Interfaz.dialogo.cerrar()
	Interfaz.en_secuencia=false
	Interfaz.dialogo.manifestacion_publica=false
	if is_instance_valid(testigo):testigo.queue_free()
	_ocupado=false
	if eleccion==0:
		while Interfaz.ocupada():await get_tree().process_frame
		await viaje_ciudad._al_usar(jugador)
	Guardado.solicitar_guardado()

func a_diccionario() -> Dictionary:
	return {"resolucion":resolucion,"vision_paso":vision_paso,"vision_en_vinetas_completa":vision_en_vinetas_completa,"pregunta_profeta":preguntar_por_profeta,"finalizado":finalizado,"bienvenida":bienvenida}

func desde_diccionario(datos: Dictionary) -> void:
	resolucion=str(datos.get("resolucion",""))
	if resolucion not in ["","piedad","muerte"]:resolucion=""
	vision_paso=clampi(int(datos.get("vision_paso",0)),0,7) if not resolucion.is_empty() else 0
	vision_en_vinetas_completa = vision_paso >= 3 and datos.get("vision_en_vinetas_completa", false) == true
	preguntar_por_profeta=datos.get("pregunta_profeta",false)==true
	finalizado=datos.get("finalizado",false)==true and vision_paso==7
	bienvenida=datos.get("bienvenida",false)==true
	actualizar.call_deferred()

func _exit_tree() -> void:
	_cerrar_pagina_tableta()
	if _ocupado and is_instance_valid(Interfaz):
		Interfaz.en_secuencia=false
		Interfaz.dialogo.manifestacion_publica=false
		if Interfaz.dialogo.abierto:Interfaz.dialogo.cerrar()
