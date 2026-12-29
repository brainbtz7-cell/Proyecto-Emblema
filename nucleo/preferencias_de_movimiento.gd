extends RefCounted
## Preferencia del perfil, compartida entre la portada, la pausa y el prólogo.
const ARCHIVO := "user://movimiento.cfg"
static var _configuracion: ConfigFile

static func nadar_al_acelerar() -> bool:
	return _leer().get_value("kharzun","nadar_al_acelerar",true) == true

static func guardar_nado(nadar: bool) -> Error:
	var configuracion := _leer()
	var anterior := nadar_al_acelerar()
	configuracion.set_value("kharzun","nadar_al_acelerar",nadar)
	var resultado := configuracion.save(ARCHIVO)
	if resultado != OK:
		configuracion.set_value("kharzun","nadar_al_acelerar",anterior)
	return resultado

static func _leer() -> ConfigFile:
	if _configuracion == null:
		_configuracion = ConfigFile.new()
		_configuracion.load(ARCHIVO)
	return _configuracion
