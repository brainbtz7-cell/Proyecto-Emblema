extends Resource
## Colisiones exactas de patios/galerías; no reemplaza su decoración ni los muros físicos.
@export var formas: Dictionary[String,ConcavePolygonShape3D]={}
@export var fuentes: Dictionary[String,String]={}
@export var puntos_calzada: Dictionary[String,PackedVector3Array]={}
@export var firmas_calzada: Dictionary[String,String]={}
@export var generador_calzada: String
var _validaciones: Dictionary[String,bool]={}

func para_edificio(modelo: String,clave: String) -> ConcavePolygonShape3D:
	if not _validaciones.has(modelo):_validaciones[modelo]=FileAccess.file_exists(modelo) and fuentes.get(modelo,"")==FileAccess.get_sha256(modelo)
	return formas.get(clave) if _validaciones[modelo] else null

func calzada_para(id: String,datos: Dictionary) -> PackedVector3Array:
	var ruta:="res://mundo/riscabruna_ciudad/distrito_urbano.gd"
	if not FileAccess.file_exists(ruta) or generador_calzada!=FileAccess.get_file_as_string(ruta).replace("\r\n","\n").sha256_text():return PackedVector3Array()
	return puntos_calzada.get(id,PackedVector3Array()) if firmas_calzada.get(id,"")==JSON.stringify(datos).sha256_text() else PackedVector3Array()
