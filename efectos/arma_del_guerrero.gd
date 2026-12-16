class_name ArmaDelGuerrero
extends Node3D
## Ajusta ambas manos al arma visual del Guerrero.

enum Postura { REPOSO, GUARDIA, INSIGNIA, PALANCA, COMBINADA, CARGA, CARGA_BAJA, ESTOCADA, ESTOCADA_BAJA, TRIDENTE, CARGA_TRIDENTE, EMPUJE_TRIDENTE, EMPUJE_BAJO_TRIDENTE, PESADA, ALZAR, GANCHO, BUEY, ESCORPION, CAIMAN, TIGRE }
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
	Postura.TRIDENTE: [Vector3(.36,.07,.14), Vector3(-.10,.29,-.37)],
	Postura.CARGA_TRIDENTE: [Vector3(.34,.045,.27), Vector3(-.23,.24,-.12)],
	Postura.EMPUJE_TRIDENTE: [Vector3(.02,.27,-.11), Vector3(.02,.22,-.56)],
	Postura.EMPUJE_BAJO_TRIDENTE: [Vector3(.03,.22,-.11), Vector3(.03,.13,-.58)],
	Postura.PESADA: [Vector3(.29,.17,-.20), Vector3(.09,.34,-.34)],
	Postura.ALZAR: [Vector3(.40,.54,-.12), Vector3(.28,.77,-.14)],
	Postura.GANCHO: [Vector3(.30,.21,.19), Vector3(.14,.37,-.10)],
	Postura.BUEY: [Vector3(.35,.18,-.34), Vector3(-.28,.31,-.40)],
	Postura.ESCORPION: [Vector3(.35,.37,.19), Vector3(.10,.51,-.18)],
	Postura.CAIMAN: [Vector3(.29,-.02,.12), Vector3(-.08,.03,-.46)],
	Postura.TIGRE: [Vector3(.29,.27,.12), Vector3(-.06,.29,-.36)],
}
const ARMAS := {
	"war_spear": "Lanza de guerra",
	"trident": "Tridente",
	"greatsword": "Mandoble",
	"war_axe": "Hacha de guerra",
	"shortsword_dagger": "Espada corta y daga",
	"dual_daggers": "Dos dagas",
	"whip": "Látigo",
	"bow": "Arco",
}
const ALCANCE_VISUAL := 2.02

## Identificador del arma para reconstruir el agarre de una copia.
@export var id := "war_spear"
## Si está guardada, no se dibuja ni obliga a las manos a seguir sus agarres.
@export var en_manos := true:
	set(valor):
		en_manos = valor
		visible = valor
		set_process(valor)
## Ajuste de ambas empuñaduras al volumen del modelo, sin modificar las poses base.
@export var desplazamiento_visual := Vector3.ZERO
## Separación adicional al alzar las manos; se usa sólo en modelos con ajuste visual.
@export var margen_en_alto := .12
## Catálogo intercambiable; si falta una pieza se conserva su geometría temporal.
@export var catalogo_visual: Resource = preload("res://objetos/modelos/armas/catalogo_meshy.tres")
var derecha: Node3D
var izquierda: Node3D
var punto_derecho: Vector3
var punto_izquierdo: Vector3
var _mano_derecha: Vector3
var _mano_izquierda: Vector3
var _postura: Tween
var _filo := Vector3.ZERO
var _escudo: Node3D
var _eje_maza := Vector3.UP
var _escudo_alzado := false
var _cetro_alzado := false
var _daga: Node3D
var latigo: LatigoDelDomador
var arco: Node3D
var _figura: FiguraKlaimyr
var pose_actual := Postura.REPOSO

func _ready() -> void:
	if doble() and _daga==null:_daga=get_node_or_null("DagaIzquierda") as Node3D
	if derecha == null:
		var torso := get_parent()
		derecha = torso.get_node("BrazoDerecho")
		izquierda = torso.get_node("BrazoIzquierdo")
		_mano_derecha = _mano_neutra(derecha)
		_mano_izquierda = _mano_neutra(izquierda)
		colocar(reposo())

