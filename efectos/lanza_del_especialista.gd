class_name LanzaDelEspecialista
extends Node3D
## Anima una lanza sostenida por ambos brazos de la copia de combate.

enum Postura { REPOSO, GUARDIA, INSIGNIA, PALANCA, COMBINADA, CARGA, CARGA_BAJA, ESTOCADA, ESTOCADA_BAJA }
const EMPUNADURAS := {
	Postura.REPOSO: [Vector3(.32,.04,-.17), Vector3(-.17,.41,-.36)],
	Postura.GUARDIA: [Vector3(.32,.44,-.36), Vector3(-.33,.32,-.39)],
	Postura.INSIGNIA: [Vector3(.35,.10,.13), Vector3(-.07,.27,-.44)],
	Postura.PALANCA: [Vector3(.29,-.02,.05), Vector3(-.08,.07,-.49)],
	Postura.COMBINADA: [Vector3(.31,.02,.20), Vector3(-.08,.15,-.42)],
	Postura.CARGA: [Vector3(.34,.12,.36), Vector3(-.08,.16,-.26)],
	Postura.CARGA_BAJA: [Vector3(.32,-.02,.28), Vector3(-.08,.08,-.30)],
	Postura.ESTOCADA: [Vector3(.025,.22,-.15), Vector3(.025,.12,-.54)],
	Postura.ESTOCADA_BAJA: [Vector3(.025,.17,-.12), Vector3(.025,.045,-.56)],
}
const ALCANCE_VISUAL := 2.02

var derecha: Node3D
var izquierda: Node3D
var punto_derecho: Vector3
var punto_izquierdo: Vector3
var _mano_derecha: Vector3
var _mano_izquierda: Vector3
var _postura: Tween

func instalar(figura: FiguraKlaimyr) -> void:
	var torso: Node3D = figura.get_node("Inclinacion/Giro/Torso")
	derecha = torso.get_node("BrazoDerecho")
	izquierda = torso.get_node("BrazoIzquierdo")
	derecha.get_node("Tridente").hide()
	_mano_derecha = derecha.get_node("Mano").position
	_mano_izquierda = izquierda.get_node("Mano").position
	name = "LanzaDeGuerra"
	torso.add_child(self)
	_construir()
	colocar(Postura.REPOSO)

func _process(_delta: float) -> void:
	_aplicar()

func colocar(pose: Postura, segundos := 0.0) -> void:
	if _postura != null:
		_postura.kill()
	var agarres: Array = EMPUNADURAS[pose]
	if segundos <= 0:
		punto_derecho = agarres[0]
		punto_izquierdo = agarres[1]
		_aplicar()
		return
	_postura = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_postura.tween_property(self, "punto_derecho", agarres[0], segundos)
	_postura.tween_property(self, "punto_izquierdo", agarres[1], segundos)

func _aplicar() -> void:
	_apuntar_brazo(derecha, _mano_derecha, punto_derecho)
	_apuntar_brazo(izquierda, _mano_izquierda, punto_izquierdo)
	position = punto_derecho
	quaternion = Quaternion(Vector3.UP, (punto_izquierdo - punto_derecho).normalized())

func _apuntar_brazo(brazo: Node3D, mano: Vector3, agarre: Vector3) -> void:
	var hacia := agarre - brazo.position
	brazo.quaternion = Quaternion(mano.normalized(), hacia.normalized())
	brazo.scale = Vector3.ONE * hacia.length() / mano.length()

func _construir() -> void:
	_cilindro("Asta", -.65, 2.0, .024, Color("744427"), .024)
	_cilindro("EmpunaduraPosterior", -.11, .28, .037, Color("453530"), .037)
	_cilindro("EmpunaduraDelantera", .26, .40, .031, Color("694b3b"), .031)
	_cilindro("Casquillo", 1.29, .18, .041, Color("ac8456"), .034)
	var hoja := _cilindro("Hoja", 1.45, .31, .077, Color("b9c8c2"), .0)
	hoja.scale.z = .40
	_cilindro("Contrapeso", -.69, .12, .031, Color("ac8456"), .031)

func _cilindro(nombre: String, base: float, alto: float, radio: float, color: Color, radio_superior: float) -> MeshInstance3D:
	var pieza := MeshInstance3D.new()
	var forma := CylinderMesh.new()
	forma.radial_segments = 6
	forma.rings = 0
	forma.height = alto
	forma.bottom_radius = radio
	forma.top_radius = radio_superior
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/toon.gdshader")
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("luz_propia", .18)
	pieza.name = nombre
	pieza.mesh = forma
	pieza.material_override = material
	add_child(pieza)
	pieza.position.y = base + alto * .5
	return pieza
