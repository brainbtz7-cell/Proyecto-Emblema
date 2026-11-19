extends Node3D
## Muestra visual de Progresión y Clases v16. Cada fila describe una secuencia, no una regla.
const Pose := ArmaDelGuerrero.Postura
const COMUNES := [
	["Ataque básico", [], 1],
	["Guardia", [Pose.GUARDIA], 0],
	["Postura Escorpión · básico", [Pose.ESCORPION], 1],
	["Postura Buey", [Pose.BUEY], 0],
]
const BARBARO := [
	["Caimán · básico", [Pose.CAIMAN], 1],
	["Tigre · ataque doble con Cólera", [Pose.TIGRE], 2],
	["Insignia · apertura y básico reforzado", [], 2, true],
	["Golpe Rompeguardia", [Pose.ALZAR], 1, true],
	["Furia Encadenada", [Pose.GANCHO], 2],
	["Segundo Aliento", [Pose.BUEY], 0],
	["Martillo de la Manada", [Pose.BUEY, Pose.ALZAR], 1, true],
	["Cambio de Presa", [Pose.ESCORPION, Pose.GANCHO], 1],
	["Réplica Salvaje", [Pose.GUARDIA, Pose.GANCHO], 1, true],
	["Furia Ascendente", [], 2, true],
	["Piel de Guerra", [Pose.BUEY], 1],
	["Insignia · básico inmediato de nivel 10", [], 2, true, false, true],
]
const ESPECIALISTA := [
	["Caimán · doble estocada con Maestría", [Pose.CAIMAN], 2],
	["Tigre · relevo de postura", [Pose.TIGRE, Pose.ESCORPION], 1],
	["Insignia · empuje perforante", [Pose.INSIGNIA], 1, true],
	["Punta de Palanca", [Pose.PALANCA], 1, false, true],
	["Guardia de Asta · defensa y siguiente básico", [Pose.GUARDIA], 1, false, false, false, true],
	["Estocada de Contención", [], 1, false, false, true],
	["Buey · respuesta de Maestría", [Pose.BUEY], 1, false, false, true, true],
	["Compás del Cazador", [Pose.TIGRE], 1],
	["Fijar al Rival", [Pose.BUEY, Pose.TIGRE], 1],
	["Quebranto de Asta", [Pose.GUARDIA, Pose.PALANCA], 1, true, true],
	["Presión de Palanca", [Pose.PALANCA], 1, false, true],
	["Línea Inmóvil", [Pose.BUEY], 1],
	["Insignia · básico inmediato de nivel 10", [Pose.INSIGNIA], 1, true],
	["Insignia + Punta de Palanca", [Pose.COMBINADA], 1, true, true],
]

@onready var _figura: FiguraKlaimyr = $Portavoz
@onready var _blanco: Node3D = $Blanco
@onready var _armas: OptionButton = %Armas
@onready var _acciones: OptionButton = %Acciones
@onready var _reproducir: Button = %Reproducir
@onready var _variante: Label = %Variante
@onready var _gestos: GestosDeCombate = $Gestos

var _arma: ArmaDelGuerrero
var _catalogo: Array
var _hud: CanvasLayer
var _hud_visible := true

func _ready() -> void:
	_hud = get_node_or_null("/root/Interfaz")
	if _hud != null:
		_hud_visible = _hud.visible
		_hud.hide()
	for id: String in ArmaDelGuerrero.ARMAS:
		_armas.add_item(ArmaDelGuerrero.ARMAS[id])
	_armas.item_selected.connect(_cambiar_arma)
	_reproducir.pressed.connect(_reproducir_seleccion)
	_cambiar_arma(0)

func _exit_tree() -> void:
	if is_instance_valid(_hud):
		_hud.visible = _hud_visible

func _cambiar_arma(indice: int) -> void:
	if is_instance_valid(_arma):
		_arma.free()
	_arma = ArmaDelGuerrero.new()
	_arma.instalar(_figura, ArmaDelGuerrero.ARMAS.keys()[indice])
	_figura.look_at(Vector3(_blanco.position.x, _figura.position.y, _blanco.position.z))
	_catalogo = COMUNES + (BARBARO if _arma.pesada() else ESPECIALISTA)
	_acciones.clear()
	for entrada: Array in _catalogo:
		_acciones.add_item(entrada[0])
	_acciones.select(0)
	_variante.text = "Bárbaro" if _arma.pesada() else "Especialista"

func _reproducir_seleccion() -> void:
	_reproducir.disabled = true
	_armas.disabled = true
	_acciones.disabled = true
	await reproducir(_acciones.selected)
	_reproducir.disabled = false
	_armas.disabled = false
	_acciones.disabled = false

func reproducir(indice: int) -> void:
	var entrada: Array = _catalogo[indice]
	var poses: Array = entrada[1]
	var golpes: int = entrada[2]
	var intenso: bool = entrada.size() > 3 and entrada[3]
	var bajo: bool = entrada.size() > 4 and entrada[4]
	var rapido: bool = entrada.size() > 5 and entrada[5]
	for pose: int in poses:
		_arma.colocar(pose, .22)
		await get_tree().create_timer(.44).timeout
	if entrada.size() > 6 and entrada[6]:
		await _entrada_del_blanco()
	if golpes == 0:
		await get_tree().create_timer(.40).timeout
	for i in golpes:
		if _arma.pesada():
			var lateral := _arma.id == "war_axe" or i % 2 != 0
			await _gestos.corte(_arma, _figura, _blanco, lateral, intenso, _impacto)
		else:
			await _gestos.estocada(_arma, _figura, _blanco, 0, intenso, bajo, _sin_accion, rapido or i > 0, true)
		if i + 1 < golpes:
			await get_tree().create_timer(.06 if rapido else .16).timeout
	_arma.colocar(_arma.reposo(), .22)

func _entrada_del_blanco() -> void:
	var marca := _blanco.position
	var direccion := (_figura.position - marca).normalized()
	var respuesta := create_tween().set_trans(Tween.TRANS_SINE)
	respuesta.tween_property(_blanco, "position", marca + direccion * .50, .14)
	respuesta.tween_property(_blanco, "position", marca, .19)
	await respuesta.finished

func _impacto() -> void:
	_gestos.impacto_de_ensayo(_figura, _blanco)

func _sin_accion() -> void:
	pass
