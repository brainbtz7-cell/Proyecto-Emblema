extends Node
const PLANO_DE_SALVACION := preload("res://mundo/kharzun/cueva/plano_salvacion.gd")
## Conecta recinto, combate común y checkpoint de salvación; no implementa denuncia o huida.
var ciudad: Node3D
var ajustes: Resource=preload("res://mundo/kharzun/cueva/ajustes_cueva.gd").new()
var recinto: Node3D
var rival: Node3D
var figura: Node3D
var zona: Interactuable
var acceso: BoteDeViaje
var retorno: BoteDeViaje
var viaje_narrado: Node
var ocupado:=false
var _combate_activo:=false
var _recuperacion_intentada:=false
var _capa: CanvasLayer
var _negro: ColorRect
var _lector_salvacion: Control
var _plano_salvacion: Node3D
var _raton_previo := Input.MOUSE_MODE_CAPTURED
var _transicion: Tween
func _ready() -> void:
	recinto=preload("res://mundo/kharzun/cueva/recinto.gd").new();recinto.ajustes=ajustes;ciudad.add_child(recinto)
	_crear_fachada()
	acceso=_viaje(ciudad,ajustes.acceso_ciudad,recinto.to_global(ajustes.llegada),"Entrar en la cueva prohibida")
	acceso.permiso_de_acceso=func()->bool:return ciudad.estado.origen.paso=="cueva" and ciudad.estado.origen.hitos.has("encargo_antico")
	retorno=_viaje(recinto,Vector3(-28,0,14),ajustes.retorno_ciudad,"Volver a Kharzun")
	retorno.permiso_de_acceso=func()->bool:return ciudad.estado.origen.paso=="cueva" and not ciudad.estado.origen.hitos.has("viaje_cueva") and not ocupado
	viaje_narrado=preload("res://mundo/kharzun/vida/viaje.gd").new();viaje_narrado.name="ViajeNarrado";viaje_narrado.ciudad=ciudad;viaje_narrado.encuentro=self;add_child(viaje_narrado)
	rival=Node3D.new();rival.name="ElMarcado";rival.position=ajustes.puesto_rival;rival.add_to_group("personajes_con_nombre");recinto.add_child(rival)
	figura=ajustes.modelo_marcado.instantiate() if ajustes.modelo_marcado!=null else preload("res://mundo/kharzun/cueva/figura_provisional.gd").new()
	figura.name="Modelo";rival.add_child(figura);figura.look_at(recinto.to_global(Vector3(16,0,9)))
	figura.set_meta("encuadre_combate",{"centro":recinto.to_global(ajustes.centro_combate),"camara":ajustes.camara_combate,"mira":ajustes.mira_combate})
	zona=_zona(rival,"Acercarse a la presencia",2.0);zona.usado.connect(_encontrar)
	ciudad.estado.cambiado.connect(_actualizar);_actualizar()
func _registrar_ambiente() -> void:
	var ambiente:=Environment.new();ambiente.background_mode=Environment.BG_COLOR;ambiente.background_color=Color("0a0807")
	ambiente.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;ambiente.ambient_light_color=Color("a59a89");ambiente.ambient_light_energy=ajustes.luz_ambiente
	if ajustes.muestra_blender:
		ambiente.ambient_light_color=Color("b6af9d");ambiente.ambient_light_energy=.45;ambiente.ssao_enabled=false # Evita oscurecimiento total de superficies en la RX 580.
	ambiente.fog_enabled=true;ambiente.fog_light_color=ajustes.color_agua;ambiente.fog_density=.017;ambiente.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	recinto.set_meta("ambiente",ambiente)
	preload("res://mundo/perfil_visual_regional.gd").registrar(recinto,recinto.contiene,ambiente,85.0)
func _zona(padre: Node3D,texto: String,radio: float) -> Interactuable:
	var interactuable:=Interactuable.new();interactuable.name="Interactuable";interactuable.accion=texto
	var forma:=CollisionShape3D.new();var esfera:=SphereShape3D.new();esfera.radius=radio;forma.shape=esfera;forma.position.y=1;interactuable.add_child(forma);padre.add_child(interactuable);return interactuable
func _viaje(padre: Node3D,p: Vector3,destino: Vector3,texto: String) -> BoteDeViaje:
	var llegada:=Marker3D.new();ciudad.add_child(llegada);llegada.global_position=destino
	var viaje:=BoteDeViaje.new();viaje.name=texto.validate_node_name();viaje.position=p;viaje.destino=llegada;viaje.accion=texto;viaje.efecto_de_travesia=&""
	_zona(viaje,texto,1.5);padre.add_child(viaje);return viaje
