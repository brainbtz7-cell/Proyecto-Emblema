extends SceneTree
## Mismos perfiles y clases del juego; no usa el panel histórico ni guardados.
var total:=0
var fallos:=0
var reglas: ReglasDeCombate=preload("res://nucleo/combate/reglas_especialista.tres")
func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool, texto: String) -> void:
	total+=1
	if not valor:fallos+=1
	print("ALBOR_V2: ",texto," = ",valor)
func correr() -> void:
	for clase: String in CatalogoDeClases.CLASES:
		for variante: String in CatalogoDeClases.CLASES[clase]:
			for nombre in ["sicario","profeta"]:
				var datos:=reglas.leer()
				var estilo:=CatalogoDeClases.crear(clase,variante)
				estilo.aplicar_al_duelo(datos,2)
				datos.player.hpInitial=datos.player.hpMax
				var ficha: FichaRival=load("res://nucleo/combate/%s_prueba.tres"%nombre)
				datos.enemy=ficha.crear()
				datos.rules.limiteTurnosPropios=15 if nombre=="profeta" else 0
				var m:=MotorDeCombate.new(reglas,datos,func(caras: int) -> int:return caras)
				verificar(m.jugador.datos.get("class")==clase and m.jugador.datos.weapon.id==estilo.arma,"clase y arma conservadas: "+variante+"/"+nombre)
				if nombre=="profeta":verificar(m.factor_de_ritmo()==1 and m.rival.datos.weapon.tipo=="magico","profeta mágico sin ayuda de ritmo de comunes: "+variante)
				while not m.terminado() and m.jugador.turno<20:
					if m.fase==MotorDeCombate.Fase.JUGADOR:
						if m.puede_atacar():m.atacar()
						else:m.cubrirse()
					elif m.fase==MotorDeCombate.Fase.RIVAL:m.responder()
					else:m.avanzar()
				verificar(m.fase==MotorDeCombate.Fase.VICTORIA,"duelo real con la clase actual: "+variante+"/"+nombre)
	var arma:=ArmaDelGuerrero.new()
	arma.id="scepter_shield"
	arma._construir()
	verificar(arma.get_node("Mango").mesh.height>1.5 and arma.get_node("SalidaMagica").position.y>1.4,"vara larga y salida de magia en su extremo")
	verificar(not arma.has_node("CabezaDeMaza") and arma.has_node("CristalDelCetro"),"silueta diferenciada de maza")
	arma.free()
	print("ALBOR_V2_FINAL: ",total," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