func instalar(figura: FiguraKlaimyr, arma := "war_spear") -> void:
	_figura = figura
	id = arma
	if figura.has_method("ajuste_de_agarres"):desplazamiento_visual = figura.call("ajuste_de_agarres")
	var torso: Node3D = figura.get_node("Inclinacion/Giro/Torso")
	derecha = torso.get_node("BrazoDerecho")
	izquierda = torso.get_node("BrazoIzquierdo")
	derecha.get_node("Tridente").hide()
	_mano_derecha = _mano_neutra(derecha)
	_mano_izquierda = _mano_neutra(izquierda)
	name = str(ARMAS.get(id,"Cetro y escudo" if id=="scepter_shield" else "Maza y escudo")).replace(" ", "")
	torso.add_child(self)
	_construir()
	if catalogo_visual != null:catalogo_visual.montar(self)
	colocar(reposo())

func pesada() -> bool:
	return id in ["greatsword", "war_axe", "mace_shield"]

func con_escudo() -> bool:return id in ["mace_shield","scepter_shield"]
func doble() -> bool:return id in ["shortsword_dagger","dual_daggers"]

func reposo() -> Postura:
	if id == "trident":
		return Postura.TRIDENTE
	return Postura.PESADA if pesada() else Postura.REPOSO

func alcance() -> float:
	if id=="bow":return 1.30
	if id=="whip":return 1.9
	if id=="scepter_shield":return 1.48
	if id=="dual_daggers":return .48
	if doble():return .72
	if con_escudo():return .82
	if id == "greatsword":
		return .93
	if id == "war_axe":
		return 1.31
	return ALCANCE_VISUAL

func _process(_delta: float) -> void:
	# La figura Meshy ya ordena pose, separación y agarre antes de resolver las manos.
	if is_instance_valid(_figura) and _figura.has_method("ajustar_recorrido_equipo"):return
	_aplicar()

func colocar(pose: Postura, segundos := 0.0) -> void:
	if pose!=reposo() and is_instance_valid(_figura) and _figura.has_method("liberar_portado_para_accion"):
		if _figura.call("liberar_portado_para_accion",self):capturar_agarres_actuales()
	pose_actual = pose
	if pose == Postura.PESADA and id in ["greatsword","war_axe"] and is_instance_valid(_figura) and _figura.has_method("agarres_pesados_en_reposo"):
		var bajos: Array[Vector3] = _figura.call("agarres_pesados_en_reposo",id)
		_colocar_agarres(bajos[0],bajos[1],Vector3.ZERO,segundos)
		return
	if id=="bow":
		var mano_arco:=Vector3(-.26,.24,-.36)
		var mano_cuerda:=Vector3(.23,.16,-.16)
		if pose==Postura.CARGA:
			mano_arco=Vector3(-.06,.43,-.67);mano_cuerda=Vector3(-.06,.43,-.22)
		elif pose==Postura.ESTOCADA:
			mano_arco=Vector3(-.06,.43,-.67);mano_cuerda=Vector3(-.06,.43,-.48)
		elif pose==Postura.GUARDIA:
			mano_arco=Vector3(-.25,.38,-.47);mano_cuerda=Vector3(.23,.36,-.29)
		_colocar_agarres(mano_cuerda,mano_arco,Vector3.ZERO,segundos)
		return
	if id=="whip":
		var agarre := Vector3(.36,.14,-.23)
		if pose==Postura.CARGA:agarre=Vector3(.46,.45,.08)
		elif pose==Postura.ESTOCADA:agarre=Vector3(.16,.32,-.57)
		elif pose==Postura.GUARDIA:agarre=Vector3(.34,.38,-.35)
		_colocar_agarres(agarre,Vector3(-.35,.18,-.15),Vector3.ZERO,segundos)
		return
	if doble():
		var r:=Vector3(.32,.20,-.26)
		var l:=Vector3(-.31,.36,-.32)
		if pose in [Postura.GUARDIA,Postura.INSIGNIA]:
			r=Vector3(.17,.52,-.44);l=Vector3(-.18,.44,-.48)
		elif pose==Postura.CARGA:
			r=Vector3(.43,.38,-.16);l=Vector3(-.30,.42,-.37)
		elif pose==Postura.ESTOCADA:
			r=Vector3(.06,.30,-.63);l=Vector3(-.31,.35,-.43)
		elif id=="dual_daggers" and pose==Postura.ESTOCADA_BAJA:
			r=Vector3(.30,.25,-.34);l=Vector3(-.04,.30,-.62)
		_colocar_agarres(r,l,Vector3.ZERO,segundos)
		return
	if con_escudo():_escudo_alzado = pose in [Postura.GUARDIA,Postura.INSIGNIA]
	_cetro_alzado=id=="scepter_shield" and pose==Postura.INSIGNIA
	var agarres: Array = EMPUNADURAS[pose]
	_colocar_agarres(agarres[0], agarres[1], Vector3.ZERO, segundos)

