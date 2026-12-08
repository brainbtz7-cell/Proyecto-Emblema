class_name CombateDuelista
extends RefCounted
## Lecturas y Guardia pertenecen a este encuentro; se reinician incluso tras descansar/cargar.
var kit: KitDuelista = preload("res://nucleo/combate/kit_duelista_prueba.tres")
var lecturas := 0
var guardia := "apertura"
var cambio_usado := false
var parry_activo := false
var lectura_obtenida := false

func _init() -> void:guardia=kit.guardia_inicial
static func corresponde(actor) -> bool:return actor.datos.get("class","")=="Pícaro" and actor.datos.get("variant","")=="Duelista"
func iniciar_turno() -> void:
	parry_activo=false
	lectura_obtenida=false
	cambio_usado=false
func bono_ataque() -> int:return lecturas if guardia=="apertura" else 0
func bono_defensa() -> int:return (lecturas if guardia=="cerrada" else 0)+(kit.defensa_parry if parry_activo else 0)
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
	return true
func resumen() -> String:
	return "%s · Lecturas %d/%d%s"%["Guardia cerrada" if guardia=="cerrada" else "Guardia de apertura",lecturas,kit.maximo_lecturas," · Parry activo" if parry_activo else ""]
