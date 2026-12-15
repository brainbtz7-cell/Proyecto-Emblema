class_name FiguraPortavoz
extends FiguraKlaimyr
## Portavoz bípedo: reutiliza Figura y las empuñaduras del Guerrero sobre un esqueleto.
@export_group("Portavoz jugable")
## Movimiento lateral de cada tramo de cola.
@export var balanceo_cola := .085
## Apertura lateral del codo al seguir una empuñadura.
@export var apertura_codo := .60
## El codo se resuelve delante del torso para que el antebrazo no lo atraviese.
@export var avance_codo := -.40
## Espacio visual delante del peto para manos y arma; no cambia alcance ni daño.
@export var separacion_arma_del_torso := .13
## Margen visual para alcanzar las empuñaduras existentes, sin cambiar alcance de combate.
@export var estiramiento_maximo := 1.6
## Recorrido del pie durante apoyo/recuperación, sin cambiar velocidad del jugador.
@export var largo_paso := .38
## Altura del pie al recuperar el paso.
@export var altura_paso := .11
## Fase de marcha por metro recorrido.
@export var ritmo_pasos := 2.1
## Corrección máxima por desniveles bajo cada pie.
@export var ajuste_suelo := .22
## Centro de la palma, medido desde la muñeca en el espacio local del hueso.
@export var centro_agarre := Vector3(0,.14,-.035)
var _rapidez_visual := 0.0

var esqueleto: Skeleton3D
var _huesos: Dictionary[String,int] = {}
var _reposos: Dictionary[int,Transform3D] = {}
var _ojos_visuales: Array[MeshInstance3D] = []
## Estado visual copiable por inventario y arena; las reglas permanecen en EquipoJugador.
@export_storage var armaduras_visibles: Array[PiezaArmadura] = []
var equipo_visible: EquipoVisiblePortavoz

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
	# Una copia reconstruye sus montajes sobre su propio rig, sin señales al jugador original.
	var anterior := esqueleto.get_node_or_null("EquipoVisible")
	if anterior != null:anterior.free()
	equipo_visible = _crear_equipo_visible()
	equipo_visible.name = "EquipoVisible"
	equipo_visible.esqueleto = esqueleto
	esqueleto.add_child(equipo_visible)
	equipo_visible.aplicar(armaduras_visibles)

func _crear_equipo_visible() -> EquipoVisiblePortavoz:
	return EquipoVisiblePortavoz.new()

func mostrar_equipo(equipo: EquipoJugador) -> void:
	var nuevas: Array[PiezaArmadura] = []
	for id: String in equipo.equipados.values():
		if equipo.catalogo.has(id):nuevas.append(equipo.catalogo[id])
	armaduras_visibles = nuevas
	if is_instance_valid(equipo_visible):equipo_visible.aplicar(armaduras_visibles)

func ajuste_de_agarres() -> Vector3:
	return Vector3(0,0,-separacion_arma_del_torso)

func animar(delta: float,velocidad: Vector3,velocidad_maxima: float,en_el_suelo: bool,direccion: Vector3,carrera := 0.0) -> void:
	_rapidez_visual = Vector2(velocidad.x,velocidad.z).length()
	super.animar(delta,velocidad,velocidad_maxima,en_el_suelo,direccion,carrera)

func _process(delta: float) -> void:
	if esqueleto == null:
		return
	_tiempo += delta
	_ritmo += delta * (.8 + _esfuerzo * ritmo_de_cola * 3)
	_fase_de_paso += delta * _rapidez_visual * ritmo_pasos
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
		if nadando:
			_rotar("Muslo"+sufijo,Vector3.RIGHT,fase*.32)
			_rotar("Pierna"+sufijo,Vector3.RIGHT,.25+maxf(0,-fase)*.45)
		elif _aire > .20:
			_rotar("Muslo"+sufijo,Vector3.RIGHT,-.12*_aire)
			_rotar("Pierna"+sufijo,Vector3.RIGHT,.38*_aire)
		else:
			_resolver_pierna(sufijo)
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
		var objetivo := (brazo.get_node("Mano") as Node3D).global_position
		if arma != null and not nadando:
			_resolver_agarre(sufijo,objetivo,arma)
		else:
			_resolver_brazo(sufijo,objetivo)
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
	var lado := 1.0 if sufijo == "Derecho" else -1.0
	var polo := _giro.global_basis.orthonormalized()*Vector3(lado*apertura_codo,-.30,avance_codo)
	_resolver_cadena(superior,inferior,mano,objetivo,polo,estiramiento_maximo)

