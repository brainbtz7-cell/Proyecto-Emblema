extends SceneTree
## Reglas puras: dos acciones antes de pasivos y orden por causante, sin aventura ni modelos.
const REGLAS := preload("res://nucleo/combate/reglas_especialista.tres")
var comprobaciones := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	comprobaciones+=1
	if not valor:fallos+=1
	print("CIERRE: ",texto," = ",valor)
func crear(variante := "especialista",rapido := true) -> MotorDeCombate:
	var datos:=REGLAS.leer()
	var estilo: EstiloDelGuerrero=EstiloDelClerigo.new(variante) if variante in ["asedio","muro"] else EstiloDelPicaro.new("asesino") if variante=="asesino" else EstiloDelGuerrero.new()
	estilo.aplicar_al_duelo(datos,4)
	datos.rules.ajustar_ritmo=false
	datos.player.hpMax=1000;datos.player.hpInitial=1000
	datos.enemy.hpMax=1000;datos.enemy.hpInitial=1000
	datos.player.attributes.agilidad=20 if rapido else 1
	datos.enemy.attributes.agilidad=1 if rapido else 20
	datos.enemy.patron=["guardia"]
	return MotorDeCombate.new(REGLAS,datos,func(caras: int) -> int:return caras)
func ronda(m: MotorDeCombate) -> void:
	if m.fase==MotorDeCombate.Fase.JUGADOR:m.cubrirse()
	else:m.responder()
	m.avanzar()
	if m.fase==MotorDeCombate.Fase.JUGADOR:m.cubrirse()
	else:m.responder()
	m.avanzar()
func pasivos(m: MotorDeCombate) -> Array[Dictionary]:
	var resultado: Array[Dictionary]=[]
	for e: Dictionary in m.historial:
		if e.get("instancia","")=="pasivos":resultado.append(e)
	return resultado
