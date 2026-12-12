extends SceneTree
const BANCO := preload("res://herramientas/banco_balance_acto_1.gd")
var resultados: Array[Dictionary]=[]
var historico := false
func _initialize() -> void:correr.call_deferred()
func medir(id: String,nivel: int,ficha: FichaRival,piezas: int,tecnica: String,pasiva: String,plan: String,muestras: int) -> void:
	var duraciones: Array[int]=[]
	var dentro:=0
	var victorias:=0
	var vida:=0.0
	var acierto:=0.0
	var config: Dictionary=ficha.crear() if ficha!=null else BANCO.REGLAS.leer().enemy
	var jefe: bool=config.get("es_jefe",false)
	var limite:=15 if jefe else 3 if nivel>int(config.level) else 5
	for semilla in muestras:
		var m: MotorDeCombate=BANCO.crear(id,nivel,ficha,semilla+51000,piezas,tecnica,pasiva,historico)
		acierto=m.probabilidad_acierto()
		BANCO.resolver(m,plan)
		if m.fase==MotorDeCombate.Fase.VICTORIA:
			victorias+=1
			var duracion: int=m.encuentro.rondas if m.encuentro!=null else m.jugador.turno
			duraciones.append(duracion)
			vida+=float(m.jugador.pv)/int(m.jugador.datos.hpMax)
			if duracion<=limite:dentro+=1
	duraciones.sort()
	var fila := {"historico":historico,"variante":id,"nivel":nivel,"rival":config.species,"nivel_rival":config.level,"jefe":jefe,"piezas":piezas,"tecnica":tecnica,"pasiva":pasiva,"plan":plan,"muestras":muestras,"victorias":victorias,"acierto_base":snappedf(acierto,.01),"mediana":duraciones[duraciones.size()/2] if victorias>0 else -1,"p90":duraciones[mini(victorias-1,floori(victorias*.9))] if victorias>0 else -1,"dentro_objetivo":100.0*dentro/muestras,"vida_media_victorias":snappedf(vida/maxi(victorias,1)*100,.1)}
	resultados.append(fila)
	print(JSON.stringify(fila))
func correr() -> void:
	var args := OS.get_cmdline_user_args()
	var muestras:=int(args[1]) if args.size()>1 else 100
	var modo:=str(args[2]) if args.size()>2 else "base"
	historico=args.size()>3 and args[3]=="historico"
	var serrabeak: FichaRival=load("res://nucleo/combate/serrabeak_prueba.tres")
	for id: String in BANCO.VARIANTES:
		if args.size()>4 and id!=args[4]:continue
		var tecnica: String=BANCO.TECNICAS[id]
		var pasiva: String=BANCO.PASIVAS[id]
		if modo=="opciones":
			var e: EstiloDelGuerrero=BANCO.estilo(id,3,"","")
			var tecnicas: Array=KitGuerrero.ALTERNATIVAS[id] if e is not EstiloConHitos else e.kit.activas().get(2,[""])
			if tecnicas.is_empty():tecnicas=[""]
			var pasivas: Array=PasivasGuerrero.ALTERNATIVAS[id] if e is not EstiloConHitos else e.kit.pasivas()
			if pasivas.is_empty():pasivas=[""]
			for t: String in tecnicas:
				for p: String in pasivas:medir(id,3,serrabeak,4,t,p,"defensivo" if t in ["guardia_baluarte","rebote_escudo","guardia_carga","guardia_asta","parry"] else "ofensivo",muestras)
			medir(id,3,serrabeak,3,tecnica,pasiva,"piedad",muestras)
			continue
		for nivel in [2,3]:
			for nombre in ["uscita","escarion","krabchio","asaltante","desgarracarnes"]:
				var f: FichaRival=null if nombre=="uscita" else load("res://nucleo/combate/%s_prueba.tres"%nombre)
				medir(id,nivel,f,1 if nivel==2 else 4,tecnica,pasiva,"ofensivo",muestras)
		for nombre in ["capitan_klaimyr","sicario","profeta","serrabeak"]:
			var ruta := "res://nucleo/combate/%s_prueba.tres"%nombre
			if ResourceLoader.exists(ruta):medir(id,3,load(ruta),4,tecnica,pasiva,"ofensivo",muestras)
	if not args.is_empty():
		var f := FileAccess.open(args[0],FileAccess.WRITE)
		f.store_string(JSON.stringify(resultados,"  "))
	print("BALANCE_ACTO_1: ",resultados.size()," casos de ",muestras," muestras")
	quit()
