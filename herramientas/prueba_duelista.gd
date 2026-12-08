extends SceneTree
var reglas: ReglasDeCombate=preload("res://nucleo/combate/reglas_especialista.tres")
var comprobaciones:=0
var fallos:=0
func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool,texto: String) -> void:
	comprobaciones+=1
	if not valor:fallos+=1
	print("DUELISTA: ",texto," = ",valor)
func crear() -> MotorDeCombate:
	var datos:=reglas.leer()
	datos.rules["ajustar_ritmo"]=false
	EstiloDelPicaro.new().aplicar_al_duelo(datos,2)
	datos.player.hpInitial=datos.player.hpMax
	datos.enemy.hpInitial=200
	datos.enemy.hpMax=200
	datos.enemy.attributes.agilidad=1
	return MotorDeCombate.new(reglas,datos)
func dados(m: MotorDeCombate, valores: Array[int]) -> void:
	m.tirar=func(_caras: int) -> int:return valores.pop_front() if not valores.is_empty() else 1
func correr() -> void:
	var e:=EstiloDelPicaro.new()
	verificar(e.clase=="Pícaro" and e.estilo=="duelista" and e.arma=="shortsword_dagger","clase, estilo y armas propios")
	verificar(e.salud_maxima(1)==16 and e.salud_maxima(2)==24 and e.salud_maxima(3)==32,"Salud documental 16 y +8")
	verificar(e.posturas_disponibles(4).is_empty() and not e.equipar_postura("escorpion",4),"sin Posturas de Guerrero")
	verificar(not e.entrenar("especialista") and not e.equipar("war_spear"),"la clase no cambia ni admite lanza")
	verificar(not e.elegir_activa("descarga_asedio",2,4) and not e.elegir_pasiva("linea_inmovil",4),"no inventa habilidades de otras clases")
	verificar(not e.tiene_pasiva_pendiente(3),"no pide elegir una pasiva sin diseño")
	verificar(e.elegir_atributo("agilidad",4) and not e.elegir_atributo("fuerza",4),"atributo común N4, una elección")
	var restaurado:=CatalogoDeClases.restaurar(e.a_diccionario())
	verificar(restaurado is EstiloDelPicaro and restaurado.atributo_nivel_4=="agilidad","restaura tipo propio y atributo")
	var m:=crear()
	verificar(m.jugador.duelista!=null and m.jugador.duelista.lecturas==0 and m.jugador.duelista.guardia=="apertura","núcleo inicia sin Lecturas y en apertura")
	verificar(m.jugador.datos.offensiveAttribute=="agilidad" and m.jugador.datos.abilities.size()==1,"usa Agilidad y solo Parry")
	var ataque:=m.jugador.ataque()
	var defensa:=m.jugador.defensa()
	m.jugador.duelista.lecturas=2
	verificar(m.jugador.ataque()==ataque+2 and m.jugador.defensa()==defensa,"apertura suma Ataque por Lectura")
	verificar(m.cambiar_guardia_duelo("cerrada") and m.fase==MotorDeCombate.Fase.JUGADOR,"cambio gratuito no consume acción")
	verificar(m.jugador.ataque()==ataque and m.jugador.defensa()==defensa+2 and m.jugador.duelista.lecturas==2,"cerrada convierte las Lecturas en Defensa sin gastarlas")
	verificar(not m.cambiar_guardia_duelo("apertura"),"solo un cambio por turno")
	var pv:=m.rival.pv
	verificar(m.usar(1) and m.fase==MotorDeCombate.Fase.RESOLVIENDO,"Parry consume la principal")
	verificar(m.jugador.defensa()==defensa+6 and m.rival.pv==pv,"Parry suma cuatro sin atacar")
	m.avanzar()
	verificar(not m.cambiar_guardia_duelo("apertura"),"no cambia en turno rival")
	dados(m,[2,20,1]);m.responder()
	verificar(m.jugador.duelista.lecturas==3 and m.historial.back().get("parry_exitoso",false),"fallo numérico contra Parry concede una Lectura")
	verificar(m.historial.size()==2 and m.rival.pv==pv,"no hay contraataque automático")
	m.avanzar()
	verificar(not m.jugador.duelista.parry_activo and m.jugador.duelista.lecturas==3,"vence Parry y conserva Lecturas")
	verificar(m.puede_usar(1) and m.cambiar_guardia_duelo("apertura"),"nuevo turno permite Parry y cambio nuevamente")
	var cerrado:=crear();cerrado.cambiar_guardia_duelo("cerrada")
	dados(cerrado,[20,1,6]);cerrado.atacar()
	var abierto:=crear();dados(abierto,[20,1,6]);abierto.atacar()
	verificar(cerrado.historial.back().dano==roundi(abierto.historial.back().dano*.75),"cerrada hace 75 por ciento del básico incluso en crítico")
	m=crear();m.usar(1);m.avanzar();dados(m,[1,20]);m.responder()
	verificar(m.jugador.duelista.lecturas==0,"un 1 automático no cuenta como defensa lograda")
	var configurable:=CombateDuelista.new()
	configurable.kit=configurable.kit.duplicate() as KitDuelista
	configurable.kit.lectura_con_uno_natural=true
	configurable.parry_activo=true
	verificar(configurable.recibir(true,1) and configurable.lecturas==1,"convención del 1 natural editable sin cambiar el motor")
	m=crear();m.usar(1);m.avanzar();dados(m,[20,20,6]);m.responder()
	verificar(m.jugador.duelista.lecturas==0 and m.jugador.pv<24,"un 20 ofensivo supera Parry")
	m=crear();dados(m,[2,20,1]);m._resolver_ataque(m.rival,m.jugador)
	verificar(m.jugador.duelista.lecturas==0,"Guardia y fallos sin Parry no conceden Lecturas")
	var d:=m.jugador.duelista
	d.parry_activo=true
	verificar(d.recibir(true,2) and not d.recibir(true,2),"una Lectura por activación de Parry")
	for i in 5:d.iniciar_turno();d.parry_activo=true;d.recibir(true,2)
	verificar(d.lecturas==3,"Lecturas limitadas a tres")
	m.reiniciar()
	verificar(m.jugador.duelista.lecturas==0 and not m.jugador.duelista.parry_activo,"reiniciar limpia todos los efectos temporales")
	verificar(not e.a_diccionario().has("lecturas") and not e.a_diccionario().has("guardia"),"no guarda recursos temporales")
	for nivel in [1,2,3,4]:
		var datos:=reglas.leer();EstiloDelPicaro.new().aplicar_al_duelo(datos,nivel)
		var real:=MotorDeCombate.new(reglas,datos)
		verificar(real.probabilidad_acierto()>79,"piso de Uscita conservado en N%d"%nivel)
	print("DUELISTA_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
