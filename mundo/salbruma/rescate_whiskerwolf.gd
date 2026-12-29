extends Node3D
## Reclutamiento separado de la cacería de clase. Sin respawn, botín ni experiencia repetible.
@export var ajustes: Resource=preload("res://mundo/salbruma/ajustes_rescate_whiskerwolf.gd").new()
var con_modelos:=true
var fase:="amenaza"
var ocupado:=false
var enemigo: Node3D
var companero: Node3D
var figura: Node3D
var actor: Node3D
var _espera:=0.0
var _pv_previos:=0
var _combate:=false
var _amenaza:=0.0
var _salir_para_reintentar := false
var _presentacion_vista := false
func _ready() -> void:add_to_group("persistentes")
func pendiente(jugador: Node3D) -> bool:
	return jugador!=null and jugador.estilo_de_pelea is EstiloDelExplorador and jugador.estilo_de_pelea.estilo=="domador" and not jugador.whiskerwolf_reclutado and fase!="rescatado"
func _process(delta: float) -> void:
	if fase=="amenaza" and not ocupado and is_instance_valid(figura) and enemigo.visible:
		_amenaza+=delta
		if _amenaza>=4.5 and figura.has_method("preparar_golpe"):_amenaza=0;figura.preparar_golpe(.6,.3,.7,.5)
	_espera-=delta
	if _espera>0 or Guardado._restaurando:return
	_espera=.3;actor=get_tree().get_first_node_in_group("protagonista") as Node3D
	if not pendiente(actor):
		if is_instance_valid(enemigo):enemigo.hide()
		if is_instance_valid(companero):companero.hide()
		return
	var distancia := Vector2(actor.global_position.x, actor.global_position.z).distance_to(ajustes.posicion_enemigo)
	if distancia > ajustes.distancia_rescate + 1.5:
		_salir_para_reintentar = false
	if distancia > ajustes.distancia_presentacion:return
	if not is_instance_valid(enemigo):_crear()
	_actualizar()
	if ocupado or _salir_para_reintentar or distancia > ajustes.distancia_rescate or Interfaz.ocupada():
		return
	if absf(actor.global_position.y - enemigo.global_position.y) > 3.0:return
	if fase == "amenaza":
		_presentar_encuentro()
	elif fase == "vencido":
		_acercarse(actor)
func _crear() -> void:
	enemigo=Node3D.new();enemigo.name="DesgarracarnesDelRescate";enemigo.position=_apoyar(ajustes.posicion_enemigo);add_child(enemigo)
	figura=load("res://fauna/modelos/aprobados/desgarracarnes.tscn").instantiate() if con_modelos else Node3D.new();figura.name="Modelo";enemigo.add_child(figura)
	_zona(enemigo,"Ahuyentar al Desgarracarnes",_intervenir)
	companero=Node3D.new();companero.name="WhiskerwolfAcorralado";companero.position=_apoyar(ajustes.posicion_companero);add_child(companero)
	companero.set_meta("excluir_del_entorno_de_combate",true)
	var modelo: Node3D=load("res://fauna/companeros/figura_whiskerwolf.gd").new() if con_modelos else Node3D.new();modelo.name="Modelo";companero.add_child(modelo)
	_zona(companero,"Acercarse al animal",_acercarse)
	if enemigo.position.distance_to(companero.position)>.1:figura.look_at(companero.global_position);modelo.look_at(enemigo.global_position)
func _apoyar(punto: Vector2) -> Vector3:
	var altura:=0.0
	var terreno: Node=get_parent().get_node_or_null("Terreno")
	if terreno!=null and terreno.has_method("altura_en"):altura=terreno.altura_en(punto.x,punto.y)
	return to_local(Vector3(punto.x,altura+.06,punto.y))
func _zona(padre: Node3D,texto: String,accion: Callable) -> void:
	var zona:=Interactuable.new();zona.name="Interactuable";zona.accion=texto
	var col:=CollisionShape3D.new();var esfera:=SphereShape3D.new();esfera.radius=2;col.shape=esfera;col.position.y=1;zona.add_child(col);zona.usado.connect(accion);padre.add_child(zona)
	var signo:=Label3D.new();signo.name="Indicador";signo.text="!";signo.modulate=Color("efce4a");signo.font_size=64;signo.pixel_size=.012;signo.position.y=2.5;signo.billboard=BaseMaterial3D.BILLBOARD_ENABLED;padre.add_child(signo)
func _actualizar() -> void:
	if not is_instance_valid(enemigo):return
	enemigo.visible=fase=="amenaza";companero.visible=fase!="rescatado"
	enemigo.get_node("Interactuable").disponible=fase=="amenaza" and not ocupado
	companero.get_node("Interactuable").disponible=fase=="vencido" and not ocupado
	companero.get_node("Indicador").visible=fase=="vencido"
	var modelo := companero.get_node("Modelo")
	if modelo.has_method("asustarse"):
		modelo.asustarse(fase=="amenaza")
func _intervenir(jugador: Jugador) -> void:
	if ocupado or fase != "amenaza" or not pendiente(jugador) or Interfaz.ocupada():return
	actor = jugador
	_presentar_encuentro()

func _presentar_encuentro() -> void:
	if not _presentacion_vista:
		ocupado = true
		Interfaz.en_secuencia = true
		actor.velocity = Vector3.ZERO
		actor.encarar(enemigo.global_position)
		await Interfaz.dialogo.decir("","Un gruñido llega desde los pastos. Un Desgarracarnes tiene acorralado a un animal joven.")
		await Interfaz.dialogo.decir("","La cría retrocede hacia vos. Al verte interponerte, la bestia se vuelve y se prepara para embestir.")
		Interfaz.dialogo.cerrar()
		Interfaz.en_secuencia = false
		_presentacion_vista = true
		ocupado = false
	abrir_combate()

