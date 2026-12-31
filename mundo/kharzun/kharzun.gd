extends Node3D
## Primer bloque del origen, construido solo en la copia aislada.
@export var ajustes: Resource = preload("res://mundo/kharzun/ajustes_kharzun.tres")
## Encuentro y textos editables; Antico todavía usa una figura provisional.
@export var ajustes_antico: Resource = preload("res://mundo/kharzun/ajustes_antico.tres")
## Acceso, cámara, figura, ficha y tiempos de la salvación, reemplazables desde el Inspector.
@export var ajustes_cueva: Resource=preload("res://mundo/kharzun/cueva/ajustes_cueva.tres")
@export var ajustes_cierre: Resource=preload("res://mundo/kharzun/cierre/ajustes.tres")
@export var ajustes_vida: Resource=preload("res://mundo/kharzun/vida/ajustes.tres")
## Modelos recibidos para los puestos existentes, sin reemplazar sus diálogos.
@export var modelo_veterano: PackedScene=preload("res://personajes/modelos/kharzun_recibidos/veterano.tscn")
@export var modelo_forjador: PackedScene=preload("res://personajes/modelos/kharzun_recibidos/forjador.tscn")
var vida_del_distrito: Node
var continuacion: Node
var cueva: Node
var salida_de_prueba: Node
var encuentro_antico: Node
const RECIBIDOS := preload("res://mundo/kharzun/recursos_recibidos.gd")
const CONSTRUCCION = preload("res://mundo/kharzun/construccion_kharzun.gd")
const PUESTO = preload("res://mundo/kharzun/puesto_kharzun.gd")
var jugador: Jugador
var estado: Node
var duelos: Array[Node3D] = []
var forjador: Node3D
var interior: Node3D
var habitacion: Node3D
var _sala_de_camara: Node3D
var segunda_vision: Control
var _segunda_intentada := false
var preparados := false
var guardando := false
var combatiendo := false
var conversando := false
var _interior_anterior := false
var _plano_minimapa: Dictionary
var _hud: PanelContainer
var _objetivo: Label
var _sedimento: CPUParticles3D
var ambiente_sumergido: Node3D
var ambiente_exterior: Environment
var ambiente_interior: Environment
var luz_filtrada: DirectionalLight3D

