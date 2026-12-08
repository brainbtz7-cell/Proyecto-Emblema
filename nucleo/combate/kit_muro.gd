class_name KitMuro
extends KitDeClerigo
## Progresión v16. Los valores de prueba se concentran aquí, sin modificar el documento.
## Precisión adicional del arma de ensayo.
@export var precision_maza := 8
## Caras de un único dado de daño de la maza.
@export var caras_maza := 8
## Daño añadido al dado y al modificador de Fuerza.
@export var dano_fijo_maza := 6
## Activar ya cuenta como el primer turno. La descarga espera a la acción rival del tercero.
@export var turnos_represalia := 3
## Fracción del daño efectivo recibido que se almacena, niveles 1 a 4.
@export var almacenado_por_nivel := PackedFloat32Array([.30,.40,.40,.50])
## Fracción de un básico de referencia por bloqueo, niveles 1 a 4.
@export var bloqueo_por_nivel := PackedFloat32Array([.20,.25,.30,.35])
## Base de la descarga de ensayo, en básicos medios; se suma a lo acumulado.
@export var base_descarga := 1.5
## Precisión adicional de la descarga preparada, provisional para sostener el ritmo de cinco turnos.
@export var precision_descarga := 4
## Empieza a contarse después de la descarga.
@export var enfriamiento_represalia := 1
## Turnos propios completos sin básico después de cada intento.
@export var enfriamiento_basico := 1
## Aprobados como prueba editable: una acción perdida y +25 % al siguiente básico.
@export var primer_basico_aturde := true
## Refuerzo aprobado como provisional para el siguiente intento básico tras descargar.
@export var bono_basico_tras_represalia := .25
## Valor definido por la ficha de Peso de la Maza.
@export var bono_peso_maza := .15

const ACTIVAS := {
	2:["guardia_baluarte","rebote_escudo","quebrantaguardia","golpe_campana"],
	4:["escudo_resonancia","contragolpe_baluarte","aplastamiento","derribo_maza"],
}
const PASIVAS := ["peso_maza","guardia_paciente"]
func activas() -> Dictionary:return ACTIVAS
func pasivas() -> Array:return PASIVAS
func nombres() -> Dictionary:return NOMBRES
func insignia() -> String:return "represalia"
func nombre_variante() -> String:return "Muro"
func arma() -> Dictionary:
	return {"id":"mace_shield","displayName":"Maza y escudo grande","hands":1,"accuracy":precision_maza,"damageDice":{"count":1,"sides":caras_maza},"flatDamage":dano_fijo_maza}
const NOMBRES := {
	"represalia":"Represalia", "guardia_baluarte":"Guardia de Baluarte", "rebote_escudo":"Rebote de Escudo",
	"quebrantaguardia":"Quebrantaguardia", "golpe_campana":"Golpe de Campana", "peso_maza":"Peso de la Maza",
	"guardia_paciente":"Guardia Paciente", "escudo_resonancia":"Escudo de Resonancia",
	"contragolpe_baluarte":"Contragolpe de Baluarte", "aplastamiento":"Aplastamiento", "derribo_maza":"Derribo de Maza",
}

func coeficiente(tabla: PackedFloat32Array, nivel: int) -> float:
	return tabla[clampi(nivel-1,0,tabla.size()-1)]

func habilidad(id: String, slot: int) -> Dictionary:
	var cd := {"represalia":enfriamiento_represalia,"guardia_baluarte":2,"rebote_escudo":3,"quebrantaguardia":3,"golpe_campana":3,"escudo_resonancia":3,"contragolpe_baluarte":3,"aplastamiento":4,"derribo_maza":0}
	var escudo := id in ["guardia_baluarte","rebote_escudo","escudo_resonancia","contragolpe_baluarte"]
	return {"id":id,"label":NOMBRES[id],"slot":slot,"actionType":"defend" if escudo or id=="represalia" else "attack",
		"cooldownOwnTurns":int(cd[id]),"descripcion":descripcion(id),"escudo_muro":escudo,"solo_fuera_represalia":not escudo and id!="represalia"}

func descripcion(id: String) -> String:
	match id:
		"represalia":return "Se activa antes del rival. Almacena parte del daño recibido y un valor por ataque bloqueado. En el tercer turno descarga después del rival con +%d Ataque: %.1f básicos medios más lo acumulado. El siguiente básico recibe +%d %% de daño. Durante la preparación podés usar Guardia y escudo; los básicos quedan bloqueados."%[precision_descarga,base_descarga,roundi(bono_basico_tras_represalia*100)]
		"guardia_baluarte":return "Durante Represalia. +2 Defensa contra el siguiente ataque. Si falla, cuenta como bloqueo. CD 2 turnos."
		"rebote_escudo":return "Durante Represalia y hasta tu próximo turno. Si el rival falla, responde con un golpe de escudo de 0,5 básicos. CD 3 turnos."
		"quebrantaguardia":return "Fuera de Represalia. Golpe de maza de un básico; si impacta, reduce en 1 la Defensa rival hasta tu próximo turno. CD 3 turnos."
		"golpe_campana":return "Fuera de Represalia. Golpe de 0,75 básicos; si impacta, interrumpe la preparación de una acción interrumpible. CD 3 turnos."
		"peso_maza":return "El primer básico que conecta después de un turno sin atacar inflige +15 % de daño de básico."
		"guardia_paciente":return "Durante Represalia, +1 Defensa por turno de preparación: +1 al activar, +2 en el segundo, +3 en el tercero. Se pierde al descargar."
		"escudo_resonancia":return "Durante Represalia. +2 Defensa contra el siguiente ataque mágico; bloquearlo evita su estado. CD 3 turnos."
		"contragolpe_baluarte":return "Durante Represalia y hasta tu próximo turno. Un ataque bloqueado por el escudo provoca una respuesta de 0,75 básicos. CD 3 turnos."
		"aplastamiento":return "Fuera de Represalia. Golpe de maza de 1,5 básicos, sin control. CD 4 turnos."
		"derribo_maza":return "Fuera de Represalia. Un básico de daño; si impacta contra una acción interrumpible, la interrumpe y hace perder la siguiente acción rival. Una vez por pelea."
	return ""
