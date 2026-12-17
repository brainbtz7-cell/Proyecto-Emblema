extends SceneTree
## Prueba corta de datos y motor: no carga la aventura, modelos ni interfaz de combate.
const REGLAS := preload("res://nucleo/combate/reglas_especialista.tres")
var total := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	total+=1
	if not valor:fallos+=1
	print("ORDENES: ",texto," = ",valor)
func aprender() -> EstiloDelExplorador:
	var e := EstiloDelExplorador.new()
	var claves: Array[String]=[]
	for ficha: Resource in e.kit.definiciones_de_caceria:
		claves.append(str(ficha.clave))
	e.cacerias.restaurar({"objetivos_vencidos":claves})
	return e
func crear(nivel := 3,ritmo := false) -> MotorDeCombate:
	var datos := REGLAS.leer()
	var e := aprender()
	e.aplicar_al_duelo(datos,nivel)
	datos.player.hpInitial=datos.player.hpMax
	datos.rules["ajustar_ritmo"]=ritmo
	datos.enemy.hpInitial=500
	datos.enemy.hpMax=500
	datos.enemy.attributes.agilidad=1
	return MotorDeCombate.new(REGLAS,datos,func(caras: int) -> int:return caras)
func ronda(m: MotorDeCombate) -> void:
	m.avanzar();m.responder();m.avanzar()
func marcar(m: MotorDeCombate) -> void:
	m.usar(1);ronda(m)