func correr() -> void:
	var m:=crear("asedio")
	m.cubrirse()
	verificar(m.historial.is_empty() and m.ronda==1,"aura no pulsa tras la primera acción")
	m.avanzar()
	verificar(m.historial.is_empty() and m.fase==MotorDeCombate.Fase.RIVAL,"iniciar el rival no aplica pasivos")
	m.responder()
	verificar(pasivos(m).size()==1 and m.historial.back().evento=="Aura de Asedio" and m.historial.back().ronda==1,"ambas acciones cierran con un pulso")
	verificar(m.rival.pv==999 and m.ronda==2,"pulso calibrado y ronda avanzada una vez")
	verificar(not m.responder() and not m.atacar(),"doble clic no repite acciones ni cierre")
	m.avanzar()
	verificar(pasivos(m).size()==1 and m.jugador.asedio.cargas==2,"regenerar cargas no agrega un pulso anticipado")
	m=crear("asedio",false);m.responder()
	verificar(m.historial.is_empty() and m.jugador.asedio.cargas==0,"rival rápido actúa sin aura anticipada")
	m.avanzar();m.atacar()
	verificar(m.historial.size()==2 and m.historial[0].instancia=="directos" and m.historial[1].instancia=="pasivos","jugador lento cierra después de su daño directo")
	verificar(m.historial[1].pv_rival_antes==m.historial[0].pv_rival and m.historial[1].pv_rival<m.historial[0].pv_rival,"historial separa PV directos y pasivos")
	for rapido in [true,false]:
		m=crear("especialista",rapido)
		m.jugador.sangrado_restante=1;m.jugador.sangrado_dano=2
		m.rival.veneno_restante=1;m.rival.veneno_dano=3
		ronda(m)
		var e:=pasivos(m)
		verificar(e.size()==2 and e[0].propio==rapido and e[0].fuente_iniciativa>e[1].fuente_iniciativa,"ordena por Iniciativa del causante; rápido propio=%s"%rapido)
		verificar(e[0].evento==("Veneno" if rapido else "Sangrado"),"no usa la Iniciativa del afectado")
		verificar(m.jugador.pv==998 and m.rival.pv==997,"ambos daños persisten y se aplican exactamente una vez")
		m=crear("especialista",rapido)
		m.jugador.pv=1;m.rival.pv=1
		m.jugador.sangrado_restante=1;m.jugador.sangrado_dano=1
		m.rival.veneno_restante=1;m.rival.veneno_dano=1
		var finales: Array[String]=[]
		m.victoria.connect(func() -> void:finales.append("victoria"))
		m.derrota.connect(func() -> void:finales.append("derrota"))
		ronda(m)
		verificar(finales==(["victoria"] if rapido else ["derrota"]) and pasivos(m).size()==1,"baja del primer pasivo cancela el resto; rápido propio=%s"%rapido)
		verificar((m.jugador.pv==1 if rapido else m.rival.pv==1),"el muerto no alcanza a ejecutar su pasivo")
	m=crear();m.datos.player.attributes.agilidad=10;m.datos.enemy.attributes.agilidad=10;m.reiniciar()
	m.jugador.sangrado_restante=1;m.rival.veneno_restante=1;m.rival.veneno_dano=1
	ronda(m)
	verificar(pasivos(m)[0].propio,"empate conserva prioridad del jugador")
	m=crear()
	m.datos.player.attributes.agilidad=10;m.datos.enemy.attributes.agilidad=12
	m.datos.player["bonos_companero"]={"iniciativa":3};m.reiniciar()
	m.rival.sangrado_restante=1;m.jugador.veneno_restante=1;m.jugador.veneno_dano=1
	ronda(m)
	verificar(pasivos(m)[0].propio and pasivos(m)[0].fuente_iniciativa==13,"el orden incluye el bono de Iniciativa del acompañante")
	m=crear();m.rival.sangrado_restante=2;m.rival.sangrado_dano=1
	m.cubrirse();m.avanzar()
	verificar(m.rival.sangrado_restante==2 and m.rival.pv==1000,"Sangrado espera al rival en vez de dañarlo al iniciar")
	m.responder()
	verificar(m.rival.sangrado_restante==1 and m.rival.pv==999,"primer cierre consume una duración")
	m.avanzar();ronda(m)
	verificar(m.rival.sangrado_restante==0 and m.rival.pv==998,"segundo cierre consume la otra duración")
	ronda(m)
	verificar(m.rival.pv==998 and pasivos(m).size()==2,"estado agotado no vuelve a causar daño")
	m=crear();m.rival.veneno_restante=1;m.rival.veneno_dano=2;m.rival.acciones_anuladas=1
	ronda(m)
	verificar(m.rival.pv==998 and m.rival.acciones_anuladas==0,"perder la acción por aturdimiento también permite cerrar la ronda")
	m=crear("asesino");m.rival.veneno_restante=1;m.rival.veneno_dano=2
	m.usar(1)
	verificar(m.fase==MotorDeCombate.Fase.JUGADOR and m.rival.pv==1000 and m.ronda==1,"preparación gratuita no cuenta como principal")
	m.cubrirse();m.avanzar();m.responder()
	verificar(pasivos(m).size()==1,"el cierre tras preparación ocurre una sola vez")
	m=crear("asedio");m.rival.pv=1;m.rival.veneno_restante=1;m.rival.veneno_dano=3
	m.atacar()
	verificar(m.fase==MotorDeCombate.Fase.VICTORIA and pasivos(m).is_empty() and m.rival.veneno_restante==1,"daño directo letal cancela aura y estados pendientes")
	m.reiniciar()
	verificar(m.ronda==1 and pasivos(m).is_empty() and not m._actuo_jugador and not m._actuo_rival,"reinicio limpia instancias y ronda")
	m=crear("muro",false);m.rival.sangrado_restante=1;m.rival.sangrado_dano=1;m.rival.datos.patron=["golpe"]
	m.atacar()
	verificar(m.historial.is_empty() and not m._actuo_jugador,"Muro lento elige antes pero no ejecuta aún")
	m.avanzar();m.responder()
	verificar(m.historial.size()==3 and not m.historial[0].propio and m.historial[1].propio and m.historial[2].instancia=="pasivos","Muro diferido: golpe rival, golpe propio y recién Sangrado")
	verificar(m.ronda==2,"acción diferida no cierra dos veces")
	m=crear("asedio")
	m.datos.enemy["class"]="Clérigo";m.datos.enemy.variant="Asedio";m.reiniciar()
	m.jugador.veneno_restante=1;m.jugador.veneno_dano=1;m.rival.sangrado_restante=1
	ronda(m)
	var eventos:=pasivos(m)
	verificar(eventos.size()==4 and eventos[0].tipo=="aura" and eventos[1].tipo=="sangrado" and eventos[2].tipo=="aura" and eventos[3].tipo=="veneno","agrupa aura y estados por causante, orden estable dentro de cada fuente")
	verificar(eventos[0].propio and eventos[1].propio and not eventos[2].propio and not eventos[3].propio,"dos auras no se resuelven todas antes de los estados del actor prioritario")
	print("CIERRE_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