func _ready() -> void:
	# Reiniciar desde pausa también vuelve a la identidad antes de crear el origen.
	if Guardado.nombre_protagonista.is_empty():
		get_tree().change_scene_to_file.call_deferred("res://interfaz/menu_principal.tscn");return
	set_meta("nombre_escenario","Kharzun · Distrito de la prueba")
	set_meta("plano_rect",ajustes.recinto);set_meta("origen_plano",global_position)
	set_meta("pueblo_unificado",true);set_meta("color_plano",Color("9e825e"))
	var piezas := CONSTRUCCION.construir(self,ajustes_cueva);interior=piezas.interior
	habitacion=preload("res://mundo/kharzun/habitacion_del_protagonista.gd").construir(self,piezas.materiales)
	estado=preload("res://mundo/kharzun/estado_bloque.gd").new();estado.ajustes_antico=ajustes_antico;estado.name="ProgresoDelOrigen";add_child(estado)
	_ambientes()
	jugador=preload("res://jugador/jugador.tscn").instantiate()
	jugador.set_script(preload("res://mundo/kharzun/jugador_de_kharzun.gd"))
	jugador.nivel_de_prueba=1
	jugador.name="Jugador";jugador.position=ajustes.aparicion_habitacion;jugador.altura_minima=-150;jugador.puede_nadar=false;add_child(jugador)
	var mesa_recibida := RECIBIDOS.disponible("mesa_forjador")
	var posicion_forjador := Vector3(.42,-100,-2.03) if mesa_recibida else Vector3(2.43,-100,-3.68)
	forjador=_puesto("Forjador",posicion_forjador,"Hablar con el forjador")
	forjador.zona.position=Vector3(.32,0,.65) if mesa_recibida else Vector3(.37,0,1.68)
	forjador.usado.connect(_hablar_forjador)
	var banco: Node3D=interior.get_node("BancoDeForja")
	var yunque := interior.get_node_or_null("YunqueDeTrabajo") as Node3D
	var contacto := banco.position + Vector3(1.69,.73,-.52)
	if yunque != null:
		contacto = yunque.get_meta("contacto") + Vector3(.18,.06,-.02)
	CONSTRUCCION.bloque(interior,"PiezaEnRevision",contacto-Vector3.UP*.05,Vector3(.30,.06,.14),CONSTRUCCION.material(Color("7d776c")),false)
	var apoyo := Marker3D.new()
	apoyo.name = "PiezaDelForjador"
	apoyo.position = contacto
	interior.add_child(apoyo)
	if yunque != null and RECIBIDOS.disponible("martillo"):
		forjador.figura.preparar_martillo_del_oficio(banco)
	forjador.punto_de_trabajo=apoyo
	forjador.mirar_hacia(apoyo.global_position)
	for i in 3:
		var p: Vector3=[Vector3(-4,0,13),Vector3(13,0,13),Vector3(64,0,18)][i]
		var puesto:=_puesto(["Primer aspirante","Segundo aspirante","Veterano del coliseo"][i],p,"Iniciar prueba")
		if i==2:puesto.usado.connect(_usar_veterano)
		else:puesto.usado.connect(_iniciar_duelo.bind(i))
		duelos.append(puesto)
		puesto.figura.set_meta("encuadre_combate",{"centro":Vector3(64,.05,18)})
		if i==2:puesto.mirar_hacia(Vector3(46,0,18))
	if RECIBIDOS.disponible("guardia"):
		for lado: float in [-1.0,1.0]:
			var posicion: Vector3 = piezas.coliseo.position+Vector3(-21.5,0,lado*4.35)
			var centinela := _puesto("Guardia del coliseo",posicion,"")
			centinela.name = "GuardiaDelColiseoNorte" if lado<0 else "GuardiaDelColiseoSur"
			centinela.habilitar(false)
			centinela.rotulo.text = ""
			centinela.mirar_hacia(posicion+Vector3.LEFT)
	_crear_viaje(Vector3(-45,0,39),Vector3(0,-99.95,-.5),"Entrar en la forja")
	_crear_viaje(Vector3(0,-100,4.5),Vector3(-45,.05,42),"Salir a Kharzun")
	_crear_viaje(Vector3(0,-50,4.5),ajustes.salida_habitacion,"Salir de la habitación")
	_crear_viaje(Vector3(-72,0,12.6),ajustes.aparicion_habitacion,"Entrar en tu habitación")
	_crear_sedimento()
	ambiente_sumergido=preload("res://mundo/kharzun/ambiente_sumergido.gd").new()
	ambiente_sumergido.ajustes=ajustes
	ambiente_sumergido.acceso_cueva=ajustes_cueva.acceso_ciudad
	add_child(ambiente_sumergido)
	_crear_encuentro_antico()
	salida_de_prueba=preload("res://mundo/kharzun/salida_de_prueba.gd").new();salida_de_prueba.name="SalidaDePrueba";salida_de_prueba.ciudad=self;add_child(salida_de_prueba)
	_crear_cueva()
	_crear_continuacion()
	_crear_vida()
	_crear_hud();estado.cambiado.connect(_actualizar)
	Interfaz.establecer_en_menu_principal(false);Interfaz.establecer_mapa_disponible(false)
	Interfaz.establecer_ubicacion("Kharzun","")
	_plano_minimapa=JSON.parse_string(FileAccess.get_file_as_string("res://arte_diseno/kharzun/planos_y_vinetas_v2/plano_urbano_v2.json"))
	Interfaz.brujula.proveedor_local=datos_minimapa
	jugador.camara.inclinacion_maxima=ajustes.mirada_hacia_superficie
	jugador.camara.distancia=ajustes.distancia_camara_exterior;jugador.camara._fov_de_exploracion=ajustes.apertura_camara_exterior;jugador.camara.brazo.rotation.x=deg_to_rad(ajustes.inclinacion_camara_exterior)
	_actualizar();preparados=true
	_registrar_ambientes.call_deferred()

