extends Node
## Veterano único y cierre persistente del origen. Nunca altera la versión jugable principal.
var ciudad: Node3D
var ajustes: Resource
var automatico:=true
var ocupado:=false
var lector: Control
var crear_preparacion: Callable
var dialogo_actual:=""
var linea:=0
var pagina_actual:=0
var mostradas:=0
var finalizado:=false
var _ultimo_intento:=""
var _cuadros_carga:=0
var _capa: CanvasLayer
var _traslado: Node
var _despidiendo:=false
var _saliendo:=false
func _ready() -> void:
	add_to_group("persistentes");ciudad.estado.cambiado.connect(colocar_veterano);colocar_veterano()
func activa() -> bool:return ajustes!=null and ajustes.habilitada
func _physics_process(_delta: float) -> void:_cuadros_carga=mini(5,_cuadros_carga+1)
func _process(_delta: float) -> void:
	if not automatico or ocupado or not activa() or _cuadros_carga<4 or not ciudad.preparados or Guardado._restaurando:return
	if not ciudad.en_habitacion(ciudad.jugador.global_position) or Interfaz.ocupada():return
	if is_instance_valid(ciudad.cueva) and ciudad.cueva.ocupado:return
	var etapa:=_etapa()
	if etapa.is_empty() or etapa==_ultimo_intento:return
	_ultimo_intento=etapa;comenzar.call_deferred()
func _etapa() -> String:
	var origen: RefCounted=ciudad.estado.origen
	if origen.paso=="armamento" and not origen.hitos.has("encargo_forja") and not origen.hitos.has("veterano_intro"):return "intro"
	if origen.paso=="posada" and origen.hitos.has("salvacion_marca"):return "aviso" if not origen.hitos.has("veterano_aviso") else "relato"
	if origen.paso=="huida" and origen.hitos.has("denuncia_antico"):return "relato"
	return ""
func requiere_intervencion() -> bool:return activa() and not _etapa().is_empty() and ciudad.en_habitacion(ciudad.jugador.global_position)
func texto_interaccion() -> String:return "Hablar con el Veterano" if _etapa() in ["intro","aviso"] else "Continuar la huida"
func colocar_veterano() -> void:
	if not activa() or ciudad.duelos.size()<3:return
	if _despidiendo:ciudad.duelos[2].show();ciudad.duelos[2].habilitar(false);ciudad.duelos[2].rotulo.hide();return
	var v: Node3D=ciudad.duelos[2];var paso: String=ciudad.estado.origen.paso
	v.titulo="Veterano de Guerra";v.rotulo.show()
	var en_cuarto:=_etapa()=="intro" or paso=="posada"
	if en_cuarto:
		v.position=ajustes.posicion_veterano
		v.show();v.habilitar(not ocupado);v.zona.accion="Hablar con el Veterano"
		if not ocupado:v.mirar_hacia(ciudad.to_global(Vector3(0,-50,5.4)),true)
		var etapa:=_etapa()
		v.indicar_dialogo(StringName(etapa) if etapa in ["intro","aviso"] else &"")
	elif paso in ["huida","completado"]:v.hide();v.habilitar(false)
	elif is_instance_valid(ciudad.get("vida_del_distrito")) and ciudad.vida_del_distrito.colocar_veterano():pass
	else:
		v.position=ajustes.posicion_coliseo
		v.visible=ciudad.estado.origen.hitos.has("duelo_1");v.habilitar(ciudad.estado.puede_duelo(2) or paso=="segunda_vision");v.mirar_hacia(Vector3(46,0,18));v.zona.accion="Continuar la visión" if paso=="segunda_vision" else v.accion
		var reconoce: bool=paso=="segunda_vision" and not ciudad.estado.origen.hitos.has("reconocimiento")
		v.indicar_dialogo(&"reconocimiento" if reconoce else &"prueba" if ciudad.estado.puede_duelo(2) else &"")
func comenzar() -> void:
	if ocupado or not requiere_intervencion() or Interfaz.ocupada():return
	ocupado=true;ciudad.conversando=true;Interfaz.en_secuencia=true
	var etapa:=_etapa()
	_ultimo_intento=etapa
	ciudad.duelos[2].atender_dialogo()
	colocar_veterano()
	if etapa in ["intro","aviso"] and ciudad.duelos.size()>=3:
		ciudad.jugador.encarar(ciudad.duelos[2].global_position)
		ciudad.duelos[2].mirar_hacia(ciudad.jugador.global_position,true)
	if etapa in ["intro","aviso"]:
		if not await _dialogar(etapa):_liberar();return
		if etapa=="intro":
			await _despedir();_liberar();return
	_abrir_comic()
func _dialogar(tipo: String) -> bool:
	if dialogo_actual!=tipo:dialogo_actual=tipo;linea=0
	var dialogos: Array=JSON.parse_string(FileAccess.get_file_as_string(ajustes.archivo_dialogos))[tipo]
	while linea<dialogos.size():
		var fila: Dictionary=dialogos[linea]
		if fila.get("gesto","")=="indicar_salida":
			ciudad.duelos[2].indicar_camino(ciudad.to_global(Vector3(0,-50,5.4)))
		if tipo=="aviso" and linea==dialogos.size()-1:ciudad.duelos[2].mirar_hacia(Vector3(0,-50,6))
		var nombre: String="Veterano de Guerra" if fila.habla=="veterano" else Guardado.nombre_protagonista
		await Interfaz.dialogo.decir(nombre,str(fila.texto).replace("{nombre}",Guardado.nombre_protagonista))
		linea+=1
		if not Guardado.guardar():
			linea-=1
			if not await _reintentar_dialogo():return false
	if tipo=="intro" and is_instance_valid(ciudad.vida_del_distrito):
		await ciudad.vida_del_distrito.elegir_motivacion()
	var anterior:=linea;dialogo_actual="";linea=0
	if tipo=="intro":_despidiendo=true
	while not ciudad.confirmar_accion("veterano_"+tipo):
		dialogo_actual=tipo;linea=anterior
		if not await _reintentar_dialogo():_despidiendo=false;return false
		dialogo_actual="";linea=0
	Interfaz.dialogo.cerrar();return true
