extends SceneTree
## Pruebas puras: sin aventura, modelos, importaciones ni partida personal.
const REGLAS := preload("res://nucleo/combate/reglas_especialista.tres")
var comprobaciones := 0
var fallos := 0

func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	comprobaciones+=1
	if not valor:fallos+=1
	print("DUELISTA_N4: ",texto," = ",valor)
func crear(n2 := "contrarreplica", n4 := "punto_debil", pasiva := "") -> MotorDeCombate:
	var datos:=REGLAS.leer()
	var estilo:=EstiloDelPicaro.new()
	estilo.elegir_activa(n2,2,4)
	estilo.elegir_activa(n4,4,4)
	if not pasiva.is_empty():estilo.elegir_pasiva(pasiva,4)
	estilo.aplicar_al_duelo(datos,4)
	datos.player.hpInitial=datos.player.hpMax
	datos.rules.ajustar_ritmo=false
	datos.enemy.hpMax=500
	datos.enemy.hpInitial=500
	datos.enemy.attributes.agilidad=1
	return MotorDeCombate.new(REGLAS,datos)
func dados(m: MotorDeCombate, valores: Array[int]) -> void:
	m.tirar=func(_caras: int) -> int:return valores.pop_front() if not valores.is_empty() else 1
func parry_exitoso(m: MotorDeCombate, slot := 1) -> void:
	m.usar(slot);m.avanzar();dados(m,[2,20]);m.responder();m.avanzar()
func ronda(m: MotorDeCombate) -> void:
	m.avanzar();dados(m,[1,20]);m.responder();m.avanzar()