func _crear_vida() -> void:
	if not ajustes_vida.habilitada:return
	estado.requiere_preparacion=true
	vida_del_distrito=preload("res://mundo/kharzun/vida/distrito.gd").new();vida_del_distrito.name="VidaDelDistrito";vida_del_distrito.ciudad=self;vida_del_distrito.ajustes=ajustes_vida;add_child(vida_del_distrito)
func _crear_continuacion() -> void:
	continuacion=preload("res://mundo/kharzun/cierre/controlador.gd").new();continuacion.name="RelatoFinalDelOrigen";continuacion.ciudad=self;continuacion.ajustes=ajustes_cierre;add_child(continuacion)
func _usar_veterano(actor: Jugador) -> void:
	if is_instance_valid(continuacion) and continuacion.requiere_intervencion():continuacion.comenzar();return
	if is_instance_valid(vida_del_distrito) and vida_del_distrito.usar_veterano():return
	_iniciar_duelo(actor,2)

func _crear_cueva() -> void:
	cueva=preload("res://mundo/kharzun/cueva/encuentro_cueva.gd").new();cueva.name="EncuentroEnLaCueva";cueva.ciudad=self;cueva.ajustes=ajustes_cueva;add_child(cueva)

func _crear_encuentro_antico() -> void:
	encuentro_antico=preload("res://mundo/kharzun/encuentro_antico.gd").new()
	encuentro_antico.name="EncuentroConAntico";encuentro_antico.ciudad=self;add_child(encuentro_antico)

func _puesto(titulo: String,p: Vector3,accion: String) -> Node3D:
	var npc:=PUESTO.new();npc.name=titulo.validate_node_name();npc.titulo=titulo;npc.position=p;npc.accion=accion
	match titulo:
		"Forjador":npc.modelo=modelo_forjador
		"Veterano del coliseo":npc.modelo=modelo_veterano
		"Vecino de la posada":npc.modelo=_figura_recibida("vecino", "res://personajes/modelos/klaimyr/masculino_alternativo.tscn")
		"Trabajador del taller":npc.modelo=_figura_recibida("ayudante", "res://personajes/modelos/klaimyr/masculino_principal.tscn")
		"Guardia del distrito","Guardia del coliseo":npc.modelo=_figura_recibida("guardia", "res://personajes/modelos/klaimyr/variantes_jugables/bandido_robusto_espada.tscn")
		"Primer aspirante":npc.modelo=_figura_recibida("aspirante_1", "res://personajes/modelos/klaimyr/variantes_jugables/bandido_ocre_espada.tscn")
		"Segundo aspirante":npc.modelo=_figura_recibida("aspirante_2", "res://personajes/modelos/klaimyr/variantes_jugables/bandido_naranja_tridente.tscn")
		"Posadera":npc.modelo=_figura_recibida("posadera", "res://personajes/modelos/klaimyr/masculino_alternativo.tscn")
	add_child(npc);return npc

func _figura_recibida(id: String, alternativa: String) -> PackedScene:
	var ruta := "res://personajes/modelos/kharzun_recibidos/" + id + ".tscn"
	return load(ruta if RECIBIDOS.disponible(id) else alternativa) as PackedScene

func _ambiente(color: Color,densidad: float) -> Environment:
	var e:=Environment.new();e.background_mode=Environment.BG_COLOR;e.background_color=color*.42
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;e.ambient_light_color=Color("c8ad80");e.ambient_light_energy=ajustes.luz_ambiente
	e.fog_enabled=true;e.fog_light_color=color;e.fog_density=densidad;e.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	return e