func _reintentar_dialogo() -> bool:
	var respuesta: int=await Interfaz.dialogo.preguntar("Guardar progreso",Guardado.ultimo_mensaje,["Reintentar","Volver"],0)
	Interfaz.dialogo.cerrar();return respuesta==0
func _despedir() -> void:
	if ciudad.duelos.size()<3:_despidiendo=false;return
	var v: Node3D=ciudad.duelos[2];var destino:=Vector3(0,-50,5.4)
	v.mirar_hacia(ciudad.to_global(destino),true);v.velocidad_narrativa=(destino-v.position)/maxf(.1,ajustes.salida_veterano)
	var tween:=create_tween();tween.tween_property(v,"position",destino,ajustes.salida_veterano);await tween.finished
	v.velocidad_narrativa=Vector3.ZERO;_despidiendo=false
func _abrir_comic() -> void:
	if ciudad.estado.origen.paso=="huida" and pagina_actual==0:pagina_actual=1;mostradas=0
	_ultimo_intento="relato";_capa=CanvasLayer.new();_capa.name="DenunciaYHuida";_capa.layer=130;add_child(_capa)
	lector=preload("res://mundo/kharzun/cierre/lector.gd").new();lector.ajustes=ajustes;lector.indice_pagina=pagina_actual;lector.restaurar_mostradas=mostradas;lector.guardar_paso=_guardar_panel;lector.finalizada.connect(_viajar);_capa.add_child(lector)
	if pagina_actual==1:_preparar_traslado().preparar_destino()
func _guardar_panel(accion: String,valor: int) -> bool:
	var previo_pagina:=pagina_actual;var previo_mostradas:=mostradas
	var ok:=false
	if accion=="panel":
		if valor!=mostradas+1 or valor>4:return false
		mostradas=valor;ok=Guardado.guardar()
	elif accion=="denuncia" and pagina_actual==0 and mostradas==4:
		pagina_actual=1;mostradas=0;ok=ciudad.confirmar_accion("denuncia_antico")
	if not ok:
		pagina_actual=previo_pagina;mostradas=previo_mostradas
	elif accion=="denuncia":
		_preparar_traslado().preparar_destino()
	return ok

func _preparar_traslado() -> Node:
	if not is_instance_valid(_traslado):
		_traslado=preload("res://mundo/kharzun/cierre/traslado_final.gd").new()
		_traslado.ciudad=ciudad
		_traslado.confirmar_fin=_confirmar_fin
		_traslado.fallo.connect(_fallo_traslado)
		_traslado.crear_preparacion=crear_preparacion
		add_child(_traslado)
	return _traslado

func _viajar() -> void:
	_saliendo=true
	_preparar_traslado().iniciar(ciudad.jugador.a_diccionario())
func _confirmar_fin(datos: Dictionary) -> bool:
	if pagina_actual!=1 or mostradas!=4:return false
	var anterior:=finalizado;finalizado=true
	if Guardado.guardar_fin_del_origen(datos):return true
	finalizado=anterior;return false
func _fallo_traslado(texto: String) -> void:
	_saliendo=false;ciudad.conversando=true;Interfaz.en_secuencia=true
	if is_instance_valid(lector):lector.mostrar_error_traslado(texto)
func _liberar() -> void:
	Interfaz.dialogo.cerrar();ocupado=false;ciudad.conversando=false;Interfaz.en_secuencia=false;colocar_veterano()
func a_diccionario() -> Dictionary:return {"version":1,"dialogo":dialogo_actual,"linea":linea,"pagina":pagina_actual,"mostradas":mostradas,"finalizado":finalizado}
func desde_diccionario(datos: Dictionary) -> void:
	if datos.is_empty():return
	if datos.get("version")!=1 or not datos.get("dialogo") is String or not datos.get("finalizado") is bool:return
	var dialogo: String=datos.dialogo
	if not dialogo in ["","intro","aviso"]:return
	for campo: String in ["linea","pagina","mostradas"]:
		if not (datos.get(campo) is int or datos.get(campo) is float) or float(datos[campo])!=floorf(float(datos[campo])):return
	var textos: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ajustes.archivo_dialogos))
	var tope: int=textos[dialogo].size() if not dialogo.is_empty() else 0
	# Las líneas del tutorial que se trasladaron al patio ya no ocupan 14–17.
	var limite:=maxi(17,tope) if dialogo=="intro" else tope
	if int(datos.linea)<0 or int(datos.linea)>limite or not int(datos.pagina) in [0,1] or int(datos.mostradas)<0 or int(datos.mostradas)>4:return
	dialogo_actual=dialogo;linea=mini(int(datos.linea),tope);pagina_actual=int(datos.pagina);mostradas=int(datos.mostradas);finalizado=datos.finalizado;colocar_veterano()
func _exit_tree() -> void:
	if ocupado and not _saliendo and is_instance_valid(Interfaz):Interfaz.dialogo.cerrar();Interfaz.en_secuencia=false
