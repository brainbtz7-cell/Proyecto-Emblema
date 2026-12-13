extends SceneTree
var reglas: ReglasDeCombate=preload("res://nucleo/combate/reglas_especialista.tres")
var comprobaciones:=0
var fallos:=0
func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool,texto: String) -> void:
	comprobaciones+=1
	if not valor:fallos+=1
	print("ASESINO: ",texto," = ",valor)
func crear(nivel:=2, tecnica:="filo_envenenado", pasiva:="", avanzada:="eviscerar", ritmo:=false) -> MotorDeCombate:
	var datos:=reglas.leer();datos.rules.ajustar_ritmo=ritmo
	var estilo:=EstiloDelPicaro.new("asesino")
	estilo.elegir_activa(tecnica,2,nivel)
	if nivel>=3:estilo.elegir_pasiva(pasiva,nivel)
	if nivel>=4:estilo.elegir_activa(avanzada,4,nivel)
	estilo.aplicar_al_duelo(datos,nivel)
	datos.player.hpInitial=datos.player.hpMax
	datos.enemy.hpInitial=1000;datos.enemy.hpMax=1000
	datos.enemy.attributes.agilidad=1;datos.enemy.attributes.fuerza=1
	datos.enemy.patron=["golpe"]
	return MotorDeCombate.new(reglas,datos,func(caras: int) -> int:return caras)
func siguiente(m: MotorDeCombate) -> void:
	if m.fase==MotorDeCombate.Fase.RESOLVIENDO:m.avanzar()
	if m.fase==MotorDeCombate.Fase.RIVAL:m.responder();m.avanzar()