func _ambientes() -> void:
	ambiente_exterior=_ambiente(ajustes.color_agua,ajustes.densidad_agua)
	ambiente_interior=_ambiente(Color("59462e"),.001)
	var mundo:=WorldEnvironment.new();mundo.name="AguaParda";mundo.environment=ambiente_exterior;add_child(mundo)
	luz_filtrada=DirectionalLight3D.new();luz_filtrada.name="LuzFiltrada";luz_filtrada.rotation_degrees=Vector3(-48,-35,0);luz_filtrada.light_color=Color("ecd6ae");luz_filtrada.light_energy=ajustes.luz_filtrada;luz_filtrada.shadow_enabled=true;add_child(luz_filtrada)
func _registrar_ambientes() -> void:
	preload("res://mundo/perfil_visual_regional.gd").registrar(self,contiene,ambiente_exterior,240.0)
	preload("res://mundo/perfil_visual_regional.gd").registrar(interior,en_camara_seca,ambiente_interior,35.0)
	if is_instance_valid(cueva):cueva._registrar_ambiente()
	# El interior se usa solo para diálogo/forja; no alberga combates.
	interior.set_meta("nombre_escenario","Kharzun · Cámara seca de la forja")
	habitacion.set_meta("nombre_escenario","Kharzun · Habitación")
	preload("res://mundo/perfil_visual_regional.gd").registrar(habitacion,en_habitacion,ambiente_exterior,35.0)
func contiene(p: Vector3) -> bool:return en_habitacion(p) or (p.y>-30 and ajustes.recinto.has_point(Vector2(p.x,p.z)))
func en_habitacion(p: Vector3) -> bool:return p.y>-55 and p.y<-40 and absf(p.x)<8 and absf(p.z)<7
func en_camara_seca(p: Vector3) -> bool:return p.y>-110 and p.y<-90 and absf(p.x)<10 and absf(p.z)<9
func en_cueva(p: Vector3) -> bool:return is_instance_valid(cueva) and cueva.recinto.contiene(p)
func _process(delta: float) -> void:
	if not preparados:return
	var seco:=en_camara_seca(jugador.global_position)
	var dentro_habitacion:=en_habitacion(jugador.global_position)
	var dentro_cueva:=en_cueva(jugador.global_position)
	var sala: Node3D=cueva.recinto if dentro_cueva else habitacion if dentro_habitacion else interior if seco else null
	if sala!=_sala_de_camara:
		luz_filtrada.visible=not dentro_cueva
		if is_instance_valid(_sala_de_camara):jugador.camara.salir_de_edificio(_sala_de_camara)
		_sala_de_camara=sala;_interior_anterior=seco
		if sala!=null:
			jugador.camara.entrar_en_edificio(sala,cueva.ajustes.distancia_camara if dentro_cueva else ajustes.distancia_camara_interior,cueva.ajustes.inclinacion_camara if dentro_cueva else ajustes.inclinacion_camara_interior)
			jugador.camara.brazo.collision_mask=129;jugador.camara._fov_de_exploracion=ajustes.apertura_camara_interior
		else:jugador.camara._fov_de_exploracion=ajustes.apertura_camara_exterior
		_actualizar()
	if (sala!=null and jugador.camara.brazo.get_hit_length()<3.5) or (sala==null and not combatiendo and jugador.camara.brazo.get_hit_length()<minf(ajustes.espacio_minimo_camara_exterior,jugador.camara.distancia*.8)):_recuperar_espacio_de_camara(delta)
	ambiente_sumergido.actualizar(jugador.position,not seco and not dentro_habitacion and not dentro_cueva)
	_sedimento.emitting=not seco and not dentro_habitacion and not dentro_cueva
	_sedimento.position=jugador.position+Vector3.UP*4
	_hud.visible=not Interfaz.ocupada()
	var interlocutor := Interfaz.dialogo._nombre.text if Interfaz.dialogo.abierto else ""
	if jugador.modelo.has_method("gesto_de_escucha"):
		jugador.modelo.gesto_de_escucha(not combatiendo and interlocutor in ["Veterano de Guerra","Forjador"])
	# El objetivo del origen acompaña la brújula local; no muestra encargos de Salbruma.
	Interfaz.get_node("Seguimiento").hide()

	if estado.origen.paso=="segunda_vision" and (not is_instance_valid(vida_del_distrito) or vida_del_distrito.permite_vision()) and not _segunda_intentada and not combatiendo and not Interfaz.ocupada():_abrir_segunda_vision.call_deferred()

