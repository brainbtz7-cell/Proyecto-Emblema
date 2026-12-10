extends SceneTree
var fallos := 0
var total := 0
const REGLAS := preload("res://nucleo/combate/reglas_especialista.tres")
const PERFIL := preload("res://nucleo/combate/reglas_de_encuentro_ciclico.gd")
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	total+=1
	if not valor:fallos+=1
	print("CICLO · ",texto," = ",valor)
func crear(ciclico := true) -> MotorDeCombate:
	var datos := REGLAS.leer()
	datos.rules.ajustar_ritmo=false
	datos.player.hpMax=10000
	datos.player.hpInitial=10000
	datos.enemy.hpMax=10000
	datos.enemy.hpInitial=10000
	datos.player.attributes.agilidad=100
	datos.enemy.attributes.agilidad=0
	datos.enemy["es_jefe"]=true
	if ciclico:datos.enemy["encuentro_ciclico"]=PERFIL.new().crear()
	return MotorDeCombate.new(REGLAS,datos,func(_caras: int) -> int:return 1)
func ronda(m: MotorDeCombate) -> void:
	m.cubrirse()
	m.avanzar()
	m.responder()
	m.avanzar()
func correr() -> void:
	var m := crear(false)
	verificar(m.encuentro==null,"los encuentros ordinarios no equipan el componente")
	m=crear()
	verificar(m.encuentro.rondas==0 and not m.puede_retirar_anclaje(),"estado inicial sin piedad ni inmovilización")
	for i in 3:
		ronda(m)
		verificar(m.encuentro.rondas==i+1,"una ronda por acción rival %d"%(i+1))
	verificar(m.encuentro.inmovilizaciones==1 and m.encuentro.inmovilizado,"primer mecanismo tras la tercera acción")
	verificar(is_equal_approx(m.probabilidad_acierto(),100),"pronóstico de acierto garantizado")
	m.atacar()
	var golpe: Dictionary=m.historial.back()
	verificar(golpe.resultado=="Impacto" and int(golpe.ofensivo)==1,"un 1 natural acierta con mecanismo")
	verificar(golpe.resultado!="Crítico","el mecanismo no regala un crítico")
	verificar(not m.encuentro.inmovilizado and m.encuentro.obstaculo,"el impacto libera y deja un solo obstáculo")
	m.avanzar();m.responder();m.avanzar()
	verificar(not m.puede_atacar() and is_zero_approx(m.probabilidad_acierto()),"la obstrucción tiene efecto real y pronóstico coherente")
	verificar(m.despejar_obstaculo() and not m.encuentro.obstaculo and m.fase==MotorDeCombate.Fase.RESOLVIENDO,"despejar consume la principal y abre el paso")
	m.avanzar();m.responder();m.avanzar()
	m.rival.acciones_anuladas=5
	verificar(m.rival.concentrado,"carga anunciada antes del golpe potente")
	m.cubrirse();m.avanzar();m.responder();m.avanzar()
	verificar(m.encuentro.rondas==6 and m.encuentro.inmovilizaciones==2 and m.rival.acciones_anuladas==0,"aturdimiento no interrumpe la carga y el mecanismo mantiene su ciclo")
	while m.encuentro.rondas<12:ronda(m)
	verificar(m.puede_retirar_anclaje() and m.rival.pv>0,"cuarta inmovilización abre piedad con rival vivo")
	verificar(m.encuentro.resumen().contains("Ronda 12/15"),"la respuesta de piedad se rotula en la ronda 12, no 13")
	var pv := m.rival.pv
	verificar(m.retirar_anclaje() and m.fase==MotorDeCombate.Fase.VICTORIA and m.encuentro.resolucion=="piedad" and m.rival.pv==pv,"piedad termina sin simular una muerte ni daño")
	verificar(not m.retirar_anclaje(),"resolución única")
	m=crear()
	while m.encuentro.rondas<15:ronda(m)
	verificar(m.fase==MotorDeCombate.Fase.JUGADOR and m.encuentro.inmovilizado,"después de la acción rival 15 todavía se puede responder al mecanismo")
	m.cubrirse();m.avanzar()
	verificar(m.fase==MotorDeCombate.Fase.DERROTA and m.encuentro.rondas==15,"no existe una acción rival 16")
	m=crear()
	for i in 3:ronda(m)
	m.rival.pv=1
	m.atacar()
	verificar(m.fase==MotorDeCombate.Fase.VICTORIA and m.encuentro.resolucion=="muerte" and not m.puede_retirar_anclaje(),"muerte y piedad son resoluciones excluyentes")
	m=crear()
	m.encuentro.obstaculo=true
	m.jugador.datos.weapon["tipo"]="magico"
	verificar(m.puede_atacar() and m.probabilidad_acierto()>0,"la magia a distancia puede ignorar la obstrucción")
	m.encuentro.inmovilizado=true
	m.encuentro.consumir_impacto()
	verificar(m.encuentro.obstaculo,"crear otro obstáculo reemplaza el anterior")
	m=crear()
	for i in 3:ronda(m)
	m.tirar=func(caras: int) -> int:return caras
	m.atacar()
	verificar(m.historial.back().resultado=="Crítico","el mecanismo conserva un crítico natural sin concederlo automáticamente")
	m=crear()
	for i in 12:ronda(m)
	m.cubrirse();m.avanzar();m.responder();m.avanzar()
	verificar(not m.puede_retirar_anclaje() and not m.encuentro.inmovilizado,"ceder la principal cierra la cuarta ventana de piedad")
	print("CICLO_FINAL: ",fallos==0," · ",total," comprobaciones")
	quit(0 if fallos==0 else 1)
