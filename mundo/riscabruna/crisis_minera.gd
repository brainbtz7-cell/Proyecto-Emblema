extends Node3D
signal cambiado
## Estado único para la investigación. Los encargos conservan sus propias entregas y premios.
const REMANENTE := preload("res://encargos/riscabruna_remanente.tres")
const NIDAL := preload("res://encargos/riscabruna_nidal.tres")
const VERDAD := preload("res://encargos/riscabruna_verdad.tres")
const PIEDAD := preload("res://encargos/la_voz_piedad.tres")
## El título puede ajustarse sin alterar las condiciones de la resolución.
@export var titulo_pacifico := "Pacificador"
var escuchado := false
var auxiliado := false
var hostil := false
var defensor_vencido := false
var pruebas: Array[String] = []
var titulo := ""
var guia_preparado := false
## Aviso editable, siempre anterior a la confirmación que compromete la agresión.
@export_multiline var advertencia_del_maestro := "Si atacás al remanente, no voy a acompañarte. Ni un respaldo posterior al reclamo podrá reparar esa decisión durante este acto. Todavía podés elegir no atacar."
## La alternativa segura de esta confirmación no cambia ningún estado narrativo.
@export_multiline var confirmacion_de_agresion := "Confirmar el ataque rompe definitivamente la posibilidad de viajar con el Maestro de obras durante este acto. También cierra el diálogo y el permiso comercial del remanente. ¿Querés hacerlo?"
var _agresion_en_curso := false
var _defensor: CriaturaDePrueba
var _actualizando := false
var _anunciando := false

func _ready() -> void:
	add_to_group("persistentes")
	Encargos.cambiado.connect(_actualizar)
	_actualizar()
	_crear_defensor.call_deferred()

func examinar(clave: String,descripcion: String) -> void:
	if Interfaz.ocupada():return
	Interfaz.mostrar_aviso_contextual("Indicio de la crisis minera",descripcion)
	if not Encargos.iniciada(REMANENTE):return
	if clave=="nidal" and not Encargos.iniciada(NIDAL):return
	if not pruebas.has(clave):
		pruebas.append(clave)
		_actualizar()
		Guardado.solicitar_guardado()

func escuchar() -> void:
	if hostil or not Encargos.iniciada(REMANENTE):return
	escuchado = true
	_actualizar()
	Guardado.solicitar_guardado()

func auxiliar() -> void:
	if hostil or not Encargos.iniciada(REMANENTE):return
	auxiliado = true
	_actualizar()
	Guardado.solicitar_guardado()

func declarar_hostilidad() -> void:
	if not Encargos.iniciada(REMANENTE):return
	hostil = true
	titulo = ""
	_actualizar()
	Guardado.solicitar_guardado()

func registrar_victoria() -> void:
	if not hostil:return
	defensor_vencido = true
	_actualizar()
	Guardado.solicitar_guardado()

func comercio_habilitado() -> bool:
	return not hostil and not titulo.is_empty() and Encargos.estado_de(REMANENTE)==Encargos.Estado.COMPLETADO

func _actualizar() -> void:
	if _actualizando:return
	_actualizando = true
	var respuesta := defensor_vencido if hostil else escuchado and auxiliado
	# Cargar una partida anterior no debe recibir indicios del mundo que está por salir.
	if not Guardado._restaurando:
		if respuesta and pruebas.has("anclaje") and pruebas.has("excavacion"):
			Encargos.contar(REMANENTE.clave_de_conteo,&"respuesta")
		for clave in pruebas:
			Encargos.contar(NIDAL.clave_de_conteo,StringName(clave))
		if pruebas.size()==3:Encargos.contar(VERDAD.clave_de_conteo,&"presentacion")
	if Encargos.estado_de(REMANENTE)==Encargos.Estado.COMPLETADO and respuesta and not hostil:
		titulo = titulo_pacifico
	guia_preparado = Encargos.estado_de(VERDAD)==Encargos.Estado.COMPLETADO
	_actualizando = false
	cambiado.emit()

func _physics_process(_delta: float) -> void:
	if not Guardado._restaurando and guia_preparado and Encargos.puede_aceptar(PIEDAD) and not _anunciando and not Interfaz.ocupada():
		_anunciando = true
		_anunciar.call_deferred()

func _anunciar() -> void:
	if not is_inside_tree():return
	await Interfaz.dialogo.decir("La Voz",PIEDAD.oferta)
	if not is_inside_tree():return
	if Encargos.puede_aceptar(PIEDAD):Encargos.aceptar(PIEDAD)
	Interfaz.dialogo.cerrar()
	_anunciando = false
	Guardado.solicitar_guardado()

func a_diccionario() -> Dictionary:
	return {"escuchado":escuchado,"auxiliado":auxiliado,"hostil":hostil,"defensor_vencido":defensor_vencido,"pruebas":pruebas.duplicate(),"titulo":titulo}

func desde_diccionario(datos: Dictionary) -> void:
	escuchado = datos.get("escuchado",false)==true
	auxiliado = datos.get("auxiliado",false)==true
	hostil = datos.get("hostil",false)==true
	defensor_vencido = datos.get("defensor_vencido",false)==true
	pruebas.clear()
	var guardadas: Variant = datos.get("pruebas",[])
	if guardadas is Array:
		for clave in guardadas:
			if clave in ["anclaje","excavacion","nidal"] and not pruebas.has(clave):pruebas.append(clave)
	titulo = ""
	_actualizar()
	_actualizar.call_deferred()

## Única entrada jugable a la agresión; no compromete nada al leer el aviso o cancelar.
func solicitar_agresion(jugador: Jugador) -> bool:
	if _agresion_en_curso or Interfaz.ocupada() or not Encargos.iniciada(REMANENTE) or defensor_vencido:return false
	_agresion_en_curso=true
	if not hostil:
		await Interfaz.dialogo.decir("Maestro de obras",advertencia_del_maestro)
		var opcion: int=await Interfaz.dialogo.preguntar("Atacar al remanente",confirmacion_de_agresion,["No atacar","Confirmar ataque"],0)
		Interfaz.dialogo.cerrar()
		if opcion!=1:
			_agresion_en_curso=false
			return false
		declarar_hostilidad()
	while is_inside_tree() and Interfaz.ocupada():await get_tree().process_frame
	if not is_inside_tree() or not is_instance_valid(jugador):return false
	if not is_instance_valid(_defensor):_crear_defensor()
	var victoria: bool=await _defensor.entrar_en_combate(jugador)
	if not is_inside_tree():return false
	if victoria:registrar_victoria()
	_agresion_en_curso=false
	return victoria

func _crear_defensor() -> void:
	if is_instance_valid(_defensor) or defensor_vencido:return
	var refugio := get_parent().get_node("CamaraDelRemanente") as Node3D
	_defensor=preload("res://personajes/defensor_del_remanente.tscn").instantiate() as CriaturaDePrueba
	_defensor.position=Vector3(2,1.25,4)
	refugio.add_child(_defensor)
	# La figura y colisión del representante sirven en exploración; esta copia alimenta la arena.
	_defensor.set_physics_process(false)