## Busca espacio real a los costados: el centro puede estar ocupado por el banco.
func _recuperar_espacio_de_camara(delta: float) -> void:
	var camara: Node3D=jugador.camara
	var mejor_giro:=camara.rotation.y
	var mejor_valor:=-INF
	var inclinacion: float=camara.brazo.rotation.x
	var espacio:=get_world_3d().direct_space_state
	var alcance: float=ajustes.distancia_camara_interior if is_instance_valid(_sala_de_camara) else ajustes.distancia_camara_exterior
	for i in 16:
		var giro:=TAU*i/16
		var direccion:=Vector3(sin(giro)*cos(inclinacion),-sin(inclinacion),cos(giro)*cos(inclinacion))
		var costado:=Vector3(cos(giro),0,-sin(giro))*.25
		var libre: float=alcance
		for desplazamiento: Vector3 in [Vector3.ZERO,costado,-costado]:
			var desde:=camara.global_position+desplazamiento
			var consulta:=PhysicsRayQueryParameters3D.create(desde,desde+direccion*alcance,129)
			var choque:=espacio.intersect_ray(consulta)
			if not choque.is_empty():libre=minf(libre,desde.distance_to(choque.position))
		var valor:=libre-absf(angle_difference(camara.rotation.y,giro))*.12
		if valor>mejor_valor:mejor_valor=valor;mejor_giro=giro
	camara.rotation.y=lerp_angle(camara.rotation.y,mejor_giro,1-exp(-5*delta))

func _crear_viaje(posicion: Vector3,llegada: Vector3,accion: String) -> void:
	var entrada:=Marker3D.new();entrada.position=llegada;add_child(entrada)
	var viaje: BoteDeViaje
	if accion=="Salir de la habitación":
		viaje=preload("res://mundo/kharzun/salida_de_habitacion.gd").new();viaje.set("ciudad",self)
	else:viaje=BoteDeViaje.new()
	viaje.name=accion.validate_node_name();viaje.position=posicion;viaje.destino=entrada;viaje.accion=accion;viaje.efecto_de_travesia=&""
	var zona:=Interactuable.new();zona.name="Interactuable";var forma:=CollisionShape3D.new();var esfera:=SphereShape3D.new();esfera.radius=1.25;forma.shape=esfera;forma.position.y=.8;zona.add_child(forma);viaje.add_child(zona);add_child(viaje)

func _crear_hud() -> void:
	var capa:=CanvasLayer.new();capa.name="ObjetivoDelOrigen";add_child(capa)
	_hud=PanelContainer.new();_hud.position=Vector2(24,24);_hud.custom_minimum_size=Vector2(330,0)
	var estilo:=StyleBoxFlat.new();estilo.bg_color=Color(.11,.085,.05,.8);estilo.set_content_margin_all(12);_hud.add_theme_stylebox_override("panel",estilo);capa.add_child(_hud)
	_objetivo=Label.new();_objetivo.custom_minimum_size.x=330;_objetivo.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;_objetivo.add_theme_font_override("font",preload("res://interfaz/fuentes/cormorant_garamond.ttf"));_objetivo.add_theme_font_size_override("font_size",22);_hud.add_child(_objetivo)
