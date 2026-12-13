class_name CombateAsedio
extends RefCounted
## Un estado nuevo por pelea: ninguna carga, barrera o aura pasa al siguiente encuentro.
var kit: KitAsedio = preload("res://nucleo/combate/kit_asedio_prueba.tres")
var cargas := 0
var maximo := 1
var aura := true
var barrera := 0
var ventaja_otorgada := false
var recuperar_al_fallar := false
var ruina_vence_en := 0
var vulnerable_hasta := 0
var fraccion_robada := 0.0

static func corresponde(actor) -> bool:
	return actor.datos.get("class","")=="Clérigo" and actor.datos.get("variant","")=="Asedio"

func iniciar_turno(actor) -> void:
	maximo=maxi(1,int(actor.datos.level))
	cargas=mini(maximo,cargas+1)
	barrera=0
	recuperar_al_fallar=false
	if ventaja_otorgada:actor.ventaja_defensa-=1
	ventaja_otorgada=false

func bono_ataque() -> int:return ceili(cargas*.5)
func bono_defensa() -> int:return floori(cargas*.5)

func tiene_pasiva(actor, id: String) -> bool:
	for p: Dictionary in actor.datos.get("passives",[]):
		if p.get("id")==id:return true
	return false

func coste(opcion: Dictionary) -> int:return int(opcion.get("coste_elegido",opcion.get("coste_minimo",0)))

func puede(actor, opcion: Dictionary) -> bool:
	if opcion.id=="aura_asedio":return false
	var gasto:=coste(opcion)
	if gasto<int(opcion.coste_minimo) or gasto>int(opcion.coste_maximo) or gasto>cargas:return false
	if opcion.id in ["transfusion_arcana","transfusion_profunda"]:
		return actor.pv<int(actor.datos.hpMax) or (opcion.id=="transfusion_profunda" and gasto==4 and tiene_estado_negativo(actor))
	return true

func activar(motor, opcion: Dictionary) -> void:
	var actor=motor.jugador
	var gasto:=coste(opcion)
	cargas-=gasto
	match str(opcion.id):
		"descarga_asedio","detonacion_asedio":
			var dano:=kit.dano_descarga if opcion.id=="descarga_asedio" else kit.detonacion_por_carga*gasto
			motor._resolver_ataque(actor,motor.rival,false,{"dano_fijo":dano,"tipo":"magico","evento":str(opcion.label)})
			if opcion.id=="detonacion_asedio" and gasto==4 and motor.historial.back().resultado!="Fallo":vulnerable_hasta=actor.turno+1
		"guardia_carga":
			_otorgar_ventaja(actor)
			recuperar_al_fallar=true
			motor.ultimo_mensaje="Guardia de Carga · Ventaja defensiva"
		"transfusion_arcana","transfusion_profunda":
			var antes_j: int=motor.jugador.pv
			var antes_r: int=motor.rival.pv
			var fraccion:=kit.curacion_inicial if opcion.id=="transfusion_arcana" else kit.curacion_profunda_por_carga*gasto
			var curado:=curar(actor,roundi(int(actor.datos.hpMax)*fraccion))
			var limpio:=""
			if opcion.id=="transfusion_profunda" and gasto==4:limpio=limpiar_estado(actor)
			motor.historial.append({"propio":true,"dano":0,"curacion":curado,"resultado":"Curación","evento":str(opcion.label),"tipo":"curacion","instancia":"directos","ronda":motor.ronda,"pv_jugador_antes":antes_j,"pv_rival_antes":antes_r,"pv_jugador":motor.jugador.pv,"pv_rival":motor.rival.pv})
			motor.ultimo_mensaje="%s · +%d PV%s"%[opcion.label,curado," · "+limpio if not limpio.is_empty() else ""]
		"sello_debilitante":
			motor.rival.desventaja_siguiente=true
			motor.ultimo_mensaje="Sello Debilitante · Próximo ataque rival con Desventaja"
		"bastion_resonante":
			barrera=kit.barrera_por_carga*gasto
			if gasto==3:_otorgar_ventaja(actor)
			motor.ultimo_mensaje="Bastión Resonante · Barrera %d"%barrera
		"sello_ruina":
			motor.rival.reducciones_defensa["sello_ruina"]=1
			motor.rival.desventaja_siguiente=true
			ruina_vence_en=actor.turno+(3 if gasto==3 else 2)
			motor.ultimo_mensaje="Sello de Ruina · Defensa rival -1"
	if opcion.id in ["guardia_carga","bastion_resonante","sello_debilitante","sello_ruina"]:
		motor.historial.append({"propio":true,"dano":0,"resultado":"Efecto","evento":str(opcion.label),"tipo":"sello" if opcion.id in ["sello_debilitante","sello_ruina"] else "proteccion"})

