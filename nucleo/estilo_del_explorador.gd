class_name EstiloDelExplorador
extends EstiloConHitos
## Variantes fijas; cada una interpreta las mismas cacerías con sus propios premios.
var cacerias: CaceriasDelExplorador

func _init(variante := "domador") -> void:
	_estilo="cazador" if variante=="cazador" else "domador"
	kit=load("res://nucleo/combate/kit_cazador_prueba.tres" if _estilo=="cazador" else "res://nucleo/combate/kit_domador_prueba.tres")
	_arma=kit.arma().id
	cacerias=CaceriasDelExplorador.new(kit)

func nombre_clase() -> String:return "Explorador"
func a_diccionario() -> Dictionary:
	var datos := super.a_diccionario()
	datos["cacerias"]=cacerias.a_diccionario()
	return datos

func restaurar(datos: Dictionary) -> void:
	super.restaurar(datos)
	var progreso: Variant=datos.get("cacerias",{}) if datos.get("clase","")==nombre_clase() else {}
	if datos.get("estilo",_estilo)!=_estilo:progreso={}
	cacerias.restaurar(progreso if progreso is Dictionary else {})

func aplicar_al_duelo(datos: Dictionary,nivel := 2) -> void:
	super.aplicar_al_duelo(datos,nivel)
	if _estilo=="domador":
		datos.player.abilities=datos.player.abilities.filter(func(h: Dictionary) -> bool:return h.id!=kit.insignia())
	var aprendidas := cacerias.recompensas_aprendidas(nivel)
	datos.player["vinculo_persecucion"]="vinculo_persecucion" in aprendidas
	for id: String in kit.pasivas_caceria():
		if id in aprendidas:datos.player.passives.append({"id":id,"label":kit.nombres()[id],"descripcion":kit.descripcion(id)})
	var tecnicas: Array=kit.tecnicas_caceria()
	for i in tecnicas.size():
		var id: String=tecnicas[i]
		if id in aprendidas:datos.player.abilities.append(kit.habilidad(id,i+1 if _estilo=="domador" else i+2))