func _actualizar() -> void:
	if not is_instance_valid(_objetivo):return
	var materiales:=int(estado.origen.hitos.has("duelo_0"))+int(estado.origen.hitos.has("duelo_1"))
	var titulo: String="Kharzun · "+ajustes_antico.titulo_encargo if estado.origen.paso in ["mision_antico","cueva"] else "Kharzun · Prueba de ingreso"
	if estado.origen.paso=="posada":titulo="Kharzun · Posada"
	elif estado.origen.paso=="salvacion":titulo="Kharzun · La Marca"
	_objetivo.text=titulo+"\n"+(vida_del_distrito.objetivo() if is_instance_valid(vida_del_distrito) else estado.objetivo())
	if not is_instance_valid(vida_del_distrito) and en_habitacion(jugador.global_position) and estado.origen.paso=="armamento" and not estado.origen.hitos.has("encargo_forja"):_objetivo.text="Kharzun · Tu habitación\nSalí de tu habitación y buscá al forjador."
	if estado.origen.paso=="armamento" and estado.origen.hitos.has("encargo_forja"):_objetivo.text+="\nMateriales de práctica: %d / 2"%materiales
	actualizar_puestos()

func actualizar_puestos() -> void:
	for i in duelos.size():
		duelos[i].habilitar(estado.puede_duelo(i))
		duelos[i].indicar_dialogo(&"prueba")
	if is_instance_valid(forjador):
		var destino: String=estado.destino_actual()
		forjador.indicar_dialogo(StringName(destino) if destino in ["forjador","forjar"] else &"")
	if duelos.size()<3:return
	duelos[2].visible=estado.origen.hitos.has("duelo_1")
	if estado.origen.paso=="segunda_vision":duelos[2].zona.accion="Continuar la visión";duelos[2].habilitar(true)
	if is_instance_valid(continuacion):continuacion.colocar_veterano()

## Una fase se confirma solo después de escribir el punto completo; el fallo restaura el anterior.
func confirmar_accion(accion: String) -> bool:
	if guardando:return false
	var antes: Dictionary=estado.a_diccionario()
	var progreso: Variant=jugador.get("progreso")
	var experiencia_anterior: Dictionary=progreso.a_diccionario() if progreso!=null else {}
	if not estado.aplicar(accion):return false
	if is_instance_valid(vida_del_distrito):preload("res://mundo/kharzun/vida/experiencia.gd").aplicar(jugador,accion,ajustes_vida)
	guardando=true
	var ok:=Guardado.guardar()
	guardando=false
	if not ok:
		if progreso!=null:progreso.restaurar(experiencia_anterior,int(experiencia_anterior.get("nivel",1)))
		estado.desde_diccionario(antes);Interfaz.mostrar_aviso_contextual("No se pudo guardar","El objetivo sigue pendiente. Podés volver a intentar.");return false
	estado.cambiado.emit();return true

func _hablar_forjador(_actor: Jugador) -> void:
	if is_instance_valid(vida_del_distrito):vida_del_distrito.hablar_forjador();return
	if conversando or combatiendo:return
	conversando=true
	if forjador.atender_dialogo():Guardado.guardar()
	var arma: String=jugador.estilo_de_pelea.nombre_de_arma(jugador.estilo_de_pelea.arma)
	if not estado.origen.hitos.has("encargo_forja"):
		await Interfaz.dialogo.decir("Forjador",ajustes.saludo_forjador%arma)
		Interfaz.dialogo.cerrar();confirmar_accion("encargo_forja")
	elif estado.origen.paso=="armamento" and estado.origen.hitos.has_all(["duelo_0","duelo_1"]):
		await Interfaz.dialogo.decir("Forjador",ajustes.antes_de_forjar%arma)
		Interfaz.dialogo.cerrar()
		if confirmar_accion("forjar"):
			await Interfaz.dialogo.decir("Forjador",ajustes.arma_terminada%arma);Interfaz.dialogo.cerrar()
	else:
		await Interfaz.dialogo.decir("Forjador",estado.objetivo());Interfaz.dialogo.cerrar()
	conversando=false

