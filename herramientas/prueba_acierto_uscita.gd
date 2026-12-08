extends SceneTree
var comprobaciones := 0
var fallos := 0
var reglas: ReglasDeCombate = preload("res://nucleo/combate/reglas_especialista.tres")

func _initialize() -> void:call_deferred("correr")

func verificar(valor: bool, texto: String) -> void:
	comprobaciones+=1
	print("ACIERTO_USCITA: ",texto," = ",valor)
	if not valor:fallos+=1

func correr() -> void:
	var base:=reglas.leer()
	# Aísla el piso propio de Uscita del ajuste posterior por diferencia de nivel.
	base.rules["ajustar_ritmo"]=false
	for clase: String in CatalogoDeClases.CLASES:
		for subclase: String in CatalogoDeClases.CLASES[clase]:
			for nivel in [1,2,3,4]:
				var datos:=base.duplicate(true)
				CatalogoDeClases.crear(clase,subclase).aplicar_al_duelo(datos,nivel)
				var m:=MotorDeCombate.new(reglas,datos)
				verificar(m.probabilidad_acierto()>79.0,"%s %s N%d supera 79 por ciento"%[clase,subclase,nivel])
				m.reiniciar()
				verificar(m.probabilidad_acierto()>79.0,"reiniciar no pierde el ajuste inicial")
	var debil:=base.duplicate(true)
	debil.player["class"]="Clase futura"
	debil.player.variant="Otra"
	debil.player.offensiveAttribute="arcana"
	debil.player.attributes.arcana=1
	debil.player.weapon.accuracy=0
	var futuro:=MotorDeCombate.new(reglas,debil)
	verificar(futuro.probabilidad_acierto()>79.0,"regla independiente de la clase y su atributo ofensivo")
	var jugador_fuerte:=CatalogoDeClases.crear("Clérigo","muro")
	var fuertes:=base.duplicate(true)
	jugador_fuerte.aplicar_al_duelo(fuertes,2)
	var muro:=MotorDeCombate.new(reglas,fuertes)
	verificar(muro.jugador.precision_del_encuentro==0 and muro.probabilidad_acierto()>79.0,"una precisión mayor no se rebaja ni recibe bonificación innecesaria")
	var otros:=base.duplicate(true)
	otros.enemy=preload("res://nucleo/combate/escarion_prueba.tres").crear()
	var escarion:=MotorDeCombate.new(reglas,otros)
	verificar(escarion.jugador.precision_del_encuentro==0 and escarion.jugador.ataque()==16,"Escarión no hereda la facilidad de Uscita")
	var inicial:=MotorDeCombate.new(reglas,base)
	verificar(is_equal_approx(inicial.probabilidad_acierto(),81.25) and inicial.jugador.precision_del_encuentro==3,"72,25 por ciento se convierte en 81,25 por ciento con el menor bono entero")
	var con_bardo:=base.duplicate(true)
	con_bardo.player["bonos_companero"]={"ataque":1}
	var acompanado:=MotorDeCombate.new(reglas,con_bardo)
	verificar(acompanado.probabilidad_acierto()>inicial.probabilidad_acierto() and acompanado.jugador.precision_del_encuentro==3,"la canción del Bardo se suma al piso base y conserva su beneficio")
	var total:=0
	var unos:=0
	var veintes:=0
	for ataque in range(1,21):
		for defensa in range(1,21):
			var cola: Array[int]=[ataque,defensa,1]
			inicial.reiniciar()
			inicial.fase=MotorDeCombate.Fase.JUGADOR
			inicial.tirar=func(_caras: int) -> int:return cola.pop_front() if not cola.is_empty() else 1
			inicial.atacar()
			var acierto: bool=inicial.historial.back().resultado!="Fallo"
			if acierto:total+=1
			if ataque==1 and not acierto:unos+=1
			if ataque==20 and acierto:veintes+=1
	verificar(total==325,"325 aciertos reales de las 400 combinaciones equiprobables de D20")
	verificar(unos==20 and veintes==20,"se conservan fallo natural de 1 y crítico natural de 20")
	inicial.reiniciar()
	var porcentaje:=inicial.probabilidad_acierto()
	inicial.jugador.desventaja_siguiente=true
	verificar(inicial.probabilidad_acierto()<porcentaje,"el piso base no elimina penalizaciones de estados")
	inicial.jugador.desventaja_siguiente=false
	inicial.jugador.ventaja_siguiente=true
	verificar(inicial.probabilidad_acierto()>porcentaje,"Ventaja todavía mejora el acierto por encima del piso")
	print("ACIERTO_USCITA_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