func punto_de_agarre(sufijo: String) -> Vector3:
	return esqueleto.to_global(esqueleto.get_bone_global_pose(_huesos["Mano"+sufijo])*centro_de_agarre(sufijo))

func centro_de_agarre(_sufijo: String) -> Vector3:
	return centro_agarre

func _resolver_agarre(sufijo: String,objetivo: Vector3,arma: Node3D) -> void:
	var mano := _huesos["Mano"+sufijo]
	var base_mundo := _base_de_agarre(sufijo,arma)
	var base_local := esqueleto.global_basis.orthonormalized().inverse()*base_mundo
	var muneca := objetivo-esqueleto.global_basis*(base_local*centro_de_agarre(sufijo))
	_resolver_brazo(sufijo,muneca)
	var padre := esqueleto.get_bone_parent(mano)
	var base_padre := esqueleto.get_bone_global_pose(padre).basis.orthonormalized()
	esqueleto.set_bone_pose_rotation(mano,(base_padre.inverse()*base_local).get_rotation_quaternion())

func _base_de_agarre(sufijo: String,arma: Node3D) -> Basis:
	var eje: Vector3 = arma.eje_de_agarre(sufijo) if arma.has_method("eje_de_agarre") else arma.global_basis.y.normalized()
	var frente := _giro.global_basis.z.normalized()
	var dedos := -frente.slide(eje).normalized()
	if dedos.length_squared()<.01:dedos = _giro.global_basis.x.slide(eje).normalized()
	return Basis(eje,dedos,eje.cross(dedos).normalized())

func _resolver_pierna(sufijo: String) -> void:
	var superior := _huesos["Muslo"+sufijo]
	var inferior := _huesos["Pierna"+sufijo]
	var pie := _huesos["Pie"+sufijo]
	var t := fposmod(_fase_de_paso+(PI if sufijo == "Izquierdo" else 0),TAU)/TAU
	var apoyo := .58
	var avance := lerpf(-.5,.5,t/apoyo) if t<apoyo else lerpf(.5,-.5,smoothstep(0,1,(t-apoyo)/(1-apoyo)))
	var levantar := 0.0 if t<apoyo else sin(PI*(t-apoyo)/(1-apoyo))*altura_paso
	var objetivo := esqueleto.to_global(_reposos[pie].origin)
	objetivo += _giro.global_basis.orthonormalized()*Vector3(0,0,avance*largo_paso*_esfuerzo)
	var tobillo := _reposos[pie].origin.y*esqueleto.global_basis.get_scale().y
	objetivo.y = global_position.y+tobillo+levantar*_esfuerzo
	var suelo := Suelo.altura_en(self,objetivo.x,objetivo.z)
	if not is_nan(suelo):objetivo.y += clampf(suelo-global_position.y,-ajuste_suelo,ajuste_suelo)
	var polo := _giro.global_basis.orthonormalized()*Vector3(0,0,-1)
	_resolver_cadena(superior,inferior,pie,objetivo,polo,1.04)
	# La planta conserva su orientación aunque la tibia gire al flexionar la rodilla.
	var padre := esqueleto.get_bone_parent(pie)
	var base_padre := esqueleto.get_bone_global_pose(padre).basis.orthonormalized()
	esqueleto.set_bone_pose_rotation(pie,(base_padre.inverse()*_reposos[pie].basis.orthonormalized()).get_rotation_quaternion())

func _resolver_cadena(superior: int,inferior: int,mano: int,objetivo: Vector3,polo: Vector3,maximo: float) -> void:
	var hombro := esqueleto.global_transform*esqueleto.get_bone_global_pose(superior).origin
	var largo_a := esqueleto.to_global(_reposos[superior].origin).distance_to(esqueleto.to_global(_reposos[inferior].origin))
	var largo_b := esqueleto.to_global(_reposos[inferior].origin).distance_to(esqueleto.to_global(_reposos[mano].origin))
	var extension := clampf(hombro.distance_to(objetivo)/(largo_a+largo_b-.005),1,maximo)
	for indice in [inferior,mano]:
		var reposo := esqueleto.get_bone_rest(indice)
		esqueleto.set_bone_pose_position(indice,reposo.origin*extension)
	largo_a *= extension
	largo_b *= extension
	var distancia := clampf(hombro.distance_to(objetivo),.01,largo_a+largo_b-.002)
	var direccion := hombro.direction_to(objetivo)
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