func orientar_corte(centro: Vector3, eje: Vector3, filo: Vector3, segundos := 0.0) -> void:
	var mitad := eje * (.17 if id == "war_axe" else .13)
	_colocar_agarres(centro - mitad, centro + mitad, filo, segundos)

func _colocar_agarres(posterior: Vector3, delantero: Vector3, filo: Vector3, segundos: float) -> void:
	if con_escudo():
		_eje_maza = (delantero-posterior).normalized()
		if filo.is_zero_approx():posterior = Vector3(.38,.14,-.28)
		if id=="scepter_shield":
			_eje_maza=Vector3(.1,.98,-.16).normalized()
			if _cetro_alzado:posterior=Vector3(.38,.34,-.35)
		delantero = Vector3(-.32,.43,-.48) if _escudo_alzado else Vector3(-.39,.25,-.32)
	if _postura != null:
		_postura.kill()
		_postura = null
	if segundos <= 0:
		punto_derecho = posterior
		punto_izquierdo = delantero
		_filo = filo
		_aplicar()
		return
	_postura = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_postura.tween_property(self, "punto_derecho", posterior, segundos)
	_postura.tween_property(self, "punto_izquierdo", delantero, segundos)
	_postura.tween_property(self, "_filo", filo, segundos)

func _aplicar() -> void:
	if is_instance_valid(_figura) and _figura.has_method("arma_desde_animacion"):
		if _figura.call("arma_desde_animacion",self):return
	var ajuste := desplazamiento_visual
	if not ajuste.is_zero_approx():ajuste.z -= margen_en_alto*smoothstep(.45,.70,maxf(punto_derecho.y,punto_izquierdo.y))
	_apuntar_brazo(derecha, _mano_derecha, punto_derecho+ajuste)
	_apuntar_brazo(izquierda, _mano_izquierda, punto_izquierdo+ajuste)
	position = punto_derecho+ajuste
	if id=="bow":
		position=punto_izquierdo+ajuste
		quaternion=Quaternion.IDENTITY
		if is_instance_valid(arco):arco.punto_de_tiro=punto_derecho-punto_izquierdo
		return
	if id=="whip":
		quaternion=Quaternion(Vector3.UP,Vector3(.10,.98,-.16).normalized())
		return
	if doble():
		quaternion=Quaternion(Vector3.UP,Vector3(.12,.60,-.79).normalized())
		if is_instance_valid(_daga):
			var base_daga:=Basis(Quaternion(Vector3.UP,Vector3(-.15,.87,-.47).normalized()))
			_daga.transform=transform.affine_inverse()*Transform3D(base_daga,punto_izquierdo+ajuste)
		return
	if con_escudo():
		quaternion = Quaternion(Vector3.UP,_eje_maza)
		if is_instance_valid(_escudo):
			_escudo.transform = transform.affine_inverse()*Transform3D(Basis.IDENTITY,punto_izquierdo+ajuste+Vector3(0,0,-.12))
		return
	var eje := (punto_izquierdo - punto_derecho).normalized()
	var perpendicular := _filo.slide(eje)
	var giro_neutro := Quaternion(Vector3.UP, eje)
	if pesada():
		giro_neutro *= Quaternion(Vector3.UP, -.45)
	if perpendicular.length_squared() > .0001:
		var filo := perpendicular.normalized()
		var giro_de_corte := Basis(filo, eje, filo.cross(eje)).get_rotation_quaternion()
		quaternion = giro_neutro.slerp(giro_de_corte, minf(_filo.length(), 1.0))
	else:
		quaternion = giro_neutro

