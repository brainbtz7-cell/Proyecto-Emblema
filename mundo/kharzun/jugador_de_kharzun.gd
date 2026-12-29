extends "res://jugador/jugador.gd"
## El controlador general permanece intacto: esta regla solo existe en Kharzun.
const MOVIMIENTO := preload("res://nucleo/preferencias_de_movimiento.gd")
var regresando_al_apoyo := false
func _init() -> void:nivel_de_prueba=1
func _ready() -> void:
	nivel_de_prueba=1
	super._ready()
	if estilo_de_pelea is EstiloDelExplorador and estilo_de_pelea.estilo=="domador":
		whiskerwolf_reclutado=false
	if modelo.has_method("activar_nado_horizontal"):modelo.activar_nado_horizontal()
	camara.ancla_visual=modelo
func datos_del_prologo(datos: Dictionary) -> Dictionary:
	var adaptados:=datos.duplicate(true)
	# Conserva el personaje en nivel 1 hasta que la llegada confirme el ascenso.
	adaptados["nivel"]=1
	var estilo: Variant=adaptados.get("equipo_guerrero")
	if estilo is Dictionary and estilo.get("clase")=="Explorador" and estilo.get("estilo")=="domador":
		adaptados["whiskerwolf_reclutado"]=false
	var progreso_anterior: Variant=adaptados.get("progreso",{})
	var anterior: Dictionary=progreso_anterior.duplicate(true) if progreso_anterior is Dictionary else {}
	anterior["nivel"]=1;adaptados["progreso"]=anterior
	return adaptados
func desde_diccionario(datos: Dictionary) -> void:
	super.desde_diccionario(datos_del_prologo(datos))
	pv_actuales=clampi(pv_actuales,0,salud_maxima())
func _actualizar_acompanante_domador() -> void:
	# El montaje de la arena consulta la figura antes de dibujar al acompañante.
	if is_instance_valid(modelo):modelo.set_meta("whiskerwolf_reclutado",false)
func _physics_process(delta: float) -> void:
	var ciudad := get_parent()
	var seco: bool = ciudad.en_camara_seca(global_position) or ciudad.en_habitacion(global_position)
	var entrada := Input.get_vector("mover_izquierda","mover_derecha","mover_adelante","mover_atras") if not Interfaz.ocupada() else Vector2.ZERO
	var nadar_rapido := not seco and MOVIMIENTO.nadar_al_acelerar() and Input.is_action_pressed("correr") and entrada.length_squared()>.01
	if nadar_rapido or (regresando_al_apoyo and not seco):
		_desplazamiento_sumergido(delta,entrada,nadar_rapido)
	else:
		nadando=false;modelo.nadando=false;regresando_al_apoyo=false
		super._physics_process(delta)
func _desplazamiento_sumergido(delta: float,entrada: Vector2,esprintando: bool) -> void:
	var ajustes: Resource=get_parent().ajustes
	var direccion := Vector3(entrada.x,0,entrada.y).rotated(Vector3.UP,camara.rotation.y)
	var piso := Suelo.altura_en(self,global_position.x,global_position.z,[get_rid()])
	# El rayo superior puede encontrar un techo: se consulta desde los pies para apoyar.
	var consulta := PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*.12,global_position-Vector3.UP*3,1)
	consulta.exclude=[get_rid()]
	var apoyo := get_world_3d().direct_space_state.intersect_ray(consulta)
	if not apoyo.is_empty():piso=apoyo.position.y
	if not is_finite(piso) or piso>global_position.y+.3:piso=0.0
	var destino_y: float=piso+(ajustes.altura_nado if esprintando else 0)
	var horizontal := Vector3(velocity.x,0,velocity.z).move_toward(direccion*ajustes.velocidad_nado,aceleracion*delta)
	velocity=Vector3(horizontal.x,clampf((destino_y-global_position.y)*ajustes.respuesta_nado,-3,3),horizontal.z)
	if not esprintando:velocity.y=minf(-.15,velocity.y)
	move_and_slide()
	regresando_al_apoyo=esprintando or (not is_on_floor() and global_position.y>piso+.04)
	nadando=regresando_al_apoyo;modelo.nadando=nadando
	modelo.animar(delta,velocity,ajustes.velocidad_nado,is_on_floor(),direccion,1.0 if esprintando else 0.0)
	if is_on_floor():_ultimo_lugar_seguro=global_position
func _levantar_polvo() -> void:
	if get_parent().en_camara_seca(global_position):super._levantar_polvo()
func configurar_duelo(datos: Dictionary) -> void:
	super.configurar_duelo(datos)
	datos.player["bonos_companero"]={}
	if not get_parent().estado.origen.hitos.has("arma_forjada"):
		datos.player.weapon.displayName += " · de práctica"
