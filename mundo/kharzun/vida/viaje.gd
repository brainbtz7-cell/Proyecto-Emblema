extends Node
## El acceso existente inicia una travesía narrativa persistente; aceptar es el punto de no retorno.
var encuentro: Node
var ciudad: Node3D
var mostradas:=0
var ocupado:=false
var automatico:=true
var lector: Control
var _capa: CanvasLayer
var _cuadros:=0
var _intentado:=false
const ADVERTENCIA="Este viaje inicia el tramo final del prólogo. Podrías no regresar a Kharzun por un tiempo. Termina tus asuntos pendientes antes de continuar. ¿Quieres proceder?"
func _ready() -> void:
	add_to_group("persistentes")
	encuentro.acceso._zona.usado.disconnect(encuentro.acceso._al_usar)
	encuentro.acceso._zona.usado.connect(iniciar)
func _physics_process(_delta: float) -> void:_cuadros=mini(5,_cuadros+1)
func _process(_delta: float) -> void:
	if not automatico or ocupado or _intentado or _cuadros<4 or Guardado._restaurando or not ciudad.preparados or Interfaz.ocupada():return
	var h: Dictionary=ciudad.estado.origen.hitos
	if ciudad.estado.origen.paso=="cueva" and h.has("viaje_cueva") and not h.has("llegada_cueva"):_intentado=true;_abrir.call_deferred()
func iniciar(_actor: Jugador) -> void:
	if ocupado or Interfaz.ocupada() or ciudad.estado.origen.paso!="cueva" or not ciudad.estado.origen.hitos.has("encargo_antico"):return
	if ciudad.estado.origen.hitos.has("viaje_cueva"):
		if not ciudad.estado.origen.hitos.has("llegada_cueva"):_abrir()
		return
	ocupado=true;ciudad.conversando=true
	var respuesta: int=await Interfaz.dialogo.preguntar("Viaje a la cueva",ADVERTENCIA,["Aceptar","Todavía no"],1)
	Interfaz.dialogo.cerrar();ocupado=false;ciudad.conversando=false
	if respuesta!=0 or not is_inside_tree():return
	if not ciudad.confirmar_accion("viaje_cueva"):return
	_abrir()
func _abrir() -> void:
	if ocupado or ciudad.estado.origen.hitos.has("llegada_cueva"):return
	ocupado=true;ciudad.conversando=true;Interfaz.en_secuencia=true;ciudad.jugador.velocity=Vector3.ZERO
	_capa=CanvasLayer.new();_capa.name="ViajeALaCueva";_capa.layer=130;add_child(_capa)
	var ajustes: Resource=preload("res://mundo/kharzun/cierre/ajustes.gd").new();ajustes.archivo_paginas="res://mundo/kharzun/vida/viaje.json"
	lector=preload("res://mundo/kharzun/vida/lector_viaje.gd").new();lector.ajustes=ajustes;lector.restaurar_mostradas=mostradas;lector.guardar_paso=_guardar_panel;lector.finalizada.connect(_llegar);_capa.add_child(lector)
func _guardar_panel(accion: String,valor: int) -> bool:
	if accion!="panel" or valor!=mostradas+1 or valor>5:return false
	mostradas=valor
	if Guardado.guardar():return true
	mostradas-=1;return false
func confirmar_llegada() -> bool:
	if mostradas!=5 or not ciudad.estado.origen.hitos.has("viaje_cueva"):return false
	if ciudad.estado.origen.hitos.has("llegada_cueva"):return true
	var previo: Vector3=ciudad.jugador.global_position
	ciudad.jugador.teletransportar(encuentro.acceso.destino.global_position)
	if ciudad.confirmar_accion("llegada_cueva"):return true
	ciudad.jugador.teletransportar(previo);return false
func _llegar() -> void:
	if not confirmar_llegada():lector.mostrar_error_traslado("No se pudo guardar la llegada a la cueva.");return
	_limpiar();encuentro._actualizar();ciudad._actualizar()
func a_diccionario() -> Dictionary:return {"version":1,"mostradas":mostradas}
func desde_diccionario(datos: Dictionary) -> void:
	var valor: Variant=datos.get("mostradas",0)
	if datos.get("version")==1 and (valor is int or valor is float) and float(valor)==floorf(float(valor)) and int(valor)>=0 and int(valor)<=5:mostradas=int(valor)
func _limpiar() -> void:
	if is_instance_valid(_capa):_capa.queue_free()
	_capa=null;lector=null;ocupado=false;ciudad.conversando=false;Interfaz.en_secuencia=false
func _exit_tree() -> void:
	if ocupado and is_instance_valid(Interfaz):Interfaz.dialogo.cerrar();Interfaz.en_secuencia=false
