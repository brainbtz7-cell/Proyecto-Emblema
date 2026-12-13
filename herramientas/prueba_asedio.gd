extends SceneTree
var fallos:=0
var comprobaciones:=0
var reglas: ReglasDeCombate=preload("res://nucleo/combate/reglas_especialista.tres")

func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool, texto: String) -> void:
	comprobaciones+=1
	print("ASEDIO: ",texto," = ",valor)
	if not valor:fallos+=1

func crear(nivel:=2, tecnica:="descarga_asedio", pasiva:="", avanzada:="detonacion_asedio") -> MotorDeCombate:
	var datos:=reglas.leer()
	datos.rules["ajustar_ritmo"]=false
	var estilo:=EstiloDelClerigo.new("asedio")
	estilo.elegir_activa(tecnica,2,nivel)
	if nivel>=3 and not pasiva.is_empty():estilo.elegir_pasiva(pasiva,nivel)
	if nivel>=4:estilo.elegir_activa(avanzada,4,nivel)
	estilo.aplicar_al_duelo(datos,nivel)
	datos.player.hpInitial=datos.player.hpMax
	datos.enemy.hpInitial=500
	datos.enemy.hpMax=500
	datos.enemy.attributes.agilidad=1
	return MotorDeCombate.new(reglas,datos,func(caras: int) -> int:return caras)

func ronda(m: MotorDeCombate) -> void:
	m.avanzar()
	m.responder()
	m.avanzar()