func _crear_fachada() -> void:
	var boca:=Node3D.new();boca.name="AccesoCuevaProhibida";boca.position=ajustes.acceso_ciudad;ciudad.add_child(boca)
	var obra:=preload("res://mundo/kharzun/construccion_kharzun.gd")
	var negro:=StandardMaterial3D.new()
	negro.albedo_color=Color("0b0907")
	negro.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var rotulo:=Vector3(0,5.5,0)
	if ajustes.modulos_recibidos!=null and ajustes.modulos_recibidos.habilitados:
		preload("res://mundo/kharzun/cueva/acceso_de_roca.gd").instalar(boca,ajustes)
		rotulo=Vector3(0,6.4,0)
	else:
		var piedra: Material=recinto._material(Color("68543d"))
		for lado in [-1.0,1.0]:
			var roca:=MeshInstance3D.new();var m:=SphereMesh.new();m.radius=1;m.height=2;m.radial_segments=9;m.rings=5;roca.mesh=m;roca.material_override=piedra;roca.position=Vector3(lado*2.5,1.7,-.4);roca.scale=Vector3(1.35,2.0,1.4);boca.add_child(roca)
		obra.bloque(boca,"CoronaRocosa",Vector3(0,4.3,-.6),Vector3(7,1.5,2.6),piedra,false)
		obra.bloque(boca,"OscuridadInterior",Vector3(0,1.85,-1),Vector3(3.5,3.7,.08),negro,false)
	obra.rotulo(boca,"Cueva prohibida",rotulo)
func _actualizar() -> void:
	var pendiente: bool=ciudad.estado.origen.paso=="cueva"
	rival.visible=pendiente;zona.disponible=pendiente and not ocupado
	acceso._actualizar();retorno._actualizar()
func _process(_delta: float) -> void:
	if ciudad.estado.origen.paso=="salvacion" and not ocupado and not _recuperacion_intentada and not Interfaz.ocupada():
		_recuperacion_intentada=true;_salvar.call_deferred()
func _encontrar(actor: Jugador) -> void:
	if ocupado or ciudad.combatiendo or Interfaz.ocupada() or ciudad.estado.origen.paso!="cueva":return
	ocupado=true
	ciudad.conversando=true
	var anterior:=recinto.get_viewport().get_camera_3d()
	var hacia_actor:=Vector3(actor.global_position.x,figura.global_position.y,actor.global_position.z)
	if figura.global_position.distance_squared_to(hacia_actor)>.02:figura.look_at(hacia_actor)
	actor.encarar(rival.global_position)
	var plano:=_plano_del_marcado()
	var foco:=OmniLight3D.new()
	foco.name="BrasaBajoElPeto"
	foco.light_color=Color("f39f61")
	foco.omni_range=.76
	foco.light_specular=.24
	foco.light_energy=0
	figura.add_child(foco)
	foco.position=ajustes.posicion_luz_marca_dialogo
	var lineas: Array=JSON.parse_string(FileAccess.get_file_as_string("res://mundo/kharzun/vida/dialogos_marcado.json"))
	for i in lineas.size():
		if i==2:
			var pulso:=create_tween().set_trans(Tween.TRANS_SINE)
			pulso.tween_property(foco,"light_energy",ajustes.luz_marca_dialogo,.38)
			pulso.tween_property(foco,"light_energy",ajustes.luz_marca_dialogo*.32,.85)
		var fila: Dictionary=lineas[i]
		await Interfaz.dialogo.decir(str(fila.habla).replace("{nombre}",Guardado.nombre_protagonista),fila.texto)
	if is_instance_valid(anterior):anterior.make_current()
	if is_instance_valid(plano):plano.queue_free()
	foco.queue_free()
	Interfaz.dialogo.cerrar();ciudad.conversando=false;ocupado=false
	await get_tree().create_timer(.22).timeout
	if is_inside_tree():abrir_encuentro(actor)

func _plano_del_marcado() -> Camera3D:
	var mira: Vector3=figura.to_global(ajustes.mira_dialogo_marcado)
	var espacio: PhysicsDirectSpaceState3D=rival.get_world_3d().direct_space_state
	for lado: float in [1.0,-1.0]:
		var posicion: Vector3=figura.to_global(ajustes.camara_dialogo_marcado*Vector3(lado,1,1))
		var rayo:=PhysicsRayQueryParameters3D.create(mira,posicion,129)
		if not espacio.intersect_ray(rayo).is_empty():continue
		var camara:=Camera3D.new()
		camara.name="PlanoDelMarcado"
		camara.fov=42.0
		camara.environment=recinto.get_meta("ambiente",null) as Environment
		camara.far=85.0
		recinto.add_child(camara)
		camara.global_position=posicion
		camara.look_at(mira)
		camara.make_current()
		return camara
	return null
