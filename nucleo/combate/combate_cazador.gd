extends RefCounted
## Estado exclusivo de esta pelea, sin referencias al actor para evitar ciclos de memoria.
var kit: Resource=preload("res://nucleo/combate/kit_cazador_prueba.tres")
var mira_hasta := 0
var protegido := false

func restante(actor) -> int:return maxi(0,mira_hasta-actor.turno)
func pulso(actor) -> bool:
	for pasiva: Dictionary in actor.datos.get("passives",[]):
		if pasiva.get("id","")=="pulso_cazador":return true
	return false
func ajustes(actor,id: String) -> Dictionary:
	return {"ataque":(kit.precision_acecho if id=="disparo_acecho" else 0)+(kit.precision_mira if restante(actor)>0 else 0),"penetracion":kit.penetracion if id=="flecha_perforante" else 0}
func factor(actor,id: String) -> float:
	return float(kit.factores.get(id,1.0))*(1.0+kit.bonus_pulso if restante(actor)>0 and pulso(actor) else 1.0)
func consumir_proteccion(actor) -> void:
	if protegido:actor.ventaja_defensa-=kit.ventaja_repliegue
	protegido=false
func iniciar_turno(actor) -> void:consumir_proteccion(actor)
func recibir(actor) -> void:consumir_proteccion(actor)
func despues_ataque(actor,rival,impacto: bool,id: String) -> Array[String]:
	mira_hasta=0 # Se consume al intentar; el Acecho que impacta puede renovar una nueva marca.
	var efectos: Array[String]=[]
	if id=="disparo_repliegue":
		if not protegido:actor.ventaja_defensa+=kit.ventaja_repliegue
		protegido=true
		efectos.append("Ventaja defensiva al próximo ataque")
	if not impacto or rival.pv<=0:return efectos
	if id=="disparo_acecho":
		mira_hasta=actor.turno+kit.duracion_mira
		efectos.append("En la mira")
	if id=="flecha_desgarradora":
		if "sangrado" in rival.datos.get("inmunidades",[]):efectos.append("Inmune a Sangrado")
		else:
			rival.sangrado_dano=maxi(rival.sangrado_dano if rival.sangrado_restante>0 else 0,kit.sangrado)
			rival.sangrado_restante=maxi(rival.sangrado_restante,kit.duracion_sangrado)
			efectos.append("Sangrado")
	return efectos
func resumen(actor) -> String:
	return "En la mira · próximo disparo +%d Ataque%s"%[kit.precision_mira," y Pulso" if pulso(actor) else ""] if restante(actor)>0 else "Disparo de Acecho · seguimiento disponible"