func correr() -> void:
	var e := EstiloDelExplorador.new()
	var c := e.cacerias
	verificar(e.kit.definiciones_de_caceria.size()==4,"cuatro cacerías de ejemplares únicos")
	var claves: Array[String]=[]
	for ficha: Resource in e.kit.definiciones_de_caceria:
		verificar(not str(ficha.clave) in claves and FileAccess.file_exists(ficha.escena),"ID único y escena presente: "+str(ficha.clave))
		claves.append(str(ficha.clave))
	c.avistar("escarion")
	verificar(not c.registrar_victoria("escarion",2,"escarion_especial_marismas"),"una cacería no saltea su hito regional")
	var gestor:=root.get_node("Encargos")
	var hitos: Array[Dictionary]=[]
	for ficha: Resource in e.kit.definiciones_de_caceria:hitos.append({"id":str(ficha.encargo_de_desbloqueo),"estado":gestor.Estado.COMPLETADO})
	gestor.desde_diccionario({"encargos":hitos})
	for ficha: Resource in e.kit.definiciones_de_caceria:c.asignar(str(ficha.clave),10)
	c.avistar("uscita")
	verificar(c.registrar_victoria("uscita",2,"uscita_especial_bajios"),"premio histórico del Uscita conservado")
	verificar(not c.registrar_victoria("escarion",2) and not c.registrar_victoria("uscita",2,"escarion_especial_marismas"),"ni fauna común ni otra especie reemplazan al especial")
	verificar(c.registrar_victoria("escarion",2,"escarion_especial_marismas") and not c.registrar_victoria("escarion",2,"escarion_especial_marismas"),"una victoria especial enseña una única orden")
	c.avistar("desgarracarnes")
	verificar(c.registrar_victoria("desgarracarnes",2,"desgarracarnes_especial_canteras") and not "orden_desgarro" in c.recompensas_aprendidas(2),"el hito permite cazar sin adelantar el nivel de uso")
	verificar("orden_desgarro" in c.recompensas_aprendidas(3),"N3 habilita su recompensa")
	var copia := EstiloDelExplorador.new()
	copia.restaurar(JSON.parse_string(JSON.stringify(e.a_diccionario())))
	verificar(copia.cacerias.objetivos_vencidos.size()==3 and copia.cacerias.ordenes_aprendidas(3).size()==2,"carga JSON conserva los premios exactos")
	copia.cacerias.restaurar({"version":2,"avistadas":["uscita"],"objetivos_vencidos":["uscita_especial_bajios"]})
	verificar(copia.cacerias.vinculo and copia.cacerias.ordenes_aprendidas(3).is_empty(),"guardado anterior no recibe otras cacerías gratis")
	var completa := aprender()
	var reordenada := CaceriasDelExplorador.new()
	reordenada.kit=reordenada.kit.duplicate(true)
	reordenada.kit.definiciones_de_caceria.reverse()
	reordenada.restaurar(completa.cacerias.a_diccionario())
	verificar(reordenada.vinculo and reordenada.objetivos_vencidos.size()==4,"reordenar el catálogo no pierde recibos guardados")
	var datos := REGLAS.leer()
	completa.aplicar_al_duelo(datos,2)
	verificar(datos.player.abilities.size()==3 and datos.player.abilities[2].id=="orden_cegadora","N2 equipa solo las órdenes habilitadas")
	completa.aplicar_al_duelo(datos,3)
	verificar(datos.player.abilities.size()==4 and datos.player.abilities[3].id=="orden_desgarro","N3 equipa las tres órdenes sin sustituir Marca")
	var m := crear()
	verificar(not m.usar(2) and not m.usar(3) and not m.usar(4) and m.fase==MotorDeCombate.Fase.JUGADOR,"sin Rastreado no consume acción ni CD")
	marcar(m)
	verificar(m.puede_usar(2) and m.puede_usar(3) and m.puede_usar(4),"Marca habilita las órdenes aprendidas")
	var antes := m.historial.size()
	m.usar(2)
	verificar(m.historial.size()==antes+2 and m.historial.back().evento=="Acoso" and not m.atacar(),"látigo y respuesta ocupan una principal")
	verificar(m.rival.acciones_anuladas==0 and m.jugador.domador.tambaleo_activo(m.jugador),"Tambaleo no aturde inmediatamente")
	var vida := m.jugador.pv
	ronda(m)
	verificar(m.jugador.pv<vida,"el rival todavía realiza su acción tras recibir Tambaleo")
	antes=m.historial.size()
	m.atacar()
	verificar(m.rival.acciones_anuladas==1 and m.jugador.domador.aturdimientos==1 and m.historial.size()==antes+2,"el básico confirma Aturdimiento y su único Acoso no repite el estado")
	vida=m.jugador.pv
	ronda(m)
	verificar(m.jugador.pv==vida and m.rival.acciones_anuladas==0,"se omite exactamente una acción enemiga")
	while m.jugador.turno<7:m.cubrirse();ronda(m)
	marcar(m)
	m.usar(2)
	verificar(not m.jugador.domador.tambaleo_activo(m.jugador) and m.jugador.domador.aturdimientos==1,"repetir Impacto no prepara un segundo Aturdimiento")
	m=crear()
	marcar(m);m.usar(2);ronda(m)
	m.tirar=func(_caras: int) -> int:return 1
	m.atacar()
	verificar(m.rival.acciones_anuladas==0 and m.jugador.domador.aturdimientos==0,"fallar el seguimiento no aturde")
	m=crear()
	marcar(m);m.usar(3)
	verificar(m.rival.ceguera_siguiente and m.rival.acciones_anuladas==0,"Ceguera prepara Desventaja sin quitar turno")
	ronda(m)
	verificar(not m.rival.ceguera_siguiente,"el siguiente intento rival consume Ceguera")
	m=crear()
	marcar(m);m.usar(4)
	verificar(m.rival.sangrado_restante==2 and m.rival.sangrado_dano==1,"Desgarro aplica el Sangrado editable")
	var pv := m.rival.pv
	ronda(m)
	verificar(m.rival.pv==pv-1 and m.rival.sangrado_restante==1,"Sangrado se ejecuta al cerrar la ronda")
	for prueba in [{"casilla":2,"inmunidad":"tambaleo"},{"casilla":3,"inmunidad":"ceguera"},{"casilla":4,"inmunidad":"sangrado"}]:
		m=crear()
		m.rival.datos["inmunidades"]=[prueba.inmunidad]
		marcar(m);m.usar(prueba.casilla)
		verificar(not m.jugador.domador.tambaleo_activo(m.jugador) and not m.rival.ceguera_siguiente and m.rival.sangrado_restante==0 and "Inmune" in m.ultimo_mensaje,"respeta inmunidad: "+str(prueba.inmunidad))
	m=crear()
	m.rival.datos["inmunidades"]=["aturdimiento"]
	marcar(m);m.usar(2);ronda(m);m.atacar()
	verificar(m.rival.acciones_anuladas==0,"respeta inmunidad al seguimiento")
	m=crear()
	var perfil: Resource=load("res://nucleo/combate/serrabeak_prueba.tres")
	m.encuentro=EncuentroCiclico.new(perfil.encuentro_ciclico.crear())
	m.encuentro.rondas=1
	m.jugador.turno=3
	m.jugador.domador.tambaleo_hasta=4
	m.jugador.domador.tambaleo_en_turno=2
	m.atacar()
	verificar(m.rival.acciones_anuladas==0 and m.jugador.domador.aturdimientos==0,"el seguimiento no cancela la preparación no interrumpible de Serrabeak")
	m=crear()
	m.rival.datos["inmunidades"]=["rastreado"]
	m.usar(1);ronda(m)
	verificar(not m.puede_usar(2) and m.historial[0].dano>0,"inmune a Rastreado conserva el daño pero bloquea órdenes")
	m=crear(2,true)
	marcar(m);m.usar(2)
	verificar(m.historial[-2].dano==16 and m.historial[-1].dano==8,"el Acoso de una orden no duplica el ajuste por nivel")
	m=crear(4)
	m.usar(1)
	verificar(m.jugador.domador.restante(m.jugador)==3,"N4 conserva los tres turnos solicitados")
	m.reiniciar()
	verificar(m.jugador.domador.tambaleo_hasta==0 and m.jugador.domador.aturdimientos==0 and m.jugador.domador.respuesta_en_turno==-1,"reinicio limpia solo los estados de encuentro")
	print("ORDENES_DOMADOR_FINAL: ",total," comprobaciones; ",fallos," fallos")
	quit(0 if fallos==0 else 1)