func abrir_encuentro(actor: Jugador) -> bool:
	if ocupado or ciudad.combatiendo or Interfaz.combate.visible or ciudad.estado.origen.paso!="cueva" or not ciudad.estado.origen.hitos.has("encargo_antico"):return false
	# Checkpoint anterior al duelo: interrumpirlo nunca consume equipo ni completa la cueva.
	if not Guardado.guardar():Interfaz.mostrar_aviso_contextual("No se pudo guardar","Volvé a intentar el encuentro.");return false
	ocupado=true;_combate_activo=true;ciudad.combatiendo=true
	actor.nadando=false;actor.modelo.nadando=false;actor.regresando_al_apoyo=false;actor.velocity=Vector3.ZERO
	actor.encarar(rival.global_position);actor.camara.encuadrar_combate(rival)
	Interfaz.combate.terminado.connect(_cerrar_encuentro,CONNECT_ONE_SHOT)
	Interfaz.combate.iniciar(actor.modelo,figura,"Desconocido",ajustes.ficha.salud,1,ManiobrasDeCombate.Estilo.USCITA,0,ajustes.ficha,{"incluido_en_hito":true,"repetible":false,"clave":"kharzun:marcado","retorno_automatico_derrota":true,"preparar_remate":_preparar_remate,"al_impactar_remate":_mostrar_impacto_del_remate})
	var arena: ArenaDeCombate=Interfaz.combate.arena
	# El copiador general omite luces locales. Este recinto conserva las suyas en el duelo.
	var contexto:=arena.crear_contexto()
	for foco: Node in recinto.get_children():
		if foco is OmniLight3D:
			var copia:=foco.duplicate() as OmniLight3D;contexto.add_child(copia);copia.global_transform=foco.global_transform
	if is_instance_valid(arena.companero_domador):arena.companero_domador.queue_free();arena.companero_domador=null
	_actualizar();return true
func _cerrar_encuentro(victoria: bool) -> void:
	var motor: MotorDeCombate=Interfaz.combate.motor
	var completa: bool=not victoria and motor!=null and motor.has_method("golpe_final_narrativo") and motor.fase==MotorDeCombate.Fase.DERROTA and motor.jugador.pv==0
	_combate_fin()
	if completa and ciudad.confirmar_accion("derrota_marcado"):
		_salvar()
		return
	if is_instance_valid(_capa):_limpiar()
	_actualizar()
func _combate_fin() -> void:
	_combate_activo=false;ocupado=false;ciudad.combatiendo=false;ciudad.jugador.camara.restaurar_exploracion()

func _preparar_remate(arena: ArenaDeCombate) -> void:
	var atacante:=arena.modelo_rival
	var defensor:=arena.modelo_propio
	var terreno:=arena.entorno
	var origen:=atacante.position
	var rumbo:=defensor.position-origen
	rumbo.y=0
	var distancia:=rumbo.length()
	if distancia<.01:return
	rumbo/=distancia
	var avance:=maxf(0,distancia-1.78)
	var termino:=origen+rumbo*avance
	var centro: Vector3=defensor.position-rumbo*1.12
	var lateral:=rumbo.cross(Vector3.UP)
	if lateral.dot(arena.camara.position-centro)<0:lateral=-lateral
	var plano:=Transform3D(Basis.IDENTITY,centro+lateral*5.7+Vector3.UP*3.05).looking_at(centro+Vector3.UP*.84)
	var foco:=OmniLight3D.new()
	foco.name="LuzDelRemate"
	foco.light_color=Color("e6b786")
	foco.light_energy=0
	foco.omni_range=9
	arena.contexto.add_child(foco)
	foco.position=centro+lateral*2.5-rumbo*.8+Vector3.UP*3.1
	arena.marca.hide()
	var duracion:=maxf(.4,avance/3.7)
	var acercarse:=arena.create_tween().set_parallel()
	acercarse.tween_method(func(fraccion: float) -> void:
		if not is_instance_valid(atacante) or not atacante.is_inside_tree():return
		var punto:=origen.lerp(termino,fraccion)
		punto.y=terreno.altura(punto.x,punto.z,origen.y)
		atacante.position=punto
		atacante.animar_movimiento(0,rumbo*(avance/duracion),3.7,true)
	,0.0,1.0,duracion).set_trans(Tween.TRANS_SINE)
	acercarse.tween_property(arena.camara,"transform",plano,duracion).set_trans(Tween.TRANS_SINE)
	acercarse.tween_property(foco,"light_energy",1.8,duracion)
	await acercarse.finished
	if is_instance_valid(atacante):atacante.animar_movimiento(0,Vector3.ZERO,3.7,true)

func _mostrar_impacto_del_remate() -> void:
	# Deja leer el contacto de la hoja en el plano antes de cortar a las viñetas.
	await get_tree().create_timer(.075).timeout
	if _combate_activo:_cubrir_remate()

