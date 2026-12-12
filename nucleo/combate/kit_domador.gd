class_name KitDomador
extends KitDeClase
## Núcleo y tres órdenes aprobadas; Veneno queda para una cacería futura.
## Precisión del látigo; la respuesta depende de que este golpe acierte.
@export var precision := 4
## Caras del dado del látigo.
@export var caras := 6
## Daño fijo provisional antes del modificador de Agilidad.
@export var dano_fijo := 4
## Turnos propios de enfriamiento de Marca de Rastreo.
@export var cd_marca := 2
## Turnos propios durante los que el objetivo permanece Rastreado.
@export var duracion_rastreo := 2
## Mejora automática N4 de la insignia: permite aprovechar otra orden sin turno de preparación.
@export var duracion_rastreo_n4 := 3
## Parte del daño efectivo del látigo que aporta Acoso; no vuelve a aplicar el ritmo de nivel.
@export_range(0.0,1.0,.05) var factor_acoso := .5
## Coeficientes del látigo en cada orden, antes del ajuste compartido por nivel.
@export var factores_ordenes := {"orden_impacto":.75,"orden_cegadora":.75,"orden_desgarro":1.0}
## Enfriamientos propios de las órdenes, independientemente de Marca.
@export var cd_ordenes := {"orden_impacto":3,"orden_cegadora":2,"orden_desgarro":2}
## Daño del Sangrado por activación rival.
@export var sangrado := 1
## Activaciones de Sangrado; reaplicar renueva, no suma sus duraciones.
@export var duracion_sangrado := 2
## Ventana de Tambaleo: al aplicarlo y durante el siguiente turno propio.
@export var duracion_tambaleo := 2
## Límite aprobado de acciones rivales anuladas por Tambaleo en cada pelea.
@export var maximos_aturdimientos := 1
## Objetivos, requisitos y premios; cambiar estas fichas no carga sus modelos en el combate.
@export var definiciones_de_caceria: Array[Resource]=[]
var clave_primera_caceria: StringName:
	get:return primera_caceria().clave if primera_caceria()!=null else &""
var nivel_primera_caceria: int:
	get:return primera_caceria().nivel_minimo if primera_caceria()!=null else 2
var lugar_primera_caceria: String:
	get:return primera_caceria().lugar if primera_caceria()!=null else ""

func primera_caceria() -> Resource:
	for ficha: Resource in definiciones_de_caceria:
		if str(ficha.recompensa)=="vinculo_persecucion":return ficha
	return null

func nombre_variante() -> String:return "Domador de bestias"
func atributo_ofensivo() -> String:return "agilidad"
func insignia() -> String:return "marca_rastreo"
const ORDENES := ["orden_impacto","orden_cegadora","orden_desgarro"]
const NOMBRES := {"marca_rastreo":"Marca de Rastreo","vinculo_persecucion":"Vínculo de Persecución","orden_impacto":"Orden de Impacto","orden_cegadora":"Orden Cegadora","orden_desgarro":"Orden de Desgarro"}
func nombres() -> Dictionary:
	return NOMBRES
func arma() -> Dictionary:
	return {"id":"whip","displayName":"Látigo","hands":1,"accuracy":precision,"damageDice":{"count":1,"sides":caras},"flatDamage":dano_fijo}
func habilidad(id: String,slot: int) -> Dictionary:
	return {"id":id,"label":nombres()[id],"slot":slot,"actionType":"attack","cooldownOwnTurns":cd_marca if id==insignia() else int(cd_ordenes[id]),"descripcion":descripcion(id)}
func descripcion(id: String) -> String:
	if id=="vinculo_persecucion":
		return "Marca de Rastreo acertada provoca Acoso inmediato: %d %% del daño efectivo del látigo. Una respuesta por turno, sin tirada, turno ni Salud propios. No responde al fallar ni al usar el básico."%roundi(factor_acoso*100)
	if id==insignia():return "Golpe de látigo que, al acertar, deja Rastreado %d turnos propios (%d desde N4). Con Vínculo, responde Acoso dentro de la misma acción. CD %d. Sin turno de preparación."%[duracion_rastreo,duracion_rastreo_n4,cd_marca]
	var efecto := ""
	match id:
		"orden_impacto":efecto="La respuesta deja Tambaleo hasta finalizar tu próximo turno. No aturde de inmediato: el siguiente látigo acertado puede anular una acción rival. Máximo %d por pelea, respetando inmunidades y cargas no interrumpibles."%maximos_aturdimientos
		"orden_cegadora":efecto="La respuesta aplica Ceguera: Desventaja al próximo intento de ataque rival. No quita su turno ni acumula varias Cegueras."
		"orden_desgarro":efecto="La respuesta aplica Sangrado de %d PV durante %d activaciones rivales; reaplicar renueva sin acumular."%[sangrado,duracion_sangrado]
	return "Requiere Rastreado y Vínculo. Látigo de %.2f básicos y Acoso en la misma principal, sin preparar otro turno. %s CD %d."%[float(factores_ordenes.get(id,1.0)),efecto,int(cd_ordenes.get(id,0))]
