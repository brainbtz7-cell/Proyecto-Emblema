extends SceneTree
const REGLAS := preload("res://nucleo/combate/reglas_especialista.tres")
var comprobaciones := 0
var fallos := 0

func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	comprobaciones+=1
	if not valor:fallos+=1
	print("DOMADOR: ",texto," = ",valor)

func aprendido() -> EstiloDelExplorador:
	var estilo := EstiloDelExplorador.new()
	estilo.cacerias.restaurar({"objetivos_vencidos":["uscita_especial_bajios"]})
	return estilo

func crear(vinculo := false,ritmo := false,caras_maximas := true) -> MotorDeCombate:
	var datos := REGLAS.leer()
	var estilo := aprendido() if vinculo else EstiloDelExplorador.new()
	estilo.aplicar_al_duelo(datos,2)
	datos.player.hpInitial=datos.player.hpMax
	datos.rules["ajustar_ritmo"]=ritmo
	datos.enemy.hpInitial=500
	datos.enemy.hpMax=500
	datos.enemy.attributes.agilidad=1
	return MotorDeCombate.new(REGLAS,datos,func(caras: int) -> int:return caras if caras_maximas else 1)

func ronda(m: MotorDeCombate) -> void:
	m.avanzar();m.responder();m.avanzar()

func correr() -> void:
	var estilo := EstiloDelExplorador.new()
	verificar(estilo.clase=="Explorador" and estilo.arma=="whip" and estilo.nombre_estilo()=="Domador de bestias","clase y arma propias")
	verificar([estilo.salud_maxima(1),estilo.salud_maxima(2),estilo.salud_maxima(3),estilo.salud_maxima(4)]==[15,22,30,37],"salud conserva medias unidades al crecer")
	verificar(not estilo.entrenar("barbaro") and not estilo.equipar("war_spear") and estilo.posturas_disponibles(4).is_empty(),"no cambia de clase ni hereda posturas")
	verificar(not estilo.elegir_activa("descarga_asedio",2,4) and not estilo.elegir_pasiva("heridas_profundas",3),"sin habilidades inventadas de otras clases")
	var c := estilo.cacerias
	verificar(not c.disponible(2) and not c.registrar_victoria("uscita",2),"no caza antes de avistar")
	verificar(not c.avistar("klaimyr") and c.avistar("uscita") and not c.avistar("uscita"),"avistamiento válido único")
	verificar(not c.disponible(2),"avistar no salta la entrega de la primera misión")
	var gestor:=root.get_node("Encargos")
	gestor.desde_diccionario({"encargos":[{"id":"puerto_junco_pescador_lomos","estado":gestor.Estado.COMPLETADO}]})
	verificar(c.asignar("uscita_especial_bajios",1) and c.disponible(1) and not c.registrar_victoria("uscita",1),"el hito habilita el ejemplar, nunca una baja común")
	for i in 7:c.registrar_victoria("escarion",2)
	verificar(c.objetivos_vencidos.is_empty() and not c.vinculo,"no mezcla especies")
	for i in 7:c.registrar_victoria("uscita",2)
	verificar(not c.vinculo,"siete Uscita comunes no sustituyen al ejemplar especial")
	verificar(not c.registrar_victoria("uscita",2,"otro_ejemplar"),"no acepta otro ejemplar de la misma especie")
	verificar(c.registrar_victoria("uscita",2,"uscita_especial_bajios") and c.vinculo and not c.registrar_victoria("uscita",2,"uscita_especial_bajios"),"un único ejemplar entrega una única recompensa")
	verificar(CaceriasDelExplorador.identificar("Uscita Anómalo")=="uscita" and CaceriasDelExplorador.identificar("Capitán Klaimyr").is_empty(),"Anómalo pertenece a su especie, humanoide no es caza")
	var copia := EstiloDelExplorador.new()
	copia.restaurar(JSON.parse_string(JSON.stringify(estilo.a_diccionario())))
	verificar(copia.cacerias.vinculo and copia.cacerias.objetivos_vencidos.size()==1,"JSON conserva cacería y recompensa")
	copia.cacerias.restaurar({"avistadas":["uscita"],"uscita_derrotados":3,"vinculo":true})
	verificar(not copia.cacerias.vinculo,"bandera o contador anterior no regalan la recompensa del especial")
	copia.restaurar({"clase":"Explorador"})
	verificar(copia.cacerias.avistadas.is_empty() and not copia.cacerias.vinculo,"partida anterior sin cacerías empieza pendiente")
	var m := crear()
	verificar(m.jugador.domador != null and m.jugador.datos.abilities.is_empty() and not m.ataque_es_rastreo(),
		"antes de la cacería solo hay ataque básico")
	verificar(m.atacar() and m.historial.size() == 1 and m.jugador.domador.restante(m.jugador) == 0,
		"el básico inicial todavía no marca ni provoca Acoso")
	m = crear(true)
	verificar(m.jugador.datos.abilities.is_empty() and m.ataque_es_rastreo() and m.probabilidad_acierto() == 100.0,
		"Rastrear usa el comando principal con pronóstico certero al obtener el Vínculo")
	verificar(m.atacar() and m.fase == MotorDeCombate.Fase.RESOLVIENDO and m.historial.size() == 2,
		"el rastreo y Acoso consumen una sola principal")
	verificar(m.historial[0].dano == 5 and m.historial[1].evento == "Acoso" and m.historial[1].dano == 3,
		"Rastreo reducido dispara Acoso con las cifras editables")
	verificar(m.jugador.domador.restante(m.jugador) == 3 and not m.atacar(), "marca de tres turnos sin una segunda acción")
	ronda(m)
	verificar(not m.ataque_es_rastreo() and m.jugador.domador.restante(m.jugador) == 2, "marcado cambia Rastrear por ataque normal")
	m.atacar()
	verificar(m.historial[-2].dano == 10 and m.historial[-1].dano == 5,
		"con marca se usa el daño normal y sigue respondiendo el compañero")
	verificar(m.jugador.domador.restante(m.jugador) == 3, "el básico acertado renueva el rastro")
	for turno in 3:
		ronda(m)
		if turno < 2:m.cubrirse()
	verificar(m.jugador.domador.restante(m.jugador) == 0 and m.ataque_es_rastreo(), "Rastrear vuelve al expirar la marca")
	m = crear(true,true)
	m.jugador.domador.rastreo_hasta = 3
	m.atacar()
	verificar(m.historial[0].dano == 20 and m.historial[1].dano == 10, "el ritmo no se aplica dos veces al Acoso")
	m = crear(true,false,false)
	m.atacar()
	verificar(m.historial.size() == 2 and m.historial[0].dano > 0 and m.jugador.domador.restante(m.jugador) == 3,
		"Rastrear no falla con un uno natural")
	m = crear(true,false,false)
	m.jugador.domador.rastreo_hasta = 3
	m.atacar()
	verificar(m.historial.size() == 1 and m.historial[0].dano == 0 and m.jugador.domador.restante(m.jugador) == 2,
		"un básico fallado no alarga el rastro ni provoca Acoso")
	m = crear(true)
	m.rival.pv = 1
	m.atacar()
	verificar(m.fase == MotorDeCombate.Fase.VICTORIA and m.historial.size() == 1, "el compañero no responde contra un rival caído")
	m = crear(true)
	m.rival.pv = 8
	var finales: Array[int] = []
	m.victoria.connect(func() -> void: finales.append(1))
	m.atacar()
	verificar(m.fase == MotorDeCombate.Fase.VICTORIA and m.rival.pv == 0 and finales.size() == 1, "Acoso puede rematar con una sola victoria")
	m.reiniciar()
	verificar(m.jugador.domador.rastreo_hasta==0 and m.jugador.domador.respuesta_en_turno==-1 and m.jugador.datos.vinculo_persecucion,"reintento limpia estados y conserva aprendizaje")
	print("DOMADOR_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
