class_name KitDuelista
extends KitDeClase
## Núcleo v16 y abanicos N2–4 aprobados el 13/12. Magnitudes de ensayo editables.
## Precisión de espada corta y daga; una sola tirada por acción.
@export var precision := 4
## Caras del dado del ataque básico.
@export var caras := 6
## Daño adicional del arma, antes del modificador de Agilidad.
@export var dano_fijo := 7
## Defensa temporal del Parry, pendiente de revisión jugando.
@export var defensa_parry := 4
## Fracción del daño básico al adoptar Guardia cerrada.
@export_range(.1,1,.05) var factor_cerrada := .75
## Turnos propios completos que deben pasar antes de repetir Parry; cero permite usarlo cada turno.
@export var cd_parry := 0
## Tope de Lecturas fijado por la ficha.
@export var maximo_lecturas := 3
## Enfoque inicial del ensayo; no se guarda como un recurso acumulado de combate.
@export_enum("apertura","cerrada") var guardia_inicial := "apertura"
## Convención provisional: un fallo automático no es un ataque detenido por la Defensa.
@export var lectura_con_uno_natural := false
## Turnos propios de Contrarréplica y espera antes de repetirla.
@export var duracion_contrarreplica := 2
@export var cd_contrarreplica := 2
## Factores de técnicas sobre el golpe completo; solo el básico se reduce en cerrada.
@export var factores := {"estocada_precisa":1.0,"finta_apertura":.75,"corte_contrapie":1.0,"punto_debil":1.25,"corte_precision":1.0,"remate_apertura":1.0}
## Bonos aditivos de daño por cumplir cada condición.
@export var bonus_contrapie := .25
@export var bonus_lecturas_completas := .25
@export var bonus_remate := .50
## Bonos de precisión de las técnicas y de Ojo entrenado.
@export var precision_estocada := 2
@export var precision_ojo := 1
@export var lecturas_para_ojo := 2
## Defensa adicional de Guardia estudiada con al menos una Lectura en cerrada.
@export var defensa_estudiada := 1
## Armadura ignorada por Corte de precisión y Defensa reducida por Finta.
@export var penetracion_precision := 1
@export var reduccion_finta := 1
## Enfriamientos propios de las demás técnicas.
@export var enfriamientos := {"estocada_precisa":2,"finta_apertura":2,"corte_contrapie":2,"punto_debil":3,"contratiempo":3,"corte_precision":3,"remate_apertura":3}

const ACTIVAS := {2:["contrarreplica","estocada_precisa","finta_apertura","corte_contrapie"],4:["punto_debil","contratiempo","corte_precision","remate_apertura"]}
const PASIVAS := ["ojo_entrenado","guardia_estudiada"]
const NOMBRES := {"parry":"Parry","contrarreplica":"Contrarréplica","estocada_precisa":"Estocada precisa","finta_apertura":"Finta de apertura","corte_contrapie":"Corte a contrapié","ojo_entrenado":"Ojo entrenado","guardia_estudiada":"Guardia estudiada","punto_debil":"Punto débil","contratiempo":"Contratiempo","corte_precision":"Corte de precisión","remate_apertura":"Remate de apertura"}
## Rótulos provisionales compartidos por selección, inventario y combate.
@export var nombres_de_prueba: Dictionary = NOMBRES.duplicate()

func activas() -> Dictionary:return ACTIVAS
func pasivas() -> Array:return PASIVAS
func nombre_variante() -> String:return "Duelista"
func atributo_ofensivo() -> String:return "agilidad"
func insignia() -> String:return "parry"
func nombres() -> Dictionary:return nombres_de_prueba
func arma() -> Dictionary:
	return {"id":"shortsword_dagger","displayName":"Espada corta y daga","hands":2,"accuracy":precision,"damageDice":{"count":1,"sides":caras},"flatDamage":dano_fijo}
func habilidad(id: String, slot: int) -> Dictionary:
	var cd:=cd_parry if id=="parry" else cd_contrarreplica if id=="contrarreplica" else int(enfriamientos.get(id,0))
	return {"id":id,"label":str(nombres_de_prueba.get(id,NOMBRES[id])),"slot":slot,"actionType":"defend" if id in ["parry","contrarreplica","contratiempo"] else "attack","cooldownOwnTurns":cd,"descripcion":descripcion(id)}
func descripcion(id: String) -> String:
	match id:
		"parry":return "Acción principal. +%d Defensa hasta tu próximo turno. Un ataque rival detenido concede una Lectura, hasta %d. Las Lecturas duran toda la pelea. Cerrada: +1 Defensa por Lectura y básico al %d %%; apertura: +1 Ataque por Lectura y daño completo. Cambio gratis una vez al inicio del turno. Parry solo no contraataca."%[defensa_parry,maximo_lecturas,roundi(factor_cerrada*100)]
		"contrarreplica":return "Requiere un Parry exitoso en el turno anterior. Una principal activa Parry y una ventana de %d turnos propios. Cada nuevo Parry exitoso permite una respuesta por turno enemigo, con daño completo y tirada propia incluso en cerrada. No gasta Lecturas ni da otro turno. CD %d."%[duracion_contrarreplica,cd_contrarreplica]
		"ojo_entrenado":return "Con %d o más Lecturas, Ataque +%d en ambas Guardias; también en respuestas."%[lecturas_para_ojo,precision_ojo]
		"guardia_estudiada":return "En cerrada y con al menos una Lectura, Defensa +%d. Se suma a Lecturas y Parry."%defensa_estudiada
		"contratiempo":return "Una principal activa Parry y Desventaja al próximo intento de ataque rival. No contraataca por sí sola. CD %d."%enfriamientos[id]
	var base:="Ataque de %.2f B en ambas Guardias."%float(factores.get(id,1.0))
	match id:
		"estocada_precisa":base+=" Ataque +%d."%precision_estocada
		"finta_apertura":base+=" Al acertar, Defensa rival −%d hasta tu próximo turno; renovar no acumula."%reduccion_finta
		"corte_contrapie":base+=" +%.2f B si cambiaste de Guardia este turno."%bonus_contrapie
		"punto_debil":base+=" +%.2f B con las %d Lecturas completas, sin gastarlas."%[bonus_lecturas_completas,maximo_lecturas]
		"corte_precision":base+=" Ignora hasta %d de armadura y la Desventaja propia de este intento."%penetracion_precision
		"remate_apertura":base+=" +%.2f B en Guardia de apertura."%bonus_remate
	return base+" Una sola principal. CD %d."%int(enfriamientos.get(id,0))
