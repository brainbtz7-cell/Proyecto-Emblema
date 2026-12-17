class_name FiguraProfeta
extends "res://personajes/figura_humanoide_meshy.gd"
## Gestos visuales sobre el contrato de combate existente; no agrega ataques ni efectos.
@export var amplitud_gesto := .85
var _gesto := 0.0
var _guardia := 0.0
var _retroceso := 0.0
var _golpe: Tween
var _reaccion: Tween

func _process(delta: float) -> void:
	super._process(delta)
	if esqueleto==null or not _puede_animarse():return
	_girar("Torax",Vector3.RIGHT,_gesto*.08+_retroceso*.13)
	_girar("BrazoDerecho",Vector3.RIGHT,-_guardia*.12)
	_girar("AntebrazoDerecho",Vector3.RIGHT,-_guardia*.15)
	_girar("BrazoIzquierdo",Vector3.RIGHT,-_retroceso*.08)

func preparar_golpe(carga: float, contacto: float, regreso: float, fuerza: float) -> void:
	_iniciar_clip(&"Ataque",carga,contacto,regreso)
	if _golpe!=null:_golpe.kill()
	_golpe = create_tween()
	_golpe.tween_property(self,"_gesto",-.3*fuerza,carga)
	_golpe.tween_property(self,"_gesto",fuerza,contacto)
	_golpe.tween_property(self,"_gesto",0.0,regreso)

func poner_guardia(activa: bool) -> void:
	_guardia = 1.0 if activa else 0.0

func preparar_postura(angulo: float) -> void:
	_guardia = clampf(absf(angulo)*3,0,1)

func recibir_impacto(dano: int, defendido: bool) -> void:
	if _reaccion!=null:_reaccion.kill()
	_retroceso = .35 if defendido else 1.0 if dano>0 else .2
	_reaccion = create_tween()
	_reaccion.tween_property(self,"_retroceso",0.0,.35)

func restaurar_pose() -> void:
	if _golpe!=null:_golpe.kill()
	if _reaccion!=null:_reaccion.kill()
	_gesto=0
	_guardia=0
	_retroceso=0
	super.restaurar_pose()
