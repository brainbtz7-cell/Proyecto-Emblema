class_name EstiloDelExplorador
extends EstiloConHitos
## Solo Domador tiene núcleo documentado. No ofrece Cazador con reglas inventadas.
var cacerias := CaceriasDelExplorador.new()

func _init() -> void:
	_estilo="domador"
	kit=load("res://nucleo/combate/kit_domador_prueba.tres")
	_arma="whip"

func nombre_clase() -> String:return "Explorador"
func a_diccionario() -> Dictionary:
	var datos := super.a_diccionario()
	datos["cacerias"]=cacerias.a_diccionario()
	return datos

func restaurar(datos: Dictionary) -> void:
	super.restaurar(datos)
	var progreso: Variant=datos.get("cacerias",{}) if datos.get("clase","")==nombre_clase() else {}
	cacerias.restaurar(progreso if progreso is Dictionary else {})

func aplicar_al_duelo(datos: Dictionary,nivel := 2) -> void:
	super.aplicar_al_duelo(datos,nivel)
	datos.player["vinculo_persecucion"]=cacerias.vinculo
	if cacerias.vinculo:
		datos.player.passives.append({"id":"vinculo_persecucion","label":kit.nombres()["vinculo_persecucion"],"descripcion":kit.descripcion("vinculo_persecucion")})
	var aprendidas := cacerias.ordenes_aprendidas(nivel)
	for i in KitDomador.ORDENES.size():
		var id: String=KitDomador.ORDENES[i]
		if id in aprendidas:datos.player.abilities.append(kit.habilidad(id,i+2))
