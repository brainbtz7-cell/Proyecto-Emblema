class_name CombateDomador
extends RefCounted
## Una respuesta por principal; Rastreado y Tambaleo pertenecen solo a este encuentro.
var kit: KitDomador=preload("res://nucleo/combate/kit_domador_prueba.tres")
var rastreo_hasta := 0
var respuesta_en_turno := -1
var tambaleo_hasta := 0
var tambaleo_en_turno := -1
var aturdimientos := 0

static func corresponde(actor) -> bool:
	return actor.datos.get("class","")=="Explorador" and actor.datos.get("variant","")=="Domador de bestias"

func restante(actor) -> int:return maxi(0,rastreo_hasta-actor.turno)
func tambaleo_activo(actor) -> bool:return tambaleo_hasta>actor.turno
func puede(actor,opcion: Dictionary) -> bool:
	return opcion.id in KitDomador.ORDENES and actor.datos.get("vinculo_persecucion",false) and restante(actor)>0

func despues_ataque(motor,impacto: bool,dano_latigo: int,id: String,basico := false) -> void:
	if not impacto:return
	var actor: Variant=motor.jugador
	var rival: Variant=motor.rival
	var efectos: Array[String]=[]
	# El seguimiento se resuelve antes de aplicar un nuevo Tambaleo y nunca con el Acoso de esa acción.
	if tambaleo_activo(actor) and actor.turno>tambaleo_en_turno:
		tambaleo_hasta=0
		if rival.pv>0 and aturdimientos<kit.maximos_aturdimientos:
			if "aturdimiento" in rival.datos.get("inmunidades",[]) or (motor.encuentro!=null and motor.encuentro.no_interrumpible()):efectos.append("No se puede aturdir esta acción")
			else:
				aturdimientos+=1
				rival.acciones_anuladas=maxi(1,rival.acciones_anuladas)
				rival.concentrado=false
				efectos.append("Aturdimiento")
	var vinculo: bool=actor.datos.get("vinculo_persecucion",false)
	if id=="marca_rastreo" or (basico and vinculo):
		if not "rastreado" in rival.datos.get("inmunidades",[]):rastreo_hasta=actor.turno+kit.duracion_rastreo
		efectos.append("Rastreado" if restante(actor)>0 else "Inmune a Rastreado")
	motor.historial.back()["efectos_estado"]=efectos
	if not efectos.is_empty():motor.ultimo_mensaje+=" · "+", ".join(efectos)
	if not (basico or id=="marca_rastreo" or id in KitDomador.ORDENES) or not vinculo or respuesta_en_turno==actor.turno or rival.pv<=0:return
	respuesta_en_turno=actor.turno
	var calculado := maxi(0,roundi(dano_latigo*kit.factor_acoso))
	if calculado<=0:return
	# El daño del látigo ya contiene el ajuste por nivel y el crítico.
	var aplicacion: Dictionary=motor._aplicar_dano(actor,rival,calculado,false,false)
	var estados: Array[String]=[]
	if rival.pv>0 and id in KitDomador.ORDENES:
		var estado: String={"orden_impacto":"tambaleo","orden_cegadora":"ceguera","orden_desgarro":"sangrado"}[id]
		if estado in rival.datos.get("inmunidades",[]):estados.append("Inmune a "+estado)
		else:
			match estado:
				"tambaleo":
					if aturdimientos<kit.maximos_aturdimientos:
						tambaleo_hasta=actor.turno+kit.duracion_tambaleo
						tambaleo_en_turno=actor.turno
					else:estados.append("Límite de aturdimiento alcanzado")
				"ceguera":rival.ceguera_siguiente=true
				"sangrado":
					rival.sangrado_dano=maxi(rival.sangrado_dano if rival.sangrado_restante>0 else 0,kit.sangrado)
					rival.sangrado_restante=maxi(rival.sangrado_restante,kit.duracion_sangrado)
			if estado!="tambaleo" or aturdimientos<kit.maximos_aturdimientos:estados.append(estado.capitalize())
	motor.historial.append({"propio":true,"dano":aplicacion.dano,"resultado":"Acoso","evento":"Acoso","tipo":"companero","basico":false,"orden_domador":id,"efectos_estado":estados,"instancia":"respuesta","ronda":motor.ronda,"pv_jugador":actor.pv,"pv_rival":rival.pv})
	motor.ultimo_mensaje+=" · Acoso: %d de daño"%int(aplicacion.dano)
	if not estados.is_empty():motor.ultimo_mensaje+=" · "+", ".join(estados)

func tiene_companero(actor) -> bool:
	# Los duelos de prueba anteriores no incluyen este dato de exploración.
	return actor.datos.get("whiskerwolf_reclutado",true)==true

func resumen(actor) -> String:
	if not tiene_companero(actor):return ""
	return "Vínculo activo · Órdenes requieren Rastreado" if actor.datos.get("vinculo_persecucion",false) else "Compañero pasivo · Rastros de Salbruma"