func correr() -> void:
	var m:=crear(1)
	verificar(m.jugador.asedio.cargas==1 and m.jugador.asedio.maximo==1,"primera carga en N1 y máximo igual al nivel")
	verificar(m.jugador.datos.hpMax==20 and m.jugador.datos.weapon.id=="scepter_shield" and m.jugador.datos.offensiveAttribute=="resonancia","vida de Clérigo y cetro mágico por Resonancia")
	verificar(m.jugador.datos.abilities.is_empty() and not m.usar(1),"aura automática no ocupa una activa ni admite gastar una principal")
	verificar(m.jugador.asedio.aura and m.historial.is_empty() and m.fase==MotorDeCombate.Fase.JUGADOR,"aura inicia activa sin daño o turno de preparación")
	verificar(m.atacar() and m.historial.size()==1,"primera acción permite básico sin adelantar el pulso")
	verificar(m.historial[0].dano==5,"básico N1 máximo es d4 más Resonancia, sin fijo elevado")
	ronda(m)
	verificar(m.historial.back().tipo=="aura" and m.historial.back().dano==1,"pulso calibrado al cierre después de la acción rival")
	verificar(m.jugador.asedio.cargas==1 and not m.puede_usar(1),"tope de cargas y aura no reactivable")
	m=crear()
	var ataque:=m.jugador.ataque()
	var defensa:=m.jugador.defensa()
	verificar(not m.puede_usar(2) and not m.usar(2) and m.jugador.espera(2)==0,"sin cargas no consume acción ni enfriamiento")
	m.cubrirse()
	ronda(m)
	verificar(m.jugador.asedio.cargas==2 and m.jugador.ataque()==ataque and m.jugador.defensa()==defensa+1,"cargas pares suman Defensa, sin duplicar Ataque")
	var antes:=m.historial.size()
	m.usar(2)
	verificar(m.jugador.asedio.cargas==0 and m.historial.size()==antes+1,"gastar todas las cargas impide pulso adicional")
	verificar(m.jugador.ataque()==ataque-1 and m.jugador.defensa()==defensa,"bonos se recalculan inmediatamente tras gastar")
	ronda(m)
	verificar(m.jugador.asedio.cargas==1 and m.jugador.espera(2)==2,"regenera una carga y respeta CD")
	m=crear(2,"transfusion_arcana")
	verificar(not m.puede_usar(2),"no gasta curación con Salud completa")
	m.jugador.pv=28
	m.usar(2)
	verificar(m.jugador.pv==30 and m.jugador.asedio.cargas==0,"cura sin exceder Salud y consume carga")
	m=crear(2,"guardia_carga")
	m.usar(2)
	verificar(m.jugador.ventaja_defensa==1,"Guardia de Carga concede Ventaja defensiva")
	m.avanzar()
	m.tirar=func(_caras: int) -> int:return 1
	m.responder()
	verificar(m.jugador.asedio.cargas==1,"un fallo rival recupera la carga")
	m.avanzar()
	verificar(m.jugador.ventaja_defensa==0 and m.jugador.asedio.cargas==2,"vence Ventaja en el próximo turno y conserva regeneración")
	m=crear(2,"sello_debilitante")
	m.usar(2)
	verificar(m.rival.desventaja_siguiente,"Sello Debilitante prepara Desventaja, sin negar turno")
	ronda(m)
	verificar(not m.rival.desventaja_siguiente,"Desventaja se consume en el ataque rival")
	m=crear(3,"descarga_asedio","aura_intensificada")
	m.cubrirse()
	ronda(m)
	verificar(m.historial.back().dano==2,"pasiva de daño añade uno al aura completa")
	m=crear(3,"descarga_asedio","vampirismo_resonante")
	m.jugador.pv=10
	m.rival.pv=2
	m.atacar()
	verificar(m.jugador.pv==10 and is_equal_approx(m.jugador.asedio.fraccion_robada,.5),"robo usa daño efectivo sin sobrecurar por exceso de daño")
	m=crear(4)
	m.jugador.asedio.cargas=4
	var cargas:=m.jugador.asedio.cargas
	m.seleccionar_coste(3,2)
	var probabilidad:=m.probabilidad_acierto(3)
	m.seleccionar_coste(3,4)
	verificar(m.probabilidad_acierto(3)<probabilidad and m.jugador.asedio.cargas==cargas,"pronóstico cuenta los bonos después del gasto sin consumir cargas")
	verificar(not m.seleccionar_coste(3,5),"rechaza coste fuera de rango")
	m.jugador.asedio.aura=true
	m.usar(3)
	verificar(m.jugador.asedio.cargas==0 and m.jugador.asedio.vulnerable_hasta==2,"Detonación de cuatro deja Vulnerable para el próximo pulso")
	ronda(m)
	m.cubrirse()
	ronda(m)
	verificar(m.historial.back().tipo=="aura" and m.historial.back().dano==2 and m.jugador.asedio.vulnerable_hasta==0,"Vulnerable potencia el pulso siguiente antes de vencer")
	m=crear(4,"descarga_asedio","","bastion_resonante")
	m.jugador.asedio.cargas=3
	m.seleccionar_coste(3,3)
	m.usar(3)
	verificar(m.jugador.asedio.barrera==12 and m.jugador.ventaja_defensa==1,"Bastión de tres cargas crea barrera y Ventaja")
	var vida:=m.jugador.pv
	m.avanzar()
	m.responder()
	verificar(m.jugador.pv==vida and m.jugador.asedio.cargas==1 and m.jugador.asedio.barrera<12,"absorción completa conserva PV y devuelve carga")
	m.avanzar()
	verificar(m.jugador.asedio.barrera==0 and m.jugador.ventaja_defensa==0,"barrera y Ventaja vencen en el siguiente turno")
	m=crear(4,"descarga_asedio","","transfusion_profunda")
	m.jugador.asedio.cargas=4
	m.jugador.sangrado_restante=2
	m.jugador.herida=true
	m.seleccionar_coste(3,4)
	verificar(m.puede_usar(3),"curación profunda completa puede usarse para limpiar un estado")
	m.usar(3)
	verificar(m.jugador.sangrado_restante==0 and m.jugador.herida,"cuatro cargas limpian exactamente un estado")
	m=crear(4,"descarga_asedio","","sello_ruina")
	m.jugador.asedio.cargas=3
	m.seleccionar_coste(3,3)
	m.usar(3)
	verificar(m.rival.reducciones_defensa.size()==1 and m.jugador.asedio.ruina_vence_en==4,"Ruina de tres cargas dura tres turnos, sin apilar")
	for i in 3:
		ronda(m)
		if i<2:m.cubrirse()
	verificar(not m.rival.reducciones_defensa.has("sello_ruina"),"debilitación de Ruina vence en el turno previsto")
	m.reiniciar()
	verificar(m.jugador.asedio.aura and m.jugador.asedio.cargas==1 and m.jugador.asedio.barrera==0,"reintento reactiva aura desde cero sin conservar cargas ni barreras")
	m=crear(4)
	m.jugador.asedio.cargas=2
	m.seleccionar_coste(3,4)
	verificar(not m.puede_usar(3) and m.puede_elegir_coste(3),"un coste previo alto no bloquea las alternativas asequibles")
	var datos:=reglas.leer()
	EstiloDelClerigo.new("asedio").aplicar_al_duelo(datos,3)
	datos.enemy.attributes.agilidad=20
	m=MotorDeCombate.new(reglas,datos,func(caras: int) -> int:return caras)
	verificar(m.fase==MotorDeCombate.Fase.RIVAL and m.jugador.asedio.aura and m.jugador.asedio.cargas==0 and m.jugador.asedio.maximo==3,"rival más rápido no concede cargas antes del primer turno propio")
	m.responder()
	m.avanzar()
	verificar(m.jugador.asedio.cargas==1,"primer turno propio genera exactamente una carga")
	m=crear()
	m.rival.pv=1
	m.jugador.asedio.aura=true
	m.jugador.asedio.cargas=2
	m.usar(2)
	verificar(m.fase==MotorDeCombate.Fase.VICTORIA and m.historial.size()==1,"un remate de hechizo evita un segundo pulso sobre el rival muerto")
	print("ASEDIO_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
