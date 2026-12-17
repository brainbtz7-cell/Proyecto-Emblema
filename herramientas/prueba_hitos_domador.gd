extends SceneTree
## Hitos narrativos, recibos antiguos y niveles de uso; no simula duelos ni carga el mapa.
var gestor: Node
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles+=1
	if not valor:fallos+=1
	print("HITOS_DOMADOR ",texto," = ",valor)
func correr() -> void:
	gestor=root.get_node("Encargos")
	Sonido.silencio=true
	root.get_node("Guardado").automatico=false
	var hitos:=["puerto_junco_pescador_lomos","puerto_junco_ultima_marea","puerto_albor_testigo_silenciado","riscabruna_relevo"]
	var estilo:=EstiloDelExplorador.new("domador")
	for i in hitos.size():
		var ficha: Resource=estilo.kit.definiciones_de_caceria[i]
		var clave:=str(ficha.clave)
		var c:=CaceriasDelExplorador.new(estilo.kit)
		gestor.desde_diccionario({})
		verificar(str(ficha.encargo_de_desbloqueo)==hitos[i],clave+" tiene el hito solicitado")
		c.avistar(ficha.especie)
		verificar(not c.habilitada(clave,10) and not c.visible_en_diario(ficha),"avistar o subir de nivel no salta el hito: "+clave)
		gestor.desde_diccionario({"encargos":[{"id":hitos[i],"estado":gestor.Estado.CUMPLIDO}]})
		verificar(not c.habilitada(clave,10),"objetivo cumplido sin entrega no habilita: "+clave)
		gestor.desde_diccionario({"encargos":[{"id":hitos[i],"estado":gestor.Estado.COMPLETADO}]})
		c=CaceriasDelExplorador.new(estilo.kit)
		verificar(c.ofertable(clave,1) and not c.habilitada(clave,1) and c.visible_en_diario(ficha),"el hito ofrece sin avistar, pendiente de hablar con el Maestro: "+clave)
		verificar(c.asignar(clave,1) and c.habilitada(clave,1) and not c.asignar(clave,1),"el Maestro asigna una sola vez: "+clave)
		var recibo:=CaceriasDelExplorador.new(estilo.kit)
		recibo.restaurar(c.a_diccionario())
		verificar(recibo.pendiente(clave,1),"asignación conserva progreso al continuar: "+clave)
		verificar(not c.registrar_victoria(ficha.especie,10),"animal común no completa: "+clave)
		verificar(c.registrar_victoria(ficha.especie,1,clave) and not c.registrar_victoria(ficha.especie,1,clave),"victoria única del especial: "+clave)
		verificar(not str(ficha.recompensa) in c.recompensas_aprendidas(int(ficha.nivel_minimo)-1) and str(ficha.recompensa) in c.recompensas_aprendidas(ficha.nivel_minimo),"recompensa respeta el nivel de uso: "+clave)
		var copia:=CaceriasDelExplorador.new(estilo.kit)
		gestor.desde_diccionario({})
		copia.restaurar(c.a_diccionario())
		verificar(copia.completada(clave) and str(ficha.recompensa) in copia.recompensas_aprendidas(10),"recibo guardado no pierde el premio aunque falte el hito: "+clave)
	var cazador:=CaceriasDelExplorador.new(preload("res://nucleo/combate/kit_cazador_prueba.tres"))
	var primera:=str(cazador.kit.clave_primera_caceria)
	verificar(not cazador.habilitada(primera,2),"Cazador conserva avistamiento")
	cazador.avistar("uscita")
	verificar(cazador.habilitada(primera,2),"Cazador conserva su desbloqueo anterior")
	var manada: Node3D=load("res://fauna/manada.gd").new()
	manada.cantidad=2
	root.add_child(manada)
	manada.desde_diccionario({"bajas":[0,3],"reapariciones":[{"indice":0,"restante":17},{"indice":3,"restante":21}]})
	verificar(manada._bajas.has(0) and not manada._bajas.has(3) and is_equal_approx(manada._reapariciones[0],17),"al reducir población conserva la cuenta válida y retira el índice sobrante")
	manada.queue_free()
	await process_frame
	print("HITOS_DOMADOR_FINAL ",fallos==0," controles=",controles)
	quit(fallos)
