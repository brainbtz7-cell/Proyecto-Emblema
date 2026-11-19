class_name AnimadorDeHud
extends Node
## Anima únicamente la presentación. Ningún efecto espera o resuelve una acción.

var piel: PielDeCombate
var _pulsos: Dictionary = {}
var _barras: Dictionary = {}
var _objetivos: Dictionary = {}
var _entrada: Tween

func aparecer(control: Control) -> void:
	if is_instance_valid(_entrada):
		_entrada.kill()
	if not piel.animaciones:
		control.modulate = Color.WHITE
		return
	control.modulate.a = 0
	_entrada = create_tween()
	_entrada.tween_method(_revelar.bind(control), 0.0, 1.0, piel.entrada)

func _revelar(valor: float, control: Control) -> void:
	if is_instance_valid(control):
		control.modulate.a = snappedf(valor, 1.0 / piel.cuadros_animacion)

func pulso(control: Control, color := Color("ead19a")) -> void:
	if not piel.animaciones:
		return
	if _pulsos.has(control) and is_instance_valid(_pulsos[control]):
		_pulsos[control].kill()
	var animacion := create_tween()
	_pulsos[control] = animacion
	animacion.tween_method(_tenir.bind(control, color), 1.0, 0.0, piel.respuesta)

func _tenir(valor: float, control: Control, color: Color) -> void:
	if is_instance_valid(control):
		var paso := snappedf(valor, 1.0 / piel.cuadros_animacion)
		control.self_modulate = Color.WHITE.lerp(color, paso * .55)

func poner_vida(barra: ProgressBar, pv: int, maxima: int, inmediato := false) -> void:
	barra.max_value = maxima
	if not inmediato and _objetivos.get(barra, -1) == pv:
		return
	_objetivos[barra] = pv
	if _barras.has(barra) and is_instance_valid(_barras[barra]):
		_barras[barra].kill()
	if inmediato or not piel.animaciones:
		barra.value = pv
		return
	var animacion := create_tween()
	_barras[barra] = animacion
	animacion.tween_method(_vida.bind(barra), barra.value, float(pv), piel.cambio_pv)

func _vida(valor: float, barra: ProgressBar) -> void:
	if is_instance_valid(barra):
		barra.value = roundf(valor)

func limpiar() -> void:
	if is_instance_valid(_entrada):
		_entrada.kill()
	for animacion in _pulsos.values() + _barras.values():
		if is_instance_valid(animacion):
			animacion.kill()
	for control in _pulsos:
		if is_instance_valid(control):
			control.self_modulate = Color.WHITE
	_pulsos.clear()
	_barras.clear()
	_objetivos.clear()
