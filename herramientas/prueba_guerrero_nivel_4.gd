extends SceneTree
const REGLAS := preload("res://nucleo/combate/reglas_especialista.tres")
var comprobaciones := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	comprobaciones+=1
	if not valor:fallos+=1
	print("GUERRERO_N4: ",texto," = ",valor)
func crear(variante := "especialista", tecnica := "compas_cazador", postura := "escorpion") -> MotorDeCombate:
	var datos:=REGLAS.leer()
	var estilo:=EstiloDelGuerrero.new(variante)
	estilo.elegir_tecnica("punta_palanca" if variante=="especialista" else "rompeguardia")
	estilo.elegir_tecnica_n4(tecnica,4)
	estilo.equipar_postura(postura,4)
	estilo.aplicar_al_duelo(datos,4)
	datos.player.hpInitial=datos.player.hpMax
	datos.player.attributes.agilidad=30
	datos.enemy.attributes.agilidad=1
	datos.enemy.attributes.fuerza=10
	datos.enemy.offensiveAttribute="fuerza"
	datos.enemy.weapon.accuracy=0
	datos.enemy.weapon.flatDamage=0
	datos.enemy.weapon.damageDice={"count":1,"sides":4}
	datos.enemy.hpMax=500
	datos.enemy.hpInitial=500
	datos.rules.ajustar_ritmo=false
	return MotorDeCombate.new(REGLAS,datos)
func dados(m: MotorDeCombate,valores: Array[int]) -> void:
	m.tirar=func(_caras: int) -> int:return valores.pop_front() if not valores.is_empty() else 1
func ronda(m: MotorDeCombate) -> void:
	m.avanzar();dados(m,[1,20]);m.responder();m.avanzar()
