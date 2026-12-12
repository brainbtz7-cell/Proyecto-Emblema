extends SceneTree
## Regresiones del balance equipado y de la emboscada, con semillas reproducibles.
const BANCO := preload("res://herramientas/banco_balance_acto_1.gd")
var fallos := 0
var comprobaciones := 0

func _initialize() -> void:
	correr.call_deferred()

func verificar(condicion: bool,texto: String) -> void:
	comprobaciones+=1
	if not condicion:fallos+=1
	print("BALANCE: ",texto," = ",condicion)

func correr() -> void:
	var guerrero := EstiloDelGuerrero.new()
	guerrero.elegir_tecnica("punta_palanca")
	guerrero.entrenar("barbaro")
	var datos := BANCO.REGLAS.leer()
	guerrero.aplicar_al_duelo(datos,3)
	verificar(datos.player.weapon.flatDamage==5,"Bárbaro recibe el daño pesado reforzado y editable")
	guerrero.entrenar("especialista")
	guerrero.aplicar_al_duelo(datos,3)
	verificar(datos.player.weapon.flatDamage==3,"volver a Especialista aplica su propio daño reforzado")
	var jefe: FichaRival=load("res://nucleo/combate/serrabeak_prueba.tres")
	var historico: MotorDeCombate=BANCO.crear("asedio",3,jefe,1,4,"descarga_asedio","aura_intensificada",true)
	var vigente: MotorDeCombate=BANCO.crear("asedio",3,jefe,1,4,"descarga_asedio","aura_intensificada")
	verificar(historico.jugador.asedio.kit.aura_por_carga==2 and vigente.jugador.asedio.kit.aura_por_carga==1,"comparar cifras antiguas no contamina el recurso del juego")
	verificar(vigente.jugador.asedio.aura and vigente.jugador.asedio.cargas==1 and vigente.puede_atacar() and not vigente.puede_usar(1),"aura automática sigue libre de acción y casilla activa")
	var rival: FichaRival=load("res://nucleo/combate/asaltante_prueba.tres")
	for id: String in BANCO.VARIANTES:
		var completadas := 0
		var mayor_duracion := 0
		for semilla in 30:
			var vida := -1
			var completa := true
			for encuentro in 3:
				var motor: MotorDeCombate=BANCO.crear(id,2,rival,70000+semilla*3+encuentro,4,BANCO.TECNICAS[id])
				if vida>=0:motor.jugador.pv=vida
				BANCO.resolver(motor)
				if motor.fase!=MotorDeCombate.Fase.VICTORIA:
					completa=false
					break
				vida=motor.jugador.pv
				mayor_duracion=maxi(mayor_duracion,motor.jugador.turno)
			if completa:completadas+=1
		verificar(completadas==30,"tres combates seguidos con vida conservada y sin curativos: "+id)
		print("CADENA: ",id," · ",completadas,"/30 · máximo propio por rival: ",mayor_duracion)
	print("BALANCE_ACTO_1_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
