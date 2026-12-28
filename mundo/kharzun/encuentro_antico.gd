extends Node
## Usa el progreso y la escritura transaccional del origen, sin un segundo guardado propio.
var ciudad: Node3D
var puesto: Node3D
var ajustes: Resource
var en_dialogo := false

func _ready() -> void:
	ajustes=ciudad.ajustes_antico
	puesto=preload("res://mundo/kharzun/puesto_kharzun.gd").new()
	puesto.name="Antico";puesto.titulo=ajustes.titulo;puesto.accion="Hablar con "+ajustes.nombre
	puesto.modelo=ajustes.modelo;puesto.position=ajustes.posicion
	ciudad.add_child(puesto);puesto.usado.connect(_hablar)
	ciudad.estado.cambiado.connect(_actualizar)
	_actualizar()

func _actualizar() -> void:
	var paso: String=ciudad.estado.origen.paso
	puesto.visible=paso in ["mision_antico","cueva"]
	puesto.habilitar(paso in ["mision_antico","cueva"])
	puesto.indicar_dialogo(&"encargo" if paso=="mision_antico" else &"")
	puesto.zona.accion=("Recordar el encargo de " if paso=="cueva" else "Hablar con ")+ajustes.nombre

func _hablar(actor: Node3D) -> void:
	if en_dialogo or ciudad.conversando or ciudad.combatiendo or Interfaz.ocupada() or not puesto.visible:return
	en_dialogo=true;ciudad.conversando=true;Interfaz.en_secuencia=true
	if puesto.atender_dialogo():Guardado.guardar()
	if actor!=null and actor.has_method("encarar"):actor.encarar(puesto.global_position)
	if ciudad.estado.origen.paso=="cueva":
		if is_instance_valid(ciudad.salida_de_prueba) and ciudad.salida_de_prueba.disponible():
			_terminar();await ciudad.salida_de_prueba.ofrecer(actor)
		else:
			await Interfaz.dialogo.decir(ajustes.nombre,ajustes.recordatorio);_terminar()
		return
	if not ciudad.estado.origen.hitos.has("marca_reconocida"):
		for texto: String in ajustes.reconocimiento:
			await Interfaz.dialogo.decir(ajustes.nombre,texto)
		if not ciudad.confirmar_accion("marca_reconocida"):
			_terminar();return
	for texto: String in ajustes.encargo:
		await Interfaz.dialogo.decir(ajustes.nombre,texto)
	var respuesta: int=await Interfaz.dialogo.preguntar(ajustes.nombre,ajustes.propuesta,[ajustes.respuesta_aceptar,ajustes.respuesta_prepararse],1)
	if respuesta==0 and ciudad.confirmar_accion("encargo_antico"):
		Interfaz.mostrar_aviso_contextual(ajustes.titulo_encargo,ajustes.confirmacion)
	_terminar()

func _terminar() -> void:
	Interfaz.dialogo.cerrar();en_dialogo=false;ciudad.conversando=false;Interfaz.en_secuencia=false
	_actualizar()

func _exit_tree() -> void:
	if en_dialogo:
		Interfaz.dialogo.cerrar();Interfaz.en_secuencia=false
		if is_instance_valid(ciudad):ciudad.conversando=false