func _otorgar_ventaja(actor) -> void:
	if not ventaja_otorgada:actor.ventaja_defensa+=1
	ventaja_otorgada=true

func al_iniciar_turno(motor) -> void:
	if ruina_vence_en>0 and motor.jugador.turno>=ruina_vence_en:
		motor.rival.reducciones_defensa.erase("sello_ruina")
		ruina_vence_en=0

func al_cerrar_ronda(motor,actor,rival) -> void:
	if motor.terminado():return
	if aura and cargas>0:
		var dano:=cargas*kit.aura_por_carga
		if tiene_pasiva(actor,"aura_intensificada"):dano+=kit.aura_pasiva
		if vulnerable_hasta>0:dano=roundi(dano*(1+kit.vulnerabilidad))
		motor.infligir_aura(actor,rival,dano)
	if vulnerable_hasta>0 and actor.turno>=vulnerable_hasta:vulnerable_hasta=0

func absorber(dano: int) -> int:
	var absorbido:=mini(barrera,dano)
	barrera-=absorbido
	if dano>0 and absorbido==dano:ganar_carga()
	return absorbido

func recibir(impacto: bool) -> void:
	if not impacto and recuperar_al_fallar:
		ganar_carga()
		recuperar_al_fallar=false

func ganar_carga() -> void:cargas=mini(maximo,cargas+1)

func robar_vida(actor, efectivo: int) -> void:
	if not tiene_pasiva(actor,"vampirismo_resonante") or actor.pv<=0:return
	if actor.pv>=int(actor.datos.hpMax):
		fraccion_robada=0
		return
	fraccion_robada+=efectivo*kit.robo_de_vida
	var entero:=floori(fraccion_robada)
	fraccion_robada-=entero
	curar(actor,entero)
	if actor.pv>=int(actor.datos.hpMax):fraccion_robada=0

func curar(actor, cantidad: int) -> int:
	var antes: int=actor.pv
	actor.pv=mini(int(actor.datos.hpMax),actor.pv+maxi(0,cantidad))
	return actor.pv-antes

func tiene_estado_negativo(actor) -> bool:
	return actor.sangrado_restante>0 or actor.veneno_restante>0 or actor.herida or actor.ceguera_siguiente or actor.desventaja_siguiente or not actor.reducciones_defensa.is_empty() or actor.debilidad_defensa>0

func limpiar_estado(actor) -> String:
	if actor.sangrado_restante>0:
		actor.sangrado_restante=0
		return "Sangrado eliminado"
	if actor.veneno_restante>0:
		actor.veneno_restante=0
		return "Veneno eliminado"
	if actor.herida:
		actor.herida=false
		return "Herida eliminada"
	if actor.ceguera_siguiente:
		actor.ceguera_siguiente=false
		return "Ceguera eliminada"
	if actor.desventaja_siguiente:
		actor.desventaja_siguiente=false
		return "Desventaja eliminada"
	if not actor.reducciones_defensa.is_empty():
		actor.reducciones_defensa.erase(actor.reducciones_defensa.keys()[0])
		return "Debilitación eliminada"
	if actor.debilidad_defensa>0:
		actor.debilidad_defensa=0
		return "Debilitación eliminada"
	return ""

func resumen() -> String:
	return "%s · Cargas %d/%d · Ataque +%d · Defensa +%d%s"%["Aura activa" if aura else "Aura sin activar",cargas,maximo,bono_ataque(),bono_defensa()," · Barrera %d"%barrera if barrera>0 else ""]