func _iniciar_duelo(actor: Jugador,indice: int) -> void:
	if indice==2 and estado.origen.paso=="segunda_vision":_abrir_segunda_vision();return
	if combatiendo or conversando or not estado.puede_duelo(indice):return
	conversando=true
	var primera_charla: bool=duelos[indice].atender_dialogo()
	if primera_charla:Guardado.guardar()
	if indice==0 and primera_charla and is_instance_valid(vida_del_distrito):
		await Interfaz.dialogo.decir(duelos[indice].titulo,"La Iniciativa marca quién mueve primero. Atacar o Defender ocupa tu acción. Si quieres medir el riesgo, posa el cursor sobre el ataque para ver tu probabilidad de acertar.")
	var texto: String=ajustes.aviso_coliseo if indice==2 else ajustes.aviso_duelo
	if is_instance_valid(vida_del_distrito) and indice<2:texto+="\n"+(["Observa cuándo prepara su ataque y decide cómo responder. Puedes defender sin esperar a tener habilidades nuevas.","Ataca cuando tengas una oportunidad y mantén un ritmo seguro; no necesitas apresurarte."][indice])
	var aceptar: int=await Interfaz.dialogo.preguntar(duelos[indice].titulo,texto,["Comenzar la prueba","Todavía no"],1)
	Interfaz.dialogo.cerrar();conversando=false
	if aceptar!=0 or not is_inside_tree():return
	await get_tree().create_timer(.22).timeout
	if not is_inside_tree():return
	abrir_duelo(indice)

func abrir_duelo(indice: int) -> bool:
	if combatiendo or not estado.puede_duelo(indice) or Interfaz.combate.visible:return false
	combatiendo=true
	jugador.nadando=false;jugador.modelo.nadando=false;jugador.regresando_al_apoyo=false;jugador.velocity=Vector3.ZERO
	# Práctica sin daño persistente: cada prueba comienza con la vida completa.
	jugador.pv_actuales=jugador.salud_maxima()
	var ficha: FichaRival=[ajustes.aspirante_1,ajustes.aspirante_2,ajustes.veterano][indice]
	jugador.encarar(duelos[indice].global_position);jugador.camara.encuadrar_combate(duelos[indice])
	Interfaz.combate.terminado.connect(_cerrar_duelo.bind(indice),CONNECT_ONE_SHOT)
	Interfaz.combate.iniciar(jugador.modelo,duelos[indice].figura,ficha.nombre,ficha.salud,1,ManiobrasDeCombate.Estilo.USCITA,0,ficha,{"nivel":ficha.nivel,"repetible":false,"incluido_en_hito":true,"clave":"kharzun:"+str(indice)})
	# La arena comparte el motor actual; en estas pruebas la copia del compañero se retira.
	var arena: ArenaDeCombate=Interfaz.combate.arena
	if indice < 2 and arena.modelo_rival.has_method("poner_guardia"):arena.modelo_rival.poner_guardia(true)
	if is_instance_valid(arena.companero_domador):arena.companero_domador.queue_free();arena.companero_domador=null
	return true
func _cerrar_duelo(victoria: bool,indice: int) -> void:
	combatiendo=false;jugador.camara.restaurar_exploracion();jugador.pv_actuales=jugador.salud_maxima()
	if victoria:
		if confirmar_accion("coliseo" if indice==2 else "duelo_"+str(indice)):
			Interfaz.mostrar_aviso_contextual("Prueba superada" if indice==2 else "Duelo superado",estado.objetivo())
	else:_actualizar()