func correr() -> void:
	var estilo:=EstiloDelPicaro.new("asesino")
	verificar(estilo.clase=="Pícaro" and estilo.arma=="dual_daggers" and estilo.salud_maxima(4)==40,"dos dagas y Salud compartida de Pícaro")
	verificar(estilo.kit.activas()[2].size()==4 and estilo.kit.activas()[4].size()==4 and estilo.kit.pasivas().size()==2,"abanicos completos N2/N3/N4")
	verificar(estilo.elegir_activa("filo_envenenado",2,2) and not estilo.elegir_activa("corte_arterial",2,2),"una elección por hito")
	estilo.elegir_pasiva("heridas_profundas",3);estilo.elegir_activa("eviscerar",4,4);estilo.elegir_atributo("agilidad",4)
	var copia:=CatalogoDeClases.restaurar(estilo.a_diccionario()) as EstiloDelPicaro
	verificar(copia.estilo=="asesino" and copia.elecciones["4"]=="eviscerar" and copia.pasiva=="heridas_profundas" and copia.atributo_nivel_4=="agilidad","restaura variante y elecciones propias")
	verificar(not estilo.entrenar("duelista") and not estilo.equipar("shortsword_dagger") and estilo.posturas_disponibles(4).is_empty(),"no cambia variante ni incorpora Posturas")
	var m:=crear()
	var turno:=m.jugador.turno;var pv:=m.rival.pv;var salud:=m.jugador.pv;var ataque:=m.jugador.ataque();var acierto:=m.probabilidad_acierto(2)
	verificar(m.usar(1) and m.fase==MotorDeCombate.Fase.JUGADOR and m.jugador.turno==turno,"Camuflaje gratuito mantiene turno y principal")
	verificar(m.rival.pv==pv and m.jugador.pv==salud and m.historial.is_empty(),"Camuflaje no ataca automáticamente")
	verificar(m.jugador.preparaciones_usadas==1 and not m.usar(1),"límite de preparación y CD sin reinicios")
	verificar(m.jugador.ventaja_defensa==1 and m.jugador.ataque()==ataque+1,"defensa y mejora automática de precisión N2")
	verificar(m.probabilidad_acierto(2)>acierto and m.probabilidad_acierto(1)<0,"acierto del ataque actualizado; insignia sin tirada ficticia")
	var b:=m.jugador.bono_dano()+int(m.jugador.datos.weapon.damageDice.sides)
	verificar(m.usar(2) and m.jugador.turno==turno,"técnica ejecutada en el mismo turno")
	verificar(m.historial.size()==1 and m.historial[0].dano==roundi(b*1.5),"una tirada e impacto, Camuflaje aditivo sobre B")
	verificar(not m.jugador.asesino.camuflado and m.rival.veneno_restante==3,"consume preparación y aplica Veneno")
	var tras_golpe:=m.rival.pv;m.avanzar()
	verificar(m.rival.pv==tras_golpe and m.rival.veneno_restante==3,"Veneno no se adelanta al inicio rival")
	m.responder()
	verificar(m.rival.pv==tras_golpe-2 and m.rival.veneno_restante==2,"Veneno actúa al cierre, sin crítico ni nuevo ataque")
	verificar(not m.jugador.asesino.proteccion and m.jugador.ventaja_defensa==0,"protección consumida al intentar el ataque rival")
	m.avanzar()
	verificar(not m.puede_usar(1) and not m.jugador.asesino.camuflado,"siguiente turno conserva CD y descarta Camuflaje")
	for i in 3:m.cubrirse();siguiente(m)
	verificar(m.jugador.turno==5 and m.puede_usar(1),"CD3 vuelve en T5 tras activación T1")
	verificar(m.rival.veneno_restante==0,"Veneno termina tras tres activaciones")
	m=crear();m.usar(1);m.atacar()
	verificar(m.historial.size()==1 and m.historial[0].basico and m.historial[0].dano==roundi(b*1.5) and not m.jugador.asesino.camuflado,"Camuflaje potencia también el básico sin otra preparación")
	m=crear(4,"filo_envenenado","paciencia_letal");m.usar(2);siguiente(m)
	verificar(m.rival.veneno_restante==2 and m.jugador.turno==2,"Filo deja Veneno aprovechable en la siguiente principal")
	m.usar(1);m.usar(3)
	verificar(m.historial.back().dano==b*3 and m.jugador.turno==2,"Filo seguido de Camuflaje y Eviscerar ocupa dos principales")
	m=crear();m.usar(1);m.cubrirse()
	verificar(not m.jugador.asesino.camuflado and m.jugador.asesino.proteccion,"Guardia descarta bonus ofensivo y conserva protección")
	m.rival.datos.patron=["guardia"];siguiente(m)
	verificar(m.jugador.ventaja_defensa==0,"protección no usada vence al comenzar el siguiente turno")
	m=crear(1);m.usar(1)
	verificar(m.jugador.asesino.precision(m.jugador)==0 and is_equal_approx(m.jugador.asesino.bonus(m.jugador),.5),"insignia N1 sin precisión anticipada")
	m=crear(4,"punalada_oportuna","paciencia_letal");m.usar(1)
	verificar(is_equal_approx(m.jugador.asesino.factor(m.jugador,m.rival,"punalada_oportuna"),2.5),"Oportuna N4 suma condición una vez, Camuflaje y pasiva")
	m.rival.veneno_restante=3;m.rival.sangrado_restante=2;m.rival.ceguera_siguiente=true
	verificar(is_equal_approx(m.jugador.asesino.factor(m.jugador,m.rival,"punalada_oportuna"),2.5),"varios estados no multiplican Oportuna")
	m.usar(3)
	verificar(m.historial.back().dano==b*3,"Eviscerar llega a tres B aditivos sin duplicar por estados")
	for tecnica in ["filo_envenenado","corte_arterial","polvo_cegador","punalada_oportuna"]:
		m=crear(2,tecnica);verificar(m.usar(2) and m.historial.size()==1 and m.fase==MotorDeCombate.Fase.RESOLVIENDO,"activa directa N2: "+tecnica)
	for tecnica in ["doble_incision","eviscerar","humo_asfixiante","paso_humo"]:
		m=crear(4,"filo_envenenado","",tecnica);verificar(m.usar(3) and m.historial.size()==1,"activa directa N4: "+tecnica)
	m=crear(4,"filo_envenenado","heridas_profundas","doble_incision");m.usar(1);m.usar(3)
	verificar(m.rival.sangrado_restante==2 and m.rival.sangrado_dano==2 and m.rival.veneno_restante==3,"Doble Incisión y Heridas aplican un Sangrado, no uno por daga")
	m.rival.veneno_restante=1;m.rival.sangrado_restante=1
	m.jugador.asesino.aplicar_estado(m.jugador,m.rival,"veneno");m.jugador.asesino.aplicar_estado(m.jugador,m.rival,"sangrado")
	verificar(m.rival.veneno_restante==3 and m.rival.sangrado_restante==2 and m.rival.veneno_dano==2,"renovación sin sumar duración o intensidad")
	m=crear(2,"corte_arterial");m.usar(2)
	verificar(m.rival.sangrado_dano==1,"sin pasiva Sangrado conserva un PV")
	m=crear(2,"polvo_cegador");m.usar(2)
	verificar(m.rival.ceguera_siguiente and m.rival.acciones_anuladas==0,"Ceguera no quita acciones")
	m.rival.datos.patron=["guardia"];siguiente(m)
	verificar(m.rival.ceguera_siguiente,"cubrirse no consume Ceguera")
	m.rival.datos.patron=["golpe"];m.cubrirse();siguiente(m)
	verificar(not m.rival.ceguera_siguiente and m.historial.size()==2,"siguiente intento ataca con Desventaja y la consume")
	m=crear(4,"filo_envenenado","paciencia_letal","paso_humo");m.usar(1)
	m.tirar=func(_caras: int) -> int:return 1
	m.usar(3)
	verificar(m.historial.back().resultado=="Fallo" and not m.jugador.asesino.camuflado,"fallo consume la preparación sin repetir ataque")
	verificar(m.jugador.ventaja_defensa==1,"Paso de Humo fallado mantiene protección sin apilarla con Camuflaje")
	m=crear(4,"filo_envenenado","heridas_profundas","humo_asfixiante")
	m.rival.datos.inmunidades=["veneno","sangrado","ceguera"];m.rival.datos.es_jefe=true
	m.usar(1);var mayor:=m.probabilidad_acierto(3);m.usar(3)
	verificar(m.rival.veneno_restante==0 and m.rival.sangrado_restante==0 and not m.rival.ceguera_siguiente,"respeta inmunidades explícitas")
	verificar(m.historial.back().dano>0 and mayor>79 and m.ultimo_mensaje.contains("Inmune"),"Camuflaje sirve contra inmunes y se informa el rechazo")
	m=crear(4,"filo_envenenado","heridas_profundas","doble_incision",true);m.usar(1);m.usar(3)
	tras_golpe=m.rival.pv;m.avanzar()
	verificar(m.rival.pv==tras_golpe,"dos estados esperan que el rival actúe")
	m.responder()
	verificar(m.rival.pv==tras_golpe-4,"ticks fijos sin multiplicador de nivel o Camuflaje")
	m=crear();m.rival.veneno_restante=1;m.rival.veneno_dano=2;m.rival.pv=1
	var victorias:=[0];m.victoria.connect(func() -> void:victorias[0]+=1)
	m.cubrirse();m.avanzar()
	verificar(m.fase==MotorDeCombate.Fase.RIVAL and m.rival.pv==1,"Veneno letal no impide la acción directa pendiente")
	m.responder()
	verificar(m.fase==MotorDeCombate.Fase.VICTORIA and victorias[0]==1 and not m.responder(),"Veneno puede rematar al cierre, una sola victoria")
	m.reiniciar()
	verificar(m.rival.veneno_restante==0 and m.rival.sangrado_restante==0 and not m.jugador.asesino.camuflado,"nuevo encuentro limpia estados y preparación")
	verificar(not copia.a_diccionario().has("camuflado") and not copia.a_diccionario().has("veneno"),"guardado de elecciones sin efectos temporales")
	var asedio:=CombateAsedio.new();m.jugador.veneno_restante=3
	verificar(asedio.tiene_estado_negativo(m.jugador) and asedio.limpiar_estado(m.jugador)=="Veneno eliminado" and m.jugador.veneno_restante==0,"limpieza existente reconoce Veneno")
	print("ASESINO_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
