extends Resource
## Sólo apariencia: las reglas de clase y los valores de combate siguen en sus catálogos.
@export var habilitado := true
@export var modelos: Dictionary[String,PackedScene] = {}
## Evita acero negro en zonas sin reflejos de entorno, conservando sus mapas PBR.
@export_range(0,1,.05) var metalicidad_maxima := .45
@export_range(0,1,.05) var rugosidad_minima := .60
var _materiales: Dictionary = {}

func montar(arma: ArmaDelGuerrero) -> void:
	if not habilitado:return
	var nombres := {"war_spear":"lanza","trident":"tridente","greatsword":"mandoble","war_axe":"hacha","mace_shield":"maza","scepter_shield":"vara","shortsword_dagger":"espada_corta","dual_daggers":"daga","whip":"mango_latigo","bow":"arco"}
	var nombre: String = nombres.get(arma.id,"")
	if not modelos.has(nombre):return
	if arma.id == "bow":
		for pieza in arma.arco.get_children():
			if pieza is MeshInstance3D and (pieza.name.begins_with("Pala") or pieza.name == "Empunadura"):pieza.hide()
		instanciar(nombre,arma.arco)
		var modelo := arma.arco.get_node("ModeloMeshy")
		for extremo: String in ["Superior","Inferior"]:
			var punto := modelo.find_child("Anclaje"+extremo,true,false) as Node3D
			if punto != null:arma.arco.set("extremo_"+extremo.to_lower(),arma.arco.to_local(punto.global_position))
		arma.arco.actualizar()
	elif arma.id == "whip":
		arma.latigo.get_node("MangoTemporal").hide()
		instanciar(nombre,arma.latigo)
	else:
		for pieza in arma.get_children():
			if pieza is MeshInstance3D:pieza.hide()
		instanciar(nombre,arma)
	if arma.con_escudo() and modelos.has("escudo"):
		for pieza in arma._escudo.get_children():
			if pieza is MeshInstance3D and not (pieza.name.begins_with("Maneral") or pieza.name.begins_with("SoporteManeral")):pieza.hide()
		instanciar("escudo",arma._escudo)
	if arma.doble() and modelos.has("daga"):
		for pieza in arma._daga.get_children():
			if pieza is MeshInstance3D:pieza.hide()
		instanciar("daga",arma._daga)
	# El visor de equipo y la arena construyen el mismo objeto que la exploración.
	arma.set_meta("modelo_meshy",nombre)

func instanciar(nombre: String,padre: Node3D) -> void:
	var modelo := modelos[nombre].instantiate() as Node3D
	modelo.name = "ModeloMeshy"
	padre.add_child(modelo)
	for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		for superficie in malla.mesh.get_surface_count():
			var original := malla.mesh.surface_get_material(superficie) as StandardMaterial3D
			if original == null:continue
			var clave := original.get_instance_id()
			if not _materiales.has(clave):
				var copia := original.duplicate() as StandardMaterial3D
				copia.metallic = minf(copia.metallic,metalicidad_maxima)
				copia.roughness = maxf(copia.roughness,rugosidad_minima)
				copia.get_rid()
				_materiales[clave] = copia
			var material: StandardMaterial3D = _materiales[clave]
			malla.set_surface_override_material(superficie,material)
