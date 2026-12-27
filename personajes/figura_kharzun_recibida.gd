extends "res://personajes/figura_humanoide_meshy.gd"
## Modelo recibido y clips propios. Solo representa al NPC; no conduce sus misiones.
@export var es_marcado := false
var _retroceso:=0.0
var _guardia:=0.0
var _reaccion_recibida: Tween

func _ready() -> void:
	super._ready()
	set_meta("modelo_recibido","El Marcado" if es_marcado else "Antico")
	if es_marcado:set_meta("marca_en_pecho_recibida",true)

func animar(delta: float,velocidad: Vector3,maxima: float,en_suelo: bool,_direccion:=Vector3.BACK) -> void:
	animar_movimiento(delta,velocidad,maxima,en_suelo)

func preparar_golpe(carga: float,contacto: float,regreso: float,_fuerza: float) -> void:
	_iniciar_clip(&"Ataque",carga,contacto,regreso)

func _process(delta: float) -> void:
	super._process(delta)
	if esqueleto==null or not _puede_animarse():return
	if absf(_retroceso)>.001:_girar("Torax",Vector3.RIGHT,_retroceso*.12)
	if _guardia>.001:
		_girar("BrazoDerecho",Vector3.RIGHT,-_guardia*.08)
		_girar("BrazoIzquierdo",Vector3.RIGHT,-_guardia*.08)

func poner_guardia(activa: bool) -> void:_guardia=1.0 if activa else 0.0
func preparar_postura(angulo: float) -> void:_guardia=clampf(absf(angulo)*3,0,1)
func recibir_impacto(dano: int,defendido: bool) -> void:
	if _reaccion_recibida!=null and _reaccion_recibida.is_valid():_reaccion_recibida.kill()
	_retroceso=.25 if defendido else 1.0 if dano>0 else .1
	_reaccion_recibida=create_tween();_reaccion_recibida.tween_property(self,"_retroceso",0.0,.3)
func restaurar_pose() -> void:
	if _reaccion_recibida!=null and _reaccion_recibida.is_valid():_reaccion_recibida.kill()
	_retroceso=0;_guardia=0;super.restaurar_pose()
