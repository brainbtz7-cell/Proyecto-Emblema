extends SceneTree
## Comparación breve de cifras reales; doce semillas por caso, sin modelos ni aventura.
const BANCO := preload("res://herramientas/banco_balance_acto_1.gd")
var controles := 0
var fallos := 0
var muestras: Array[Dictionary]=[]
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles+=1
	if not valor:fallos+=1
	print("AJUSTE_DOMADOR: ",texto," = ",valor)
func estilo() -> EstiloDelExplorador:
	var e:=EstiloDelExplorador.new()
	e.cacerias.restaurar({"objetivos_vencidos":["uscita_especial_bajios"]})
	return e
func correr() -> void:
	var ficha: FichaRival=load("res://nucleo/combate/asaltante_prueba.tres")
	verificar(ficha.nivel==2 and ficha.salud==24 and ficha.dano_fijo==1,"Klaimyr común de nivel 2 y refuerzo moderado")
	verificar(estilo().kit.dano_fijo==3 and estilo().kit.factor_rastreo==.5,"nerf del látigo y mitad de daño de Rastreo editables")
	var m: MotorDeCombate=BANCO.crear_para_estilo(estilo(),2,ficha,1)
	m.rival.pv=100
	m.tirar=func(caras: int) -> int:return caras
	m.atacar()
	verificar(m.factor_de_ritmo()==1.25 and m.historial[0].dano==13 and m.historial[1].dano==7,"crítico del látigo mismo nivel 13 y Acoso 7, sin doble multiplicador")
	for nivel in [2,3]:
		var duraciones: Array[int]=[]
		var victorias:=0
		for semilla in 12:
			m=BANCO.crear_para_estilo(estilo(),nivel,ficha,260616+semilla)
			BANCO.resolver(m)
			if m.fase==MotorDeCombate.Fase.VICTORIA:
				victorias+=1
				duraciones.append(m.jugador.turno)
		duraciones.sort()
		var mediana:=duraciones[duraciones.size()/2] if not duraciones.is_empty() else 99
		var p90:=duraciones[mini(duraciones.size()-1,floori(duraciones.size()*.9))] if not duraciones.is_empty() else 99
		muestras.append({"nivel_jugador":nivel,"nivel_rival":ficha.nivel,"victorias":victorias,"muestras":12,"mediana":mediana,"p90":p90,"turnos":duraciones.duplicate()})
		verificar(victorias>=11,"sin alargar o volver letal al Klaimyr: N%d"%nivel)
		var ultima: Dictionary=muestras.back()
		verificar(ultima.mediana<=(3 if nivel>ficha.nivel else 5),"mediana respeta el ritmo por nivel: N%d"%nivel)
	var args:=OS.get_cmdline_user_args()
	if not args.is_empty():
		var archivo:=FileAccess.open(args[0],FileAccess.WRITE)
		archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"muestras":muestras},"\t"))
	print("AJUSTE_DOMADOR_FINAL controles=",controles," fallos=",fallos)
	quit(fallos)