func _abrir_segunda_vision() -> void:
	if is_instance_valid(segunda_vision) or estado.origen.paso!="segunda_vision" or Interfaz.ocupada():return
	_segunda_intentada=true;Interfaz.en_secuencia=true
	var capa:=CanvasLayer.new();capa.name="VisionDeLaVoz";capa.layer=120;add_child(capa)
	segunda_vision=preload("res://interfaz/narrativa/segunda_vision.gd").new()
	segunda_vision.confirmar_cierre=func() -> bool:return confirmar_accion("segunda_vision")
	segunda_vision.terminada.connect(func(_completa: bool) -> void:
		segunda_vision=null;capa.queue_free();Interfaz.en_secuencia=false;_actualizar())
	capa.add_child(segunda_vision)

func datos_minimapa() -> Dictionary:
	var p: Vector3=jugador.global_position
	if en_cueva(p):return cueva.recinto.datos_minimapa(p,jugador.modelo.global_rotation.y,estado.origen.paso)
	var habitacion_actual:=en_habitacion(p);var forja_actual:=en_camara_seca(p)
	var objetivo:=preload("res://mundo/kharzun/guia_del_origen.gd").destino(estado,p,habitacion_actual,forja_actual,ajustes_antico.posicion,ajustes_cueva.acceso_ciudad,forjador.zona.global_position)
	if is_instance_valid(vida_del_distrito):
		var cotidiano: Dictionary=vida_del_distrito.destino()
		if not cotidiano.is_empty():objetivo=cotidiano
	var calles: Array=[];var edificios: Array[Rect2]=[]
	if not habitacion_actual and not forja_actual:
		for via: Dictionary in _plano_minimapa.avenidas+_plano_minimapa.calles_secundarias:
			var puntos: Array[Vector2]=[]
			for punto: Array in via.puntos:puntos.append(Vector2(punto[0],punto[1]))
			calles.append(puntos)
		for r: Array in _plano_minimapa.reservas_urbanas:edificios.append(Rect2(r[0],r[1],r[2],r[3]))
		edificios.append_array([Rect2(-82,-5,20,16),Rect2(-55,22,20,16)])
		calles.append([Vector2(36,44),Vector2(36,18),Vector2(64,18)])
	else:edificios.append(Rect2(-7,-6,14,12))
	return {"origen":Vector2(p.x,p.z),"radio":10.0 if habitacion_actual or forja_actual else 65.0,"objetivo":objetivo,"calles":calles,"edificios":edificios,"circulos":[] if habitacion_actual or forja_actual else [{"centro":Vector2(64,18),"radio":18.0}],"giro":jugador.modelo.global_rotation.y}

func _exit_tree() -> void:
	if is_instance_valid(Interfaz) and Interfaz.brujula.proveedor_local==datos_minimapa:Interfaz.brujula.proveedor_local=Callable()
	if is_instance_valid(segunda_vision):Interfaz.en_secuencia=false
	if is_instance_valid(Interfaz):Interfaz.establecer_mapa_disponible(true)

func _crear_sedimento() -> void:
	_sedimento=CPUParticles3D.new();_sedimento.name="SedimentoSuspendido";_sedimento.amount=48;_sedimento.lifetime=18;_sedimento.preprocess=3
	_sedimento.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX;_sedimento.emission_box_extents=Vector3(14,7,14);_sedimento.gravity=Vector3.ZERO;_sedimento.direction=Vector3(.15,.8,.1);_sedimento.initial_velocity_min=.04;_sedimento.initial_velocity_max=.12
	var esfera:=SphereMesh.new();esfera.radius=.018;esfera.height=.036;esfera.radial_segments=6;esfera.rings=3
	var material:=StandardMaterial3D.new();material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;material.albedo_color=Color(.68,.56,.36,.17);esfera.material=material;_sedimento.mesh=esfera;add_child(_sedimento)
