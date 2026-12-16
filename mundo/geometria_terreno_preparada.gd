extends Resource
## Resultado exacto del generador; no contiene personajes, misiones ni estado de partida.
@export var ajustes: Dictionary={}
@export var fuentes: Dictionary[String,String]={}
@export var alturas:=PackedFloat32Array()
@export var malla: ArrayMesh
@export var forma: ConcavePolygonShape3D
@export var extras: Dictionary={}
const DEPENDENCIAS: Array[String]=["res://mundo/salbruma/trazado_salbruma.gd","res://mundo/albor/distribucion_espacial.gd","res://mundo/albor/distribucion_espacial.tres"]

static func huella_fuente(ruta: String) -> String:
	return FileAccess.get_file_as_string(ruta).replace("\r\n","\n").sha256_text()

static func configuracion(nodo: Node3D) -> Dictionary:
	var datos:={"posicion_global":var_to_str(nodo.global_position)}
	for p: Dictionary in nodo.get_property_list():
		if not (p.usage&PROPERTY_USAGE_STORAGE and p.usage&PROPERTY_USAGE_SCRIPT_VARIABLE):continue
		if str(p.name) in ["material","geometria_preparada"]:continue
		var valor: Variant=nodo.get(p.name)
		if not valor is Object:datos[str(p.name)]=var_to_str(valor)
	var distribucion: Resource=nodo.get("distribucion")
	if distribucion:
		for p: Dictionary in distribucion.get_property_list():
			if p.usage&PROPERTY_USAGE_STORAGE and p.usage&PROPERTY_USAGE_SCRIPT_VARIABLE:datos["distribucion/"+str(p.name)]=var_to_str(distribucion.get(p.name))
	var nativo: Node=nodo.get("nativo")
	if nativo:
		var h:=HashingContext.new()
		h.start(HashingContext.HASH_SHA256)
		h.update(nativo.get("_alturas").to_byte_array())
		datos["relieve_nativo"]=h.finish().hex_encode()
	return datos

func registrar(nodo: Node3D) -> void:
	ajustes=configuracion(nodo)
	var guion: Script=nodo.get_script()
	while guion:
		fuentes[guion.resource_path]=huella_fuente(guion.resource_path)
		guion=guion.get_base_script()
	for ruta: String in DEPENDENCIAS:fuentes[ruta]=huella_fuente(ruta)

func sirve_para(nodo: Node3D) -> bool:
	if malla==null or forma==null or ajustes!=configuracion(nodo):return false
	# Ante una fuente distinta o no verificable se conserva el generador original.
	for ruta: String in fuentes:
		if not FileAccess.file_exists(ruta) or fuentes[ruta]!=huella_fuente(ruta):return false
	return true