func abrir_combate() -> bool:
	if ocupado or fase!="amenaza" or not pendiente(actor) or Interfaz.combate.visible:return false
	if not Guardado.guardar():
		_salir_para_reintentar = true
		Interfaz.mostrar_aviso_contextual("No se pudo guardar", "El rescate sigue disponible. Volvé a intentar.")
		return false
	_pv_previos=actor.pv_actuales;ocupado=true;_combate=true
	actor.velocity=Vector3.ZERO;actor.encarar(enemigo.global_position);actor.camara.encuadrar_combate(enemigo)
	actor.modelo.set_meta("whiskerwolf_reclutado",false)
	var ficha: Resource=ajustes.ficha
	Interfaz.combate.terminado.connect(_fin_combate,CONNECT_ONE_SHOT)
	Interfaz.combate.iniciar(actor.modelo,figura,"Desgarracarnes",ficha.salud,1,ManiobrasDeCombate.Estilo.USCITA,0,ficha,{"incluido_en_hito":true,"repetible":false,"clave":"rescate:whiskerwolf","retorno_automatico_derrota":true})
	if con_modelos:
		Interfaz.combate.arena.mostrar_animal_del_rescate()
	_actualizar();return true
func _fin_combate(victoria: bool) -> void:
	_compacto_fin()
	if victoria:
		if confirmar_victoria():
			_reclutar_al_salir.call_deferred()
		else:
			_salir_para_reintentar = true
			Interfaz.mostrar_aviso_contextual("No se pudo guardar","El rescate sigue pendiente. Podés repetir el encuentro.")
	else:
		_salir_para_reintentar = true
		if Interfaz.combate.motor != null and Interfaz.combate.motor.fase == MotorDeCombate.Fase.DERROTA:
			actor.pv_actuales = _pv_previos
	_actualizar()


func _reclutar_al_salir() -> void:
	if not is_instance_valid(actor) or fase != "vencido":
		return
	if confirmar_reclutamiento():
		Interfaz.mostrar_aviso_contextual("Un nuevo compañero", "El animal se queda con vos. Buscá al Maestro de cacerías, junto al tablón de Junco, para ponerle un nombre.")
	else:
		_salir_para_reintentar = true
		Interfaz.mostrar_aviso_contextual("No se pudo guardar", "El rescate ya quedó guardado. Acercate al animal para que te acompañe.")
	_actualizar()
func _compacto_fin() -> void:
	_liberar_combate();actor.camara.restaurar_exploracion()
func _liberar_combate() -> void:_combate=false;ocupado=false
func confirmar_victoria() -> bool:
	if fase!="amenaza":return false
	fase="vencido"
	if Guardado.guardar():return true
	fase="amenaza";return false
func _acercarse(jugador: Jugador) -> void:
	if ocupado or fase!="vencido" or not pendiente(jugador) or Interfaz.ocupada():return
	actor=jugador;ocupado=true;Interfaz.en_secuencia=true
	actor.encarar(companero.global_position)
	var giro_anterior: float=actor.camara.rotation.y;var follaje_anterior: float=actor.camara.ventana_en_el_follaje
	var hacia: Vector3=companero.global_position-actor.global_position
	var giro_dialogo:=atan2(hacia.z,-hacia.x)
	if absf(angle_difference(giro_anterior,giro_dialogo))>PI*.5:giro_dialogo+=PI
	actor.camara.rotation.y=giro_dialogo;actor.camara.ventana_en_el_follaje=maxf(2.6,follaje_anterior);actor.camara.centrar()
	await Interfaz.dialogo.decir(Guardado.nombre_protagonista,"Tranquilo. Ya se ha ido. No voy a hacerte daño.")
	await Interfaz.dialogo.decir("","El animal te observa. Cuando empezás a alejarte, da unos pasos detrás de vos.")
	Interfaz.dialogo.cerrar()
	if absf(angle_difference(actor.camara.rotation.y,giro_dialogo))<.01:actor.camara.rotation.y=giro_anterior
	actor.camara.ventana_en_el_follaje=follaje_anterior
	var ok:=confirmar_reclutamiento()
	ocupado=false;Interfaz.en_secuencia=false;_actualizar()
	if ok:Interfaz.mostrar_aviso_contextual("Un nuevo compañero","Buscá al Maestro de cacerías, junto al tablón de Junco, para ponerle un nombre.")
	else:Interfaz.mostrar_aviso_contextual("No se pudo guardar","Volvé a acercarte al animal. El rescate ya conseguido se conserva.")
func confirmar_reclutamiento() -> bool:
	if fase!="vencido" or actor==null or actor.whiskerwolf_reclutado:return false
	fase="rescatado";actor.whiskerwolf_reclutado=true
	if not Guardado.guardar():fase="vencido";actor.whiskerwolf_reclutado=false;return false
	actor._actualizar_acompanante_domador();return true
func a_diccionario() -> Dictionary:return {"version":1,"fase":fase}
func desde_diccionario(datos: Dictionary) -> void:
	if datos.get("version")==1 and datos.get("fase") in ["amenaza","vencido","rescatado"]:fase=datos.fase
	_actualizar()
func _exit_tree() -> void:
	if _combate and is_instance_valid(Interfaz):
		if Interfaz.combate.terminado.is_connected(_fin_combate):Interfaz.combate.terminado.disconnect(_fin_combate)
		Interfaz.combate._finalizar_encuentro(false,false)
	if ocupado and is_instance_valid(Interfaz):Interfaz.dialogo.cerrar();Interfaz.en_secuencia=false
