class_name CombateDomador
extends RefCounted
## Estado transitorio: el compañero responde dentro de la principal y no es un combatiente.
var kit: KitDomador=preload("res://nucleo/combate/kit_domador_prueba.tres")
var rastreo_hasta := 0
var respuesta_en_turno := -1

static func corresponde(actor) -> bool:
	return actor.datos.get("class","")=="Explorador" and actor.datos.get("variant","")=="Domador de bestias"

func restante(actor) -> int:return maxi(0,rastreo_hasta-actor.turno)

func despues_marca(motor,impacto: bool,dano_latigo: int) -> void:
	if not impacto:return
	var actor: Variant=motor.jugador
	var rival: Variant=motor.rival
	if not "rastreado" in rival.datos.get("inmunidades",[]):rastreo_hasta=actor.turno+kit.duracion_rastreo
	var estados: Array[String]=["Rastreado" if restante(actor)>0 else "Inmune a Rastreado"]
	motor.historial.back()["efectos_estado"]=estados
	motor.ultimo_mensaje+=" · "+estados[0]
	if not actor.datos.get("vinculo_persecucion",false) or respuesta_en_turno==actor.turno or rival.pv<=0:return
	respuesta_en_turno=actor.turno
	# El ritmo y crítico ya se resolvieron en el látigo; no se vuelven a multiplicar.
	var calculado := maxi(0,roundi(dano_latigo*kit.factor_acoso))
	if calculado<=0:return
	var aplicacion: Dictionary=motor._aplicar_dano(actor,rival,calculado,false,false)
	var dano: int=aplicacion.dano
	motor.historial.append({"propio":true,"dano":dano,"resultado":"Acoso","evento":"Acoso","tipo":"companero","basico":false})
	motor.ultimo_mensaje+=" · Acoso: %d de daño"%dano

func resumen(actor) -> String:
	return ("Vínculo activo · Acoso con Marca" if actor.datos.get("vinculo_persecucion",false) else "Compañero pasivo · Rastros de Salbruma")
