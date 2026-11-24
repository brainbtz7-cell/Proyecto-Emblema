class_name FiguraPortavoz
extends FiguraKlaimyr
## Portavoz bípedo: reutiliza Figura y las empuñaduras del Guerrero sobre un esqueleto.
@export_group("Portavoz jugable")
## Amplitud de la zancada de marcha, en radianes.
@export var zancada := .55
## Movimiento lateral de cada tramo de cola.
@export var balanceo_cola := .085
## Apertura lateral del codo al seguir una empuñadura.
@export var apertura_codo := .45
## Margen visual para alcanzar las empuñaduras existentes, sin cambiar alcance de combate.
@export var estiramiento_maximo := 1.6

var esqueleto: Skeleton3D
var _huesos: Dictionary[String,int] = {}
var _reposos: Dictionary[int,Transform3D] = {}
var _ojos_visuales: Array[MeshInstance3D] = []

func _ready() -> void:
	process_priority = 20 # Después de las empuñaduras, antes de dibujar el esqueleto.
	var encontrados := $Inclinacion/Giro/Visual.find_children("*", "Skeleton3D", true, false)
	if encontrados.is_empty():
		push_error("El Portavoz necesita su GLB con esqueleto.")
		return
	esqueleto = encontrados[0] as Skeleton3D
	for i in esqueleto.get_bone_count():
		_huesos[esqueleto.get_bone_name(i)] = i
		_reposos[i] = esqueleto.get_bone_global_rest(i)
	for pieza: MeshInstance3D in $Inclinacion/Giro/Visual.find_children("*", "MeshInstance3D", true, false):
		if pieza.name.begins_with("Ojo_") or pieza.name.begins_with("Iris_") or pieza.name.begins_with("Pupila_"):
			_ojos_visuales.append(pieza)

func _process(delta: float) -> void:
	if esqueleto == null:
		return
	_tiempo += delta
	_ritmo += delta * (.8 + _esfuerzo * ritmo_de_cola * 3)
	_fase_de_paso += delta * _esfuerzo * 8.0
	scale = scale.lerp(Vector3.ONE, _hacia(11,delta))
	_inclinacion.rotation.x = lerpf(_inclinacion.rotation.x,-.70 if nadando else -.06*_esfuerzo-.04*_carrera,_hacia(8,delta))
	_inclinacion.position.y = absf(sin(_fase_de_paso))*.018*_esfuerzo + sin(_tiempo*2.1)*.005
	if _avance_de_la_vuelta < 1:
		_avance_de_la_vuelta = minf(_avance_de_la_vuelta+delta/duracion_de_la_vuelta,1)
		_giro.rotation.y = TAU*ease(_avance_de_la_vuelta,.4)
	else:
		_giro.rotation.y = 0
	# Godot expone poses locales completas: se parte del reposo, no de cero.
	for indice in _huesos.values():
		var reposo := esqueleto.get_bone_rest(indice)
		esqueleto.set_bone_pose_rotation(indice,reposo.basis.get_rotation_quaternion())
		esqueleto.set_bone_pose_position(indice,reposo.origin)
	var paso := sin(_fase_de_paso)
	for sufijo: String in ["Derecho","Izquierdo"]:
		var fase := paso if sufijo == "Derecho" else -paso
		_rotar("Muslo"+sufijo,Vector3.RIGHT,fase*zancada*_esfuerzo*(1-_aire))
		_rotar("Pierna"+sufijo,Vector3.RIGHT,maxf(0,-fase)*.80*_esfuerzo + .38*_aire)
		_rotar("Pie"+sufijo,Vector3.RIGHT,-fase*.16*_esfuerzo)
		if nadando:
			_rotar("Muslo"+sufijo,Vector3.RIGHT,fase*.32)
			_rotar("Pierna"+sufijo,Vector3.RIGHT,.25+maxf(0,-fase)*.45)
	_rotar("Columna",Vector3.UP,paso*.025*_esfuerzo)
	_rotar("Cabeza",Vector3.RIGHT,clampf(_vertical*.016,-.12,.12)*_aire)
	for i in 6:
		_rotar("Cola%d"%i,Vector3.UP,sin(_ritmo-i*.65)*balanceo_cola*(.18+_esfuerzo+(.9 if nadando else 0)))
	var arma: ArmaDelGuerrero
	for hijo in _torso.get_children():
		if hijo is ArmaDelGuerrero:
			arma = hijo
			break
	if arma != null:
		arma.visible = not nadando
	for sufijo: String in ["Derecho","Izquierdo"]:
		var brazo: Node3D = _brazo_derecho if sufijo == "Derecho" else _brazo_izquierdo
		if arma == null or nadando:
			var lado := 1.0 if sufijo == "Derecho" else -1.0
			brazo.scale = Vector3.ONE
			brazo.rotation = Vector3(sin(_fase_de_paso+lado)*.15*_esfuerzo+golpe_de_combate+guardia_de_combate,0,lado*.05)
			if nadando:
				brazo.rotation = Vector3(sin(_ritmo+lado)*.55,0,lado*.45)
		_resolver_brazo(sufijo,(brazo.get_node("Mano") as Node3D).global_position)
	_proximo_parpadeo -= delta
	_ojos.visible = _proximo_parpadeo > 0
	for ojo in _ojos_visuales:
		ojo.visible = _ojos.visible
	if _proximo_parpadeo < -.09:
		_proximo_parpadeo = randf_range(2,5)