func correr() -> void:
	var estilo:=EstiloDelPicaro.new()
	verificar(estilo.kit.activas()[2].size()==4 and estilo.kit.activas()[4].size()==4 and estilo.kit.pasivas().size()==2,"abanicos completos sin copiar otra clase")
	verificar(not estilo.elegir_activa("contrarreplica",2,1) and not estilo.elegir_activa("punto_debil",4,3),"hitos bloqueados antes del nivel")
	verificar(estilo.elegir_activa("contrarreplica",2,2) and not estilo.elegir_activa("estocada_precisa",2,4),"una técnica N2, sin reemplazo gratuito")
	verificar(not estilo.elegir_pasiva("ojo_entrenado",2) and estilo.elegir_pasiva("ojo_entrenado",3) and not estilo.elegir_pasiva("guardia_estudiada",3),"una pasiva desde N3")
	verificar(estilo.elegir_activa("punto_debil",4,4) and estilo.elegir_atributo("agilidad",4),"técnica y atributo independientes N4")
	var copia: EstiloConHitos=CatalogoDeClases.restaurar(JSON.parse_string(JSON.stringify(estilo.a_diccionario())))
	verificar(copia.elecciones==estilo.elecciones and copia.pasiva==estilo.pasiva and copia.atributo_nivel_4=="agilidad","guardar y continuar conserva elecciones")
	copia.restaurar({"clase":"Pícaro","activas":{"2":"marca_rastreo","4":"punto_debil"},"pasiva":"linea_inmovil"})
	verificar(not copia.elecciones.has("2") and copia.pasiva.is_empty() and copia.elecciones["4"]=="punto_debil","rechaza habilidades ajenas al cargar")
	copia.restaurar({"clase":"Pícaro"})
	verificar(copia.elecciones.is_empty() and copia.pasiva.is_empty(),"guardado antiguo no regala elecciones")
	var m:=crear()
	verificar(m.jugador.datos.abilities.size()==3 and m.jugador.habilidad(1).id=="parry","Parry y dos técnicas en sus casillas")
	verificar(not m.puede_usar(2) and not m.usar(2),"Contrarréplica exige Parry exitoso previo")
	parry_exitoso(m)
	verificar(m.jugador.duelista.lecturas==1 and m.puede_usar(2),"fallo numérico habilita Contrarréplica en el turno siguiente")
	m.cambiar_guardia_duelo("cerrada")
	verificar(m.usar(2) and m.jugador.duelista.parry_activo and not m.atacar(),"Contrarréplica activa Parry y consume una sola principal")
	m.avanzar();dados(m,[2,20,20,1]);m.responder()
	verificar(m.historial.size()==5 and m.historial.back().evento=="Contrarréplica" and m.historial.back().dano==11,"respuesta con daño completo incluso en cerrada")
	verificar(m.jugador.duelista.lecturas==2 and m.fase==MotorDeCombate.Fase.RESOLVIENDO,"respuesta no gasta Lecturas ni concede turno")
	verificar(not m.jugador.duelista.responder(m.rival.turno),"tope de una respuesta por turno enemigo")
	m.avanzar()
	verificar(not m.puede_usar(2) and not m.jugador.duelista.parry_activo,"enfriamiento y Parry no se renueva solo")
	parry_exitoso(m)
	verificar(m.historial.back().evento=="Contrarréplica" and m.jugador.duelista.lecturas==3,"segundo turno de ventana permite otro Parry y respuesta")
	var cantidad:=m.historial.size()
	parry_exitoso(m)
	verificar(m.historial.size()==cantidad+2 and m.historial.back().get("parry_exitoso",false),"ventana vencida no añade respuestas")
	verificar(m.puede_usar(2),"CD de dos turnos completos, con condición renovada")
	m=crear();m.usar(1);m.avanzar();dados(m,[1,20]);m.responder();m.avanzar()
	verificar(not m.puede_usar(2),"fallo automático no habilita Contrarréplica")
	m=crear();parry_exitoso(m);m.usar(2);m.avanzar();dados(m,[20,1]);m.responder()
	verificar(m.historial.back().evento!="Contrarréplica","impacto rival no dispara respuesta")
	m=crear();parry_exitoso(m);m.usar(2);m.avanzar();m.rival.pv=1
	var victorias: Array[int]=[]
	m.victoria.connect(func() -> void:victorias.append(1))
	dados(m,[2,20,20,1]);m.responder()
	verificar(m.fase==MotorDeCombate.Fase.VICTORIA and victorias.size()==1,"respuesta puede rematar con una sola victoria")
	m.reiniciar()
	verificar(m.jugador.duelista.lecturas==0 and m.jugador.duelista.respuesta_hasta==0 and not m.puede_usar(2),"reinicio limpia ventana y requisito")
	for n2: String in estilo.kit.activas()[2]:
		for n4: String in estilo.kit.activas()[4]:
			m=crear(n2,n4)
			verificar(m.jugador.habilidad(2).id==n2 and m.jugador.habilidad(3).id==n4,"equipa combinación %s / %s"%[n2,n4])
	m=crear("estocada_precisa")
	verificar(m.probabilidad_acierto(2)>m.probabilidad_acierto(),"pronóstico incluye precisión real de Estocada")
	var previsto: int=m._ajustes_ataque(m.jugador,m.rival,false,{"habilidad_duelista":"estocada_precisa"}).ataque
	dados(m,[10,1,4]);m.usar(2)
	verificar(m.historial.back().ataque==10+previsto and not m.atacar(),"tirada coincide con pronóstico y técnica ya ataca")
	m=crear("finta_apertura");dados(m,[10,1,4]);m.usar(2)
	verificar(m.rival.reducciones_defensa.get("finta_duelista",0)==1,"Finta acertada reduce Defensa")
	m.rival.reducciones_defensa["otro_efecto"]=2;ronda(m)
	verificar(not m.rival.reducciones_defensa.has("finta_duelista") and m.rival.reducciones_defensa.has("otro_efecto"),"Finta vence al próximo turno sin borrar efectos ajenos")
	m=crear("finta_apertura");dados(m,[1,20]);m.usar(2)
	verificar(not m.rival.reducciones_defensa.has("finta_duelista"),"Finta fallida no debilita")
	m=crear("corte_contrapie")
	var factor:=m.jugador.duelista.factor("corte_contrapie")
	m.cambiar_guardia_duelo("cerrada")
	verificar(m.jugador.duelista.factor("corte_contrapie")==factor+.25,"Contrapié premia cambio de Guardia del mismo turno")
	m.cubrirse();ronda(m)
	verificar(m.jugador.duelista.factor("corte_contrapie")==factor,"bonus no persiste al turno siguiente")
	m=crear("estocada_precisa","punto_debil","ojo_entrenado")
	var ataque:=m.jugador.ataque();m.jugador.duelista.lecturas=2
	verificar(m.jugador.ataque()==ataque+3,"Ojo suma precisión con dos Lecturas")
	m.cambiar_guardia_duelo("cerrada")
	verificar(m.jugador.ataque()==ataque+1,"Ojo también funciona en cerrada")
	m=crear("estocada_precisa","punto_debil","guardia_estudiada")
	var defensa:=m.jugador.defensa();m.cambiar_guardia_duelo("cerrada")
	verificar(m.jugador.defensa()==defensa,"Guardia estudiada exige al menos una Lectura")
	m.jugador.duelista.lecturas=1
	verificar(m.jugador.defensa()==defensa+2,"Guardia estudiada se suma a Lecturas")
	m=crear();factor=m.jugador.duelista.factor("punto_debil");m.jugador.duelista.lecturas=3
	verificar(m.jugador.duelista.factor("punto_debil")==factor+.25,"Punto débil premia Lecturas completas")
	dados(m,[10,1,4]);m.usar(3)
	verificar(m.jugador.duelista.lecturas==3,"Punto débil no consume Lecturas")
	m=crear("estocada_precisa","contratiempo");m.usar(3)
	verificar(m.jugador.duelista.parry_activo and m.rival.desventaja_siguiente and m.probabilidad_acierto(3)<0,"Contratiempo protege y debilita el siguiente ataque")
	m.avanzar();dados(m,[20,2,20]);m.responder()
	verificar(m.historial.back().ofensivo==2 and not m.rival.desventaja_siguiente,"rival usa Desventaja real, una sola vez")
	m=crear("estocada_precisa","corte_precision")
	m.rival.equipar({"id":"prueba","slot":"torso","defense":2})
	m.jugador.desventaja_siguiente=true;m.jugador.ceguera_siguiente=true
	verificar(m.probabilidad_acierto(3)>m.probabilidad_acierto(),"Corte de precisión refleja penetración y omite Desventaja en ayuda")
	dados(m,[10,1,4]);m.usar(3)
	verificar(m.historial.back().penetracion==1 and not m.jugador.desventaja_siguiente and not m.jugador.ceguera_siguiente,"Corte penetra armadura y consume estados del intento")
	m=crear("estocada_precisa","remate_apertura");factor=m.jugador.duelista.factor("remate_apertura")
	m.cambiar_guardia_duelo("cerrada")
	verificar(factor==1.5 and m.jugador.duelista.factor("remate_apertura")==1.0,"Remate premia apertura sin reducir técnicas en cerrada")
	print("DUELISTA_N4_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