func _apuntar_brazo(brazo: Node3D, mano: Vector3, agarre: Vector3) -> void:
	# Portar modifica el proxy de la palma; cada pose parte otra vez del montaje original.
	var palma := brazo.get_node_or_null("Mano") as Node3D
	if palma != null:palma.position = mano
	var hacia := agarre - brazo.position
	brazo.quaternion = Quaternion(mano.normalized(), hacia.normalized())
	brazo.scale = Vector3.ONE * hacia.length() / mano.length()

func _mano_neutra(brazo: Node3D) -> Vector3:
	var mano := brazo.get_node("Mano") as Node3D
	# Se conserva también al cambiar de arma en marcha o duplicar el modelo para la arena.
	if not mano.has_meta("agarre_neutro"):mano.set_meta("agarre_neutro",mano.position)
	return mano.get_meta("agarre_neutro") as Vector3

## Conserva el acople entre palma y objeto al acompañar una animación de marcha.
func portar(derecho: Transform3D,izquierdo: Transform3D,base_derecha: Transform3D,base_izquierda: Transform3D,eje_largo: Vector3,separacion_larga: float,elevacion_larga: float,mezcla: float,eje_corto := Vector3.UP,eje_hoja := Vector3.DOWN) -> Array[Transform3D]:
	var anterior := global_transform
	var secundaria: Node3D = _escudo if con_escudo() else _daga if doble() else null
	var anterior_secundaria := secundaria.global_transform if is_instance_valid(secundaria) else Transform3D.IDENTITY
	if id == "bow":
		# El arco y el escudo permanecen verticales aunque rote la palma del clip sin equipo.
		izquierdo.basis = base_izquierda.basis
		global_transform = izquierdo*base_izquierda.affine_inverse()*anterior
		# En marcha la cuerda permanece suelta: la mano libre no está disparando.
		if is_instance_valid(arco):arco.punto_de_tiro = Vector3(0,0,.18)
	elif not con_escudo() and not doble() and id != "whip":
		# El apoyo sigue sobre el asta/mango; no obliga a extender el otro brazo hacia delante.
		derecho.origin.y += elevacion_larga*mezcla
		var eje := anterior.basis.y.normalized().slerp(eje_largo.normalized(),mezcla).normalized()
		var giro := Basis(Quaternion(anterior.basis.y.normalized(),eje))
		var cambio := Transform3D(giro,derecho.origin-giro*base_derecha.origin)
		global_transform = cambio*anterior
		derecho = cambio*base_derecha
		izquierdo = cambio*base_izquierda
		izquierdo.origin = derecho.origin+eje*lerpf(base_derecha.origin.distance_to(base_izquierda.origin),separacion_larga,mezcla)
	else:
		var hacia := eje_hoja if doble() or id == "mace_shield" else eje_corto
		var eje := anterior.basis.y.normalized().slerp(hacia.normalized(),mezcla).normalized()
		var giro := Basis(Quaternion(anterior.basis.y.normalized(),eje))
		derecho.basis = giro*base_derecha.basis
		var cambio := Transform3D(giro,derecho.origin-giro*base_derecha.origin)
		global_transform = cambio*anterior
	if is_instance_valid(secundaria):
		if con_escudo():izquierdo.basis = base_izquierda.basis
		else:
			var eje := anterior_secundaria.basis.y.normalized().slerp(eje_hoja.normalized(),mezcla).normalized()
			izquierdo.basis = Basis(Quaternion(anterior_secundaria.basis.y.normalized(),eje))*base_izquierda.basis
		secundaria.global_transform = izquierdo*base_izquierda.affine_inverse()*anterior_secundaria
	(derecha.get_node("Mano") as Node3D).global_position = derecho.origin
	(izquierda.get_node("Mano") as Node3D).global_position = izquierdo.origin
	return [derecho,izquierdo]