func _rotar(nombre: String,eje: Vector3,angulo: float) -> void:
	if not _huesos.has(nombre):
		return
	var indice := _huesos[nombre]
	var eje_esqueleto := esqueleto.global_basis.orthonormalized().inverse()*(_giro.global_basis.orthonormalized()*eje)
	var eje_hueso := _reposos[indice].basis.orthonormalized().inverse()*eje_esqueleto
	esqueleto.set_bone_pose_rotation(indice,esqueleto.get_bone_rest(indice).basis.get_rotation_quaternion()*Quaternion(eje_hueso.normalized(),angulo))

func _resolver_brazo(sufijo: String,objetivo: Vector3) -> void:
	var superior := _huesos["Brazo"+sufijo]
	var inferior := _huesos["Antebrazo"+sufijo]
	var mano := _huesos["Mano"+sufijo]
	var hombro := esqueleto.global_transform*esqueleto.get_bone_global_pose(superior).origin
	var largo_a := esqueleto.to_global(_reposos[superior].origin).distance_to(esqueleto.to_global(_reposos[inferior].origin))
	var largo_b := esqueleto.to_global(_reposos[inferior].origin).distance_to(esqueleto.to_global(_reposos[mano].origin))
	var extension := clampf(hombro.distance_to(objetivo)/(largo_a+largo_b-.005),1,estiramiento_maximo)
	for indice in [inferior,mano]:
		var reposo := esqueleto.get_bone_rest(indice)
		esqueleto.set_bone_pose_position(indice,reposo.origin*extension)
	largo_a *= extension
	largo_b *= extension
	var distancia := clampf(hombro.distance_to(objetivo),.01,largo_a+largo_b-.002)
	var direccion := hombro.direction_to(objetivo)
	var lado := 1.0 if sufijo == "Derecho" else -1.0
	var polo := _giro.global_basis.orthonormalized()*Vector3(lado*apertura_codo,-.30,.60)
	polo = polo.slide(direccion).normalized()
	var avance := (largo_a*largo_a-largo_b*largo_b+distancia*distancia)/(2*distancia)
	var codo := hombro+direccion*avance+polo*sqrt(maxf(0,largo_a*largo_a-avance*avance))
	_apuntar_hueso(superior,codo)
	_apuntar_hueso(inferior,hombro+direccion*distancia)

func _apuntar_hueso(indice: int,destino: Vector3) -> void:
	var global_actual := esqueleto.get_bone_global_pose(indice)
	var destino_local := esqueleto.to_local(destino)
	var direccion := (destino_local-global_actual.origin).normalized()
	var cambio := Quaternion(global_actual.basis.y.normalized(),direccion)
	var nueva := Basis(cambio)*global_actual.basis.orthonormalized()
	var padre := esqueleto.get_bone_parent(indice)
	var base_padre := esqueleto.get_bone_global_pose(padre).basis.orthonormalized() if padre >= 0 else Basis.IDENTITY
	var local := base_padre.inverse()*nueva
	esqueleto.set_bone_pose_rotation(indice,local.get_rotation_quaternion().normalized())