func correr() -> void:
	var estilo:=EstiloDelGuerrero.new()
	verificar(estilo.posturas_disponibles(3)==["escorpion"] and estilo.posturas_disponibles(4)==["escorpion","buey"],"Buey N4 separado de activas")
	verificar(not estilo.equipar_postura("buey",3) and estilo.equipar_postura("buey",4),"no equipa Buey antes del hito")
	verificar(not estilo.elegir_tecnica_n4("compas_cazador",3) and not estilo.elegir_tecnica_n4("martillo_manada",4),"rechaza hito anticipado y otra variante")
	verificar(estilo.elegir_tecnica_n4("compas_cazador",4) and not estilo.elegir_tecnica_n4("fijar_rival",4),"una técnica N4 por estilo")
	verificar(estilo.elegir_atributo_n4("fuerza",4) and not estilo.elegir_atributo_n4("agilidad",4),"atributo N4 único de la clase")
	estilo.entrenar("barbaro");estilo.elegir_tecnica_n4("martillo_manada",4)
	var copia:=EstiloDelGuerrero.new()
	copia.restaurar(JSON.parse_string(JSON.stringify(estilo.a_diccionario())))
	verificar(copia.tecnica_n4()=="martillo_manada" and copia.atributo_n4()=="fuerza" and copia.postura_equipada(4)=="buey","JSON conserva técnica, postura y atributo")
	copia.entrenar("especialista")
	verificar(copia.tecnica_n4()=="compas_cazador","alternar estilo conserva elecciones separadas")
	var datos:=REGLAS.leer();copia.aplicar_al_duelo(datos,4);copia.aplicar_al_duelo(datos,4)
	var motor:=MotorDeCombate.new(REGLAS,datos)
	verificar(motor.jugador.atributo("fuerza")==int(datos.player.attributes.fuerza)+1,"aplicar dos veces no duplica atributo")
	copia.restaurar({"clase":"Guerrero"})
	verificar(copia.tecnica_n4().is_empty() and copia.atributo_n4().is_empty() and copia.postura_equipada(4)=="escorpion","guardado antiguo conserva Escorpión y elecciones pendientes")
	var m:=crear()
	verificar(m.jugador.datos.abilities.size()==3 and m.jugador.habilidad(3).id=="compas_cazador","tres activas, sin postura en casilla")
	verificar(m.cambiar_postura("buey") and not m.jugador.postura and m.jugador.turnos_en_postura==1,"cambio gratuito no hereda efectos de Escorpión")
	verificar(not m.cambiar_postura("escorpion") and m.fase==MotorDeCombate.Fase.JUGADOR,"un cambio por turno sin gastar acción")
	m.cubrirse();ronda(m)
	verificar(m.jugador.turnos_en_postura==2 and m.estados(m.jugador).contains("Maestría"),"segundo turno concede Maestría")
	verificar(m.cambiar_postura("escorpion") and m.jugador.postura and m.jugador.turnos_en_postura==1,"cambiar reinicia estado avanzado")
	m.cubrirse();m.avanzar()
	verificar(not m.cambiar_postura("buey"),"no cambia en turno enemigo")
	m=crear("barbaro","cambio_presa","buey")
	var otra:=crear("barbaro","cambio_presa")
	verificar(m.jugador.defensa()==otra.jugador.defensa()+1,"Buey Bárbaro concede Defensa base")
	m.cubrirse();m.avanzar();var pv:=m.jugador.pv;dados(m,[20,1]);m.responder()
	verificar(pv-m.jugador.pv==4,"sin Cólera aún no reduce daño")
	m.avanzar();m.cubrirse();m.avanzar();pv=m.jugador.pv;dados(m,[20,1]);m.responder()
	verificar(pv-m.jugador.pv==3,"Cólera reduce daño tras la tirada de Defensa")
	m=crear("especialista","compas_cazador","buey")
	m.cubrirse();m.avanzar();pv=m.jugador.pv;dados(m,[20,1]);m.responder()
	verificar(pv-m.jugador.pv==3 and m.historial.size()==1,"Buey base mitiga una vez, sin respuesta")
	pv=m.jugador.pv;dados(m,[20,1]);m._resolver_ataque(m.rival,m.jugador)
	verificar(pv-m.jugador.pv==4,"mitigación base ya consumida")
	m.avanzar();m.cubrirse();m.avanzar();pv=m.jugador.pv;dados(m,[20,1,2,20,4]);m.responder()
	verificar(pv-m.jugador.pv==2 and m.historial.back().evento=="Respuesta de Buey","Maestría mitiga y responde al primer impacto")
	verificar(m.historial.back().resultado=="Impacto" and m.historial.back().dano>0 and m.fase==MotorDeCombate.Fase.RESOLVIENDO,"respuesta certera no fuerza crítico ni turno extra")
	var cantidad:=m.historial.size();dados(m,[20,1]);m._resolver_ataque(m.rival,m.jugador)
	verificar(m.historial.size()==cantidad+1,"no repite respuesta en el mismo turno enemigo")
	m=crear("especialista","compas_cazador","buey");m.cubrirse();ronda(m)
	m.cubrirse();m.avanzar();m.jugador.pv=1;dados(m,[20,1]);m.responder()
	verificar(m.fase==MotorDeCombate.Fase.DERROTA and m.historial.back().get("evento","")!="Respuesta de Buey","no responde después de morir")
	m=crear("barbaro","martillo_manada")
	var defensa:=m.jugador.defensa()
	verificar(m.usar(3) and m.jugador.defensa()==defensa+2 and m.fase==MotorDeCombate.Fase.JUGADOR,"Martillo prepara gratis y permite Atacar o Guardia")
	verificar(not m.usar(3) and m.probabilidad_acierto()==100,"Martillo único y crítico mostrado en pronóstico")
	dados(m,[1,20]);m.atacar()
	verificar(m.historial.back().resultado=="Crítico" and m.rival.acciones_anuladas==1,"Martillo asegura crítico y Derribo aun con tirada baja")
	m.avanzar();m.responder();m.avanzar()
	verificar(m.rival.acciones_anuladas==0 and not m.puede_usar(3) and m.jugador.bono_martillo==0,"Derribo quita una acción, Defensa vence y no se repite Martillo")
	m.reiniciar()
	verificar(m.puede_usar(3) and m.jugador.unicos_usados.is_empty(),"otro encuentro reinicia uso único")
	m=crear("barbaro","martillo_manada");m.rival.datos["inmunidades"]=["derribo"]
	m.usar(3);dados(m,[10,1]);m.atacar()
	verificar(m.rival.acciones_anuladas==0,"Derribo respeta inmunidad")
	m=crear("barbaro","martillo_manada")
	m.encuentro=EncuentroCiclico.new({"periodo":3,"rondas_maximas":15,"oportunidades_de_piedad":[4],"magia_ignora_obstaculo":true});m.encuentro.rondas=1
	m.usar(3);dados(m,[10,1]);m.atacar()
	verificar(m.rival.acciones_anuladas==0,"no interrumpe la carga protegida del jefe")
	m=crear("barbaro","cambio_presa")
	verificar(not m.puede_usar(3) and m.cambiar_postura("buey") and m.puede_usar(3),"Cambio de Presa requiere cambio real")
	dados(m,[10,1,4]);m.usar(3)
	verificar(m.historial.size()==1 and not m.atacar() and m.jugador.preparados.is_empty(),"Cambio golpea en una principal, sin preparación vacía")
	m=crear("barbaro","replica_salvaje")
	verificar(not m.puede_usar(3),"Réplica no inicia lista sin daño")
	m.cubrirse();m.avanzar();dados(m,[20,1]);m.responder();m.avanzar()
	verificar(m.puede_usar(3),"Réplica reconoce daño rival desde turno anterior")
	m.cubrirse();ronda(m)
	verificar(not m.puede_usar(3),"daño antiguo no mantiene requisito indefinido")
	m=crear();m.jugador.ceguera_siguiente=true;m.jugador.desventaja_siguiente=true
	verificar(m.probabilidad_acierto(3)>m.probabilidad_acierto(),"Compás refleja el acierto sin Desventaja")
	dados(m,[10,1,4]);m.usar(3)
	verificar(m.historial.back().ofensivo==10 and not m.jugador.ceguera_siguiente and not m.jugador.desventaja_siguiente,"Compás ignora y consume Desventaja del intento")
	m=crear("especialista","fijar_rival");m.rival.datos.patron=["guardia"]
	dados(m,[10,1,4]);m.usar(3);m.avanzar()
	verificar(m.intencion_rival()=="Atacar","Fijar reemplaza defensa por ataque, sin anular turno")
	dados(m,[1,20]);m.responder();m.avanzar();m.cubrirse();m.avanzar()
	verificar(m.intencion_rival()=="Cubrirse","prohibición de Guardia vence tras un turno")
	m=crear("especialista","quebranto_asta");dados(m,[10,1,4]);m.usar(3)
	verificar(m.rival.reducciones_defensa.get("quebranto_asta",0)==1,"Quebranto baja un punto de Defensa")
	ronda(m);m.cubrirse();ronda(m)
	verificar(m.rival.reducciones_defensa.has("quebranto_asta"),"Quebranto dura dos turnos rivales")
	m.cubrirse();m.avanzar()
	verificar(not m.rival.reducciones_defensa.has("quebranto_asta"),"Quebranto vence antes del tercer turno rival")
	m=crear("especialista","quebranto_asta");dados(m,[1,20]);m.usar(3)
	verificar(not m.rival.reducciones_defensa.has("quebranto_asta"),"Quebranto fallido no reduce Defensa")
	print("GUERRERO_N4_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
