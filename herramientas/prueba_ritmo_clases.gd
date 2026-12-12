extends SceneTree
var reglas: ReglasDeCombate=preload("res://nucleo/combate/reglas_especialista.tres")
var fallos:=0
var comprobaciones:=0
func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool, texto: String) -> void:
	comprobaciones+=1
	print("RITMO: ",texto," = ",valor)
	if not valor:fallos+=1
func motor(id: String, enemigo: Dictionary, ajustar:=true) -> MotorDeCombate:
	var datos:=reglas.leer()
	datos.rules.ajustar_ritmo=ajustar
	var estilo: EstiloDelGuerrero=EstiloDelPicaro.new(id) if id in ["duelista","asesino"] else EstiloDelClerigo.new(id) if id in ["muro","asedio"] else EstiloDelGuerrero.new(id)
	estilo.aplicar_al_duelo(datos,2)
	datos.enemy=enemigo.duplicate(true)
	datos.enemy.hpInitial=500
	datos.enemy.hpMax=500
	datos.enemy.attributes.agilidad=1
	return MotorDeCombate.new(reglas,datos,func(caras: int) -> int:return caras)
func correr() -> void:
	var comun:=preload("res://nucleo/combate/escarion_prueba.tres").crear()
	var inferior:=comun.duplicate(true)
	inferior.level=1
	var jefe:=preload("res://nucleo/combate/capitan_klaimyr_prueba.tres").crear()
	for id in ["especialista","barbaro","muro","asedio","duelista","asesino"]:
		var referencia:=motor(id,comun,false)
		referencia.atacar()
		var base: int=referencia.historial[0].dano
		var igual:=motor(id,comun)
		verificar(is_equal_approx(igual.factor_de_ritmo(),1.25) and igual.probabilidad_acierto()>=80,"mismo nivel, regla compartida: "+id)
		igual.atacar()
		verificar(igual.historial[0].dano==roundi(base*1.25),"multiplicador modifica daño real, no solo texto: "+id)
		var bajo:=motor(id,inferior)
		verificar(is_equal_approx(bajo.factor_de_ritmo(),2) and bajo.probabilidad_acierto()>=90,"nivel inferior, regla compartida: "+id)
		bajo.atacar()
		verificar(bajo.historial[0].dano==base*2,"daño de nivel inferior se aplica una sola vez: "+id)
		var lider:=motor(id,jefe)
		var lider_original:=motor(id,jefe,false)
		verificar(lider.factor_de_ritmo()==1 and lider.jugador.precision_del_encuentro==0 and is_equal_approx(lider.probabilidad_acierto(),lider_original.probabilidad_acierto()),"capitán conserva tiradas y daño: "+id)
	var arriba:=comun.duplicate(true)
	arriba.level=3
	var dificil:=motor("especialista",arriba)
	verificar(dificil.factor_de_ritmo()==1 and dificil.jugador.precision_del_encuentro==0,"enemigo superior conserva dificultad")
	var m:=motor("asedio",inferior)
	m.cubrirse()
	verificar(m.historial[0].dano==2,"aura calibrada también comparte el ajuste de nivel")
	print("RITMO_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
