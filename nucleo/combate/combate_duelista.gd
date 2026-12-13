class_name CombateDuelista
extends RefCounted
## Lecturas y Guardia pertenecen a este encuentro; se reinician incluso tras descansar/cargar.
var kit: KitDuelista = preload("res://nucleo/combate/kit_duelista_prueba.tres")
var lecturas := 0
var guardia := "apertura"
var cambio_usado := false
var parry_activo := false
var lectura_obtenida := false
var turno := 0
var ultimo_parry_exitoso := -2
var respuesta_hasta := 0
var ultimo_turno_respondido := -1
var finta_hasta := 0
var pasivas: Array[String] = []

func _init(datos: Dictionary = {}) -> void:
	guardia=kit.guardia_inicial
	if int(datos.get("level",1))>=3:
		for opcion: Dictionary in datos.get("passives",[]):
			if opcion.get("id","") in kit.pasivas():pasivas.append(str(opcion.id))
static func corresponde(actor) -> bool:return actor.datos.get("class","")=="Pícaro" and actor.datos.get("variant","")=="Duelista"
func iniciar_turno() -> void:
	turno+=1
	parry_activo=false
	lectura_obtenida=false
	cambio_usado=false
func bono_ataque() -> int:return (lecturas if guardia=="apertura" else 0)+(kit.precision_ojo if "ojo_entrenado" in pasivas and lecturas>=kit.lecturas_para_ojo else 0)
func bono_defensa() -> int:return (lecturas if guardia=="cerrada" else 0)+(kit.defensa_parry if parry_activo else 0)+(kit.defensa_estudiada if "guardia_estudiada" in pasivas and guardia=="cerrada" and lecturas>0 else 0)
func factor_basico() -> float:return kit.factor_cerrada if guardia=="cerrada" else 1.0
func cambiar(destino: String) -> bool:
	if cambio_usado or destino not in ["apertura","cerrada"] or destino==guardia:return false
	guardia=destino
	cambio_usado=true
	return true
func recibir(fallo: bool, natural: int) -> bool:
	# El 1 automático no es un ataque detenido por la Defensa del Parry.
	if not parry_activo or lectura_obtenida or not fallo or (natural==1 and not kit.lectura_con_uno_natural):return false
	lecturas=mini(kit.maximo_lecturas,lecturas+1)
	lectura_obtenida=true
	ultimo_parry_exitoso=turno
	return true
func puede(id: String) -> bool:
	return id!="contrarreplica" or ultimo_parry_exitoso==turno-1
func preparar(id: String) -> void:
	parry_activo=true
	if id=="contrarreplica":respuesta_hasta=turno+kit.duracion_contrarreplica-1
func responder(turno_enemigo: int) -> bool:
	if turno>respuesta_hasta or respuesta_hasta==0 or ultimo_turno_respondido==turno_enemigo:return false
	ultimo_turno_respondido=turno_enemigo
	return true
func ajustes(id: String) -> Dictionary:
	return {"attackBonus":kit.precision_estocada if id=="estocada_precisa" else 0,"penetration":kit.penetracion_precision if id=="corte_precision" else 0,"ignorar_desventaja":id=="corte_precision"}
func factor(id: String) -> float:
	var valor:=float(kit.factores.get(id,1.0))
	if id=="corte_contrapie" and cambio_usado:valor+=kit.bonus_contrapie
	if id=="punto_debil" and lecturas==kit.maximo_lecturas:valor+=kit.bonus_lecturas_completas
	if id=="remate_apertura" and guardia=="apertura":valor+=kit.bonus_remate
	return valor
func resumen() -> String:
	return "%s · Lecturas %d/%d%s%s"%["Guardia cerrada" if guardia=="cerrada" else "Guardia de apertura",lecturas,kit.maximo_lecturas," · Parry activo" if parry_activo else ""," · Contrarréplica %d"%(respuesta_hasta-turno+1) if respuesta_hasta>=turno and respuesta_hasta>0 else ""]
