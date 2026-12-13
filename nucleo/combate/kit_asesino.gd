class_name KitAsesino
extends KitDeClase
## Kit N1–4 aprobado para implementación; magnitudes de ensayo editables.
## Precisión de la única tirada del par de dagas.
@export var precision := 4
## Caras del dado básico.
@export var caras := 6
## Daño fijo además del modificador de Agilidad.
@export var dano_fijo := 7
## Bonus aditivo sobre B de Camuflaje N1/N2.
@export var bonus_camuflaje := .50
## Bonus aditivo de Camuflaje desde N4.
@export var bonus_camuflaje_n4 := .75
## Precisión adicional del ataque preparado desde N2.
@export var precision_camuflaje_n2 := 1
## CD de la preparación gratuita.
@export var cd_camuflaje := 3
## Daño de Veneno por activación, sin multiplicador de nivel o crítico.
@export var veneno := 2
## Activaciones de Veneno; reaplicar renueva, no suma.
@export var duracion_veneno := 3
## Daño de Sangrado por activación.
@export var sangrado := 1
## Activaciones de Sangrado.
@export var duracion_sangrado := 2
## Daño de Sangrado con Heridas Profundas.
@export var sangrado_profundo := 2
## Bonus aditivo sobre B de Paciencia Letal.
@export var bonus_paciencia := .25
## Factores directos de cada técnica, antes de sumar Camuflaje/pasiva.
@export var factores := {"filo_envenenado":1.0,"corte_arterial":1.25,"polvo_cegador":.75,"punalada_oportuna":1.0,"doble_incision":1.5,"eviscerar":1.5,"humo_asfixiante":.75,"paso_humo":1.0}
## Bonus de Oportuna si hay Camuflaje o un estado previo.
@export var bonus_oportuna := .50
## Bonus de Eviscerar si ya hay Veneno/Sangrado.
@export var bonus_eviscerar := .50
## Enfriamientos propios; la principal sigue siendo única.
@export var enfriamientos := {"filo_envenenado":2,"corte_arterial":2,"polvo_cegador":2,"punalada_oportuna":3,"doble_incision":3,"eviscerar":3,"humo_asfixiante":3,"paso_humo":3}

const ACTIVAS := {2:["filo_envenenado","corte_arterial","polvo_cegador","punalada_oportuna"],4:["doble_incision","eviscerar","humo_asfixiante","paso_humo"]}
const PASIVAS := ["heridas_profundas","paciencia_letal"]
const NOMBRES := {"camuflaje":"Camuflaje","filo_envenenado":"Filo Envenenado","corte_arterial":"Corte Arterial","polvo_cegador":"Polvo Cegador","punalada_oportuna":"Puñalada Oportuna","heridas_profundas":"Heridas Profundas","paciencia_letal":"Paciencia Letal","doble_incision":"Doble Incisión","eviscerar":"Eviscerar","humo_asfixiante":"Humo Asfixiante","paso_humo":"Paso de Humo"}

func activas() -> Dictionary:return ACTIVAS
func pasivas() -> Array:return PASIVAS
func nombres() -> Dictionary:return NOMBRES
func insignia() -> String:return "camuflaje"
func nombre_variante() -> String:return "Asesino"
func atributo_ofensivo() -> String:return "agilidad"
func arma() -> Dictionary:
	return {"id":"dual_daggers","displayName":"Dos dagas","hands":2,"accuracy":precision,"damageDice":{"count":1,"sides":caras},"flatDamage":dano_fijo}
func habilidad(id: String, slot: int) -> Dictionary:
	return {"id":id,"label":NOMBRES[id],"slot":slot,"actionType":"preparation" if id=="camuflaje" else "attack","cooldownOwnTurns":cd_camuflaje if id=="camuflaje" else int(enfriamientos[id]),"descripcion":descripcion(id)}
func descripcion(id: String) -> String:
	var factor:=float(factores.get(id,1.0))
	match id:
		"camuflaje":return "Preparación gratuita: no ataca ni pasa el turno. Elegí básico o técnica este mismo turno: Ventaja y +%d %% de B (+%d %% desde N4), con Ataque +%d desde N2. El intento consume el bonus incluso al fallar; cubrirse lo descarta. Ventaja defensiva al próximo ataque rival, hasta tu siguiente turno. CD %d."%[roundi(bonus_camuflaje*100),roundi(bonus_camuflaje_n4*100),precision_camuflaje_n2,cd_camuflaje]
		"filo_envenenado":return "Ataque de %.2f B. Al acertar, Veneno: %d PV durante %d cierres de ronda; renovar no acumula. CD %d."%[factor,veneno,duracion_veneno,enfriamientos[id]]
		"corte_arterial":return "Ataque de %.2f B. Al acertar, Sangrado: %d PV durante %d cierres de ronda. CD %d."%[factor,sangrado,duracion_sangrado,enfriamientos[id]]
		"polvo_cegador":return "Ataque de %.2f B. Al acertar, Ceguera: próximo intento rival con Desventaja, sin quitar su turno. CD %d."%[factor,enfriamientos[id]]
		"punalada_oportuna":return "Ataque de %.2f B; +%.2f B si consume Camuflaje o ya hay Veneno, Sangrado o Ceguera. La condición se aplica una vez. CD %d."%[factor,bonus_oportuna,enfriamientos[id]]
		"heridas_profundas":return "El ataque acertado desde Camuflaje aplica Sangrado. Tu Sangrado causa %d PV durante %d cierres de ronda, sin duplicarlo por daga ni acumular efectos."%[sangrado_profundo,duracion_sangrado]
		"paciencia_letal":return "El ataque que consume Camuflaje añade %.2f B de daño directo. No fuerza crítico ni mejora los ticks de estados."%bonus_paciencia
		"doble_incision":return "Ataque de %.2f B y Sangrado al acertar. Si consume Camuflaje, también Veneno. Una tirada, un impacto mecánico. CD %d."%[factor,enfriamientos[id]]
		"eviscerar":return "Ataque de %.2f B; +%.2f B si el rival ya tiene Veneno o Sangrado. No duplica el bonus por tener ambos. CD %d."%[factor,bonus_eviscerar,enfriamientos[id]]
		"humo_asfixiante":return "Ataque de %.2f B. Al acertar, Veneno y Ceguera. Los estados renuevan sin apilarse. CD %d."%[factor,enfriamientos[id]]
		"paso_humo":return "Ataque de %.2f B. Incluso si falla, Ventaja defensiva al próximo intento rival hasta tu siguiente turno. No activa ni renueva Camuflaje. CD %d."%[factor,enfriamientos[id]]
	return ""