func _cubrir_remate() -> void:
	if is_instance_valid(_capa):return
	_capa=CanvasLayer.new();_capa.name="SalvacionPorLaMarca";_capa.layer=130;add_child(_capa)
	_negro=ColorRect.new();_negro.color=Color.BLACK;_negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);_capa.add_child(_negro)

func _salvar() -> void:
	if ocupado or ciudad.estado.origen.paso!="salvacion":return
	ocupado=true;ciudad.conversando=true;Interfaz.en_secuencia=true
	_cubrir_remate()
	_raton_previo=Input.mouse_mode
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	_lector_salvacion=preload("res://interfaz/narrativa/segunda_vision.gd").new()
	_lector_salvacion.tipo_pagina="salvacion"
	_lector_salvacion.archivo_paginas="res://mundo/kharzun/cueva/salvacion.json"
	_lector_salvacion.permitir_cancelar=false
	_lector_salvacion.silencio_inicial=.35
	_lector_salvacion.preparar_empalme=_preparar_empalme_de_salvacion
	_lector_salvacion.confirmar_cierre=func() -> bool:return true
	_lector_salvacion.terminada.connect(_al_cerrar_vinetas_de_salvacion)
	_capa.add_child(_lector_salvacion)
	_lector_salvacion.pagina.datos.paneles.back().duracion_aparicion=ajustes.tiempo_resplandor

func _preparar_empalme_de_salvacion() -> bool:
	var modelo: FiguraPortavoz=ciudad.jugador.modelo as FiguraPortavoz
	if modelo==null:return false
	_plano_salvacion=PLANO_DE_SALVACION.new()
	_plano_salvacion.name="PlanoSalvacion"
	recinto.add_child(_plano_salvacion)
	var centro: Vector3=recinto.to_global(ajustes.centro_combate)+Vector3.UP*2.1
	_plano_salvacion.preparar(modelo,centro,recinto.get_meta("ambiente",null) as Environment)
	_negro.color.a=0.0
	return true

func _al_cerrar_vinetas_de_salvacion(completa: bool) -> void:
	if not completa:return
	_lector_salvacion.hide()
	if ciudad.estado.origen.paso=="posada":
		_mostrar_posada()
		return
	if not is_instance_valid(_plano_salvacion):
		_finalizar_salvacion()
		return
	var duracion: float=ajustes.tiempo_plano_salvacion
	var fundido: float=minf(.52,duracion*.22)
	_transicion=create_tween().set_parallel()
	_transicion.tween_method(_plano_salvacion.progresar,PLANO_DE_SALVACION.PROGRESO_DEL_EMPALME,1.0,duracion).set_trans(Tween.TRANS_SINE)
	_transicion.tween_property(_negro,"color:a",1.0,fundido).from(0.0).set_delay(duracion-fundido)
	await _transicion.finished
	if not is_inside_tree():return
	_quitar_plano_salvacion()
	_finalizar_salvacion()

func _finalizar_salvacion() -> void:
	if confirmar_despertar():_mostrar_posada()
	else:_lector_salvacion.reintentar_cierre(confirmar_despertar)

func _quitar_plano_salvacion() -> void:
	if not is_instance_valid(_plano_salvacion):return
	_plano_salvacion.restaurar()
	_plano_salvacion.queue_free()
	_plano_salvacion=null

func confirmar_despertar() -> bool:
	if ciudad.estado.origen.paso!="salvacion":return false
	var anterior: Vector3=ciudad.jugador.global_position
	ciudad.jugador.teletransportar(ajustes.despertar)
	if ciudad.confirmar_accion("salvacion_marca"):return true
	ciudad.jugador.teletransportar(anterior);return false
func _mostrar_posada() -> void:
	_transicion=create_tween();_transicion.tween_property(_negro,"color:a",0.0,ajustes.tiempo_fundido)
	await _transicion.finished
	if is_inside_tree():
		_limpiar();Interfaz.mostrar_aviso_contextual("Posada de Kharzun","Has despertado. La cueva quedó atrás.")
func _limpiar() -> void:
	if _transicion!=null:_transicion.kill();_transicion=null
	_quitar_plano_salvacion()
	if is_instance_valid(_capa):_capa.queue_free()
	if is_instance_valid(_lector_salvacion):Input.mouse_mode=_raton_previo
	_lector_salvacion=null;_capa=null;_negro=null;ocupado=false
	if is_instance_valid(ciudad):ciudad.conversando=false;ciudad.combatiendo=false
	if is_instance_valid(Interfaz):Interfaz.en_secuencia=false
func _exit_tree() -> void:
	if _combate_activo and is_instance_valid(Interfaz):
		if Interfaz.combate.terminado.is_connected(_cerrar_encuentro):Interfaz.combate.terminado.disconnect(_cerrar_encuentro)
		Interfaz.combate._finalizar_encuentro(false,false)
	_limpiar()
