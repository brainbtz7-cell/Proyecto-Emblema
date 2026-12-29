extends RefCounted
## Montaje de escenas nativas con materiales y colisiones preparados; nunca importa FBX en el juego.
const ACABADO_DE_ROCA := preload("res://mundo/kharzun/cueva/acabado_de_roca.gd")
static func vector(valores: Array) -> Vector3:return Vector3(valores[0],valores[1],valores[2])
static func instancia(id: String,padre: Node3D,posicion: Vector3,giro: float,escala: Vector3) -> Node3D:
	var escena:=load("res://mundo/kharzun/modulos/preparados/"+id+".scn") as PackedScene
	var modelo:=escena.instantiate() as Node3D
	modelo.name=id.to_pascal_case()+str(padre.get_child_count());modelo.position=posicion;modelo.rotation.y=deg_to_rad(giro);modelo.scale=escala
	# La referencia conserva la plantilla y comparte mallas/texturas entre las instancias.
	modelo.set_meta("plantilla_modulo",escena);modelo.set_meta("modulo_kharzun",id);padre.add_child(modelo)
	for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):malla.set_meta("conservar_en_combate",true)
	return modelo
static func retirar_anterior(nodo: Node) -> void:
	if nodo is GeometryInstance3D:nodo.hide()
	for cuerpo: StaticBody3D in nodo.find_children("*","StaticBody3D",true,false):cuerpo.collision_layer=0
static func capital(ciudad: Node3D,ajustes: Resource,materiales: Dictionary) -> void:
	if ajustes==null or not ajustes.habilitados:return
	var d: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ajustes.distribucion))
	var fichas: Array=JSON.parse_string(FileAccess.get_file_as_string(ajustes.catalogo))
	var fachada: Dictionary=fichas.filter(func(f: Dictionary)->bool:return f.id=="fachada_capital")[0]
	for dato: Dictionary in d.fachadas:
		var edificio:=ciudad.get_node_or_null(NodePath(dato.edificio)) as Node3D
		if edificio==null:continue
		var factor: float=dato.altura/float(fachada.caja[4]);var fondo: float=fachada.caja[5]*factor
		var original:=edificio.get_node_or_null("Fachada")
		if original!=null:retirar_anterior(original)
		instancia("fachada_capital",edificio,Vector3(0,0,float(dato.frente)+fondo*.48),0,Vector3.ONE*factor)
		# El vano queda abierto hasta la puerta del viaje que ya existía en el muro del edificio.
		var puerta:=MeshInstance3D.new();puerta.name="PuertaTrasLaFachada";var caja:=BoxMesh.new();caja.size=Vector3(3.0,3.6,.06);puerta.mesh=caja;puerta.material_override=materiales.oscura;puerta.position=Vector3(0,1.8,float(dato.frente)+.04);edificio.add_child(puerta)
	var coliseo:=ciudad.get_node_or_null("Coliseo") as Node3D
	if coliseo==null:return
	for pieza: Node in coliseo.get_children():
		if str(pieza.name).begins_with("Jamba") or str(pieza.name).begins_with("Dintel"):retirar_anterior(pieza)
	var portico: Dictionary=fichas.filter(func(f: Dictionary)->bool:return f.id=="portico_coliseo")[0]
	instancia("portico_coliseo",coliseo,vector(d.coliseo.portico_posicion),d.coliseo.portico_giro,Vector3.ONE*(float(d.coliseo.portico_altura)/float(portico.caja[4])))
	var viejas:=coliseo.get_node_or_null("GradasAmpliadas")
	if viejas!=null:retirar_anterior(viejas)
	var escala:=vector(d.coliseo.escala_gradas)
	for grados: float in d.coliseo.sectores:
		var angulo:=deg_to_rad(grados);var radial:=Vector3(cos(angulo),0,sin(angulo))
		instancia("gradas_coliseo",coliseo,radial*float(d.coliseo.radio_gradas),-grados-90,escala)
	var publico:=coliseo.get_node_or_null("Espectadores")
	if publico!=null:
		for i in publico.get_child_count():
			var angulo:=deg_to_rad(float(d.coliseo.sectores[i%d.coliseo.sectores.size()]));var actor:=publico.get_child(i) as Node3D
			var radio: float=d.coliseo.radio_gradas-float(d.coliseo.asiento_z)*escala.z
			actor.position=Vector3(cos(angulo)*radio,float(d.coliseo.asiento_altura)*escala.y,sin(angulo)*radio);actor.look_at(coliseo.to_global(Vector3.ZERO))
	ciudad.set_meta("modulos_recibidos_instalados",true)
static func cueva(recinto: Node3D,ajustes: Resource,acabado: ACABADO_DE_ROCA) -> void:
	if ajustes==null or not ajustes.habilitados:return
	var d: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ajustes.distribucion))
	for dato: Dictionary in d.cueva.paredes:
		var tramo := instancia("pared_cueva",recinto,vector(dato.posicion),dato.giro,vector(dato.escala))
		acabado.aplicar(tramo)
		_solo_camara(tramo)
	for dato: Dictionary in d.cueva.bovedas:
		var tramo := instancia("boveda_cueva",recinto,vector(dato.posicion),dato.giro,vector(dato.escala))
		acabado.aplicar(tramo)
		_solo_camara(tramo)
		for malla: MeshInstance3D in tramo.find_children("*","MeshInstance3D",true,false):
			malla.set_meta("conservar_en_combate",false)
	recinto.set_meta("modulos_recibidos_instalados",true)

## La planta física ya delimita el camino. El relieve añadido solo retrae la cámara.
static func _solo_camara(modulo: Node3D) -> void:
	for cuerpo: StaticBody3D in modulo.find_children("*","StaticBody3D",true,false):
		cuerpo.collision_layer = 128