func eje_de_agarre(sufijo: String) -> Vector3:
	if doble() and sufijo=="Izquierdo" and is_instance_valid(_daga):return _daga.global_basis.y.normalized()
	return _escudo.global_basis.y.normalized() if con_escudo() and sufijo == "Izquierdo" and is_instance_valid(_escudo) else global_basis.y.normalized()

## Punto de partida visible para preparar o recuperar una acción, conservando ambas palmas.
func capturar_agarres_actuales() -> void:
	var torso := get_parent() as Node3D
	var posterior := torso.to_local((derecha.get_node("Mano") as Node3D).global_position)
	var delantero := torso.to_local((izquierda.get_node("Mano") as Node3D).global_position)
	var ajuste := desplazamiento_visual
	if not ajuste.is_zero_approx():ajuste.z -= margen_en_alto*smoothstep(.45,.70,maxf(posterior.y,delantero.y)-ajuste.y)
	punto_derecho = posterior-ajuste
	punto_izquierdo = delantero-ajuste
	_filo = torso.global_basis.orthonormalized().inverse()*global_basis.x.normalized()

func recuperar_desde_pose_actual(segundos: float) -> void:
	capturar_agarres_actuales()
	colocar(reposo(),segundos)

func _construir() -> void:
	if id=="bow":
		arco=load("res://efectos/arco_del_cazador.gd").new()
		arco.name="ArcoDeMadera"
		add_child(arco)
		return
	if id=="whip":
		latigo=LatigoDelDomador.new()
		latigo.name="Latigo"
		add_child(latigo)
		return
	var metal := Color("b9c8c2")
	var laton := Color("ac8456")
	var cuero := Color("453530")
	if doble():
		if id=="dual_daggers":
			_cilindro("EmpunaduraDagaDerecha",-.08,.16,.029,cuero,.029)
			_bloque("GuardaDagaDerecha",Vector3(0,.085,0),Vector3(.14,.035,.048),laton)
			_bloque("HojaDagaDerecha",Vector3(0,.22,0),Vector3(.075,.24,.024),metal)
			_cilindro("PuntaDagaDerecha",.34,.10,.040,metal,0)
		else:
			_cilindro("EmpunaduraEspada",-.10,.20,.035,cuero,.035)
			_bloque("GuardaEspada",Vector3(0,.11,0),Vector3(.20,.042,.055),laton)
			_bloque("HojaEspadaCorta",Vector3(0,.36,0),Vector3(.105,.47,.025),metal)
			_cilindro("PuntaEspadaCorta",.59,.13,.056,metal,0).scale.z=.25
		_daga=Node3D.new()
		_daga.name="DagaIzquierda"
		add_child(_daga)
		var piezas: Array[MeshInstance3D]=[]
		piezas.append(_cilindro("EmpunaduraDaga",-.08,.16,.029,cuero,.029))
		piezas.append(_bloque("GuardaDaga",Vector3(0,.085,0),Vector3(.14,.035,.048),laton))
		piezas.append(_bloque("HojaDaga",Vector3(0,.22,0),Vector3(.075,.24,.024),metal))
		piezas.append(_cilindro("PuntaDaga",.34,.10,.040,metal,0))
		for pieza in piezas:pieza.reparent(_daga,false)
		return
	if con_escudo():
		if id=="scepter_shield":
			_cilindro("Mango",-.42,1.64,.027,Color("744427"),.027)
			_cilindro("Pomo",-.46,.07,.043,laton,.043)
			_cilindro("CoronaDelCetro",1.19,.09,.065,laton,.080)
			var cristal:=_bloque("CristalDelCetro",Vector3(0,1.37,0),Vector3(.12,.22,.12),Color("8abfd1"))
			cristal.rotation_degrees.y=45
			var punta:=Marker3D.new()
			punta.name="SalidaMagica"
			punta.position.y=1.48
			add_child(punta)
		else:
			_cilindro("Mango",-.15,.60,.035,Color("744427"),.035)
			_cilindro("Pomo",-.20,.09,.06,laton,.06)
			_cilindro("CabezaDeMaza",.43,.24,.13,metal,.12)
			for i in 6:
				var aleta := _bloque("Aleta%d"%i,Vector3(0,.56,0),Vector3(.33,.23,.035),metal)
				aleta.rotation.y = i*PI/3
		_escudo = Node3D.new()
		_escudo.name = "EscudoGrande"
		add_child(_escudo)
		var piezas: Array[MeshInstance3D] = []
		piezas.append(_bloque("TablaEscudo",Vector3.ZERO,Vector3(.51,.69,.07),Color("674b36")))
		piezas.append(_bloque("RefuerzoCentral",Vector3(0,0,-.05),Vector3(.08,.65,.035),laton))
		var maneral := _cilindro("ManeralEscudo",-.09,.18,.024,cuero,.024)
		maneral.position.z = .12
		piezas.append(maneral)
		for lado in [-1,1]:
			piezas.append(_bloque("SoporteManeral%d"%lado,Vector3(0,lado*.09,.075),Vector3(.045,.04,.09),laton))
		for lado in [-1,1]:
			piezas.append(_bloque("Borde%d"%lado,Vector3(lado*.25,0,-.01),Vector3(.035,.70,.08),metal))
			piezas.append(_bloque("Ribete%d"%lado,Vector3(0,lado*.34,-.01),Vector3(.51,.035,.08),metal))
		for pieza in piezas:pieza.reparent(_escudo,false)
		return
	if pesada():
		_cilindro("Empunadura", -.15, .44, .04, cuero, .04)
		_cilindro("Pomo", -.21, .09, .064, laton, .055)
		if id == "greatsword":
			_bloque("Guarda", Vector3(0,.29,0), Vector3(.35,.078,.075), laton)
			_bloque("Hoja", Vector3(0,.66,0), Vector3(.18,.69,.04), metal)
			_cilindro("Punta", 1.0, .23, .10, metal, .0).scale.z = .28
		else:
			_cilindro("AstaDeHacha", -.12, 1.27, .036, Color("744427"), .032)
			_bloque("OjoDelHacha", Vector3(0,.98,0), Vector3(.18,.23,.105), laton)
			_bloque("HojaDeHacha", Vector3(.18,1.0,0), Vector3(.33,.34,.067), metal).rotation.z = -.22
			_bloque("FiloDelHacha", Vector3(.35,1.01,0), Vector3(.065,.43,.047), metal.lightened(.2)).rotation.z = -.22
		return
	_cilindro("Asta", -.65, 2.0, .024, Color("744427"), .024)
	_cilindro("EmpunaduraPosterior", -.11, .28, .037, cuero, .037)
	_cilindro("EmpunaduraDelantera", .26, .40, .031, Color("694b3b"), .031)
	_cilindro("Casquillo", 1.29, .18, .041, laton, .034)
	_cilindro("Contrapeso", -.69, .12, .031, laton, .031)
	if id == "trident":
		_bloque("Travesano", Vector3(0,1.43,0), Vector3(.37,.055,.06), metal)
		for i in 3:
			var alto := .31 if i == 1 else .24
			var punta := _cilindro("Diente%d" % i, 1.43, alto, .043, metal, .0)
			punta.position.x = (i - 1) * .16
			punta.scale.z = .55
	else:
		_cilindro("Hoja", 1.45, .31, .077, metal, .0).scale.z = .40

func _bloque(nombre: String, centro: Vector3, medidas: Vector3, color: Color) -> MeshInstance3D:
	var forma := BoxMesh.new()
	forma.size = medidas
	return _malla(nombre, forma, centro, color)

func _cilindro(nombre: String, base: float, alto: float, radio: float, color: Color, radio_superior: float) -> MeshInstance3D:
	var forma := CylinderMesh.new()
	forma.radial_segments = 6
	forma.rings = 0
	forma.height = alto
	forma.bottom_radius = radio
	forma.top_radius = radio_superior
	return _malla(nombre, forma, Vector3(0, base + alto * .5, 0), color)

func _malla(nombre: String, forma: Mesh, centro: Vector3, color: Color) -> MeshInstance3D:
	var pieza := MeshInstance3D.new()
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/toon.gdshader")
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("luz_propia", .18)
	pieza.name = nombre
	pieza.mesh = forma
	pieza.material_override = material
	add_child(pieza)
	pieza.position = centro
	return pieza
