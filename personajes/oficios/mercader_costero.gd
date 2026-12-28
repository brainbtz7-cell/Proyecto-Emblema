extends DadorDeEncargos
## Servicio sobre el habitante existente; no ofrece encargos ni altera su figura.
@export var catalogo: CatalogoTienda
## Distancia máxima desde el protagonista para abrir y operar el puesto.
@export_range(1,5,.1) var alcance_servicio := 3.0
var comercio := EstadoTienda.new()

func _ready() -> void:
	comercio.configurar(catalogo)
	super._ready()
	add_to_group(&"persistentes")
	comercio.cambiado.connect(func() -> void: Guardado.solicitar_guardado())

func _actualizar() -> void:
	_zona.disponible = is_visible_in_tree() and not comercio.ofertas.is_empty()
	_zona.accion = ("Comerciar · " if habilitado() else "Consultar puesto · ")+nombre
	_globo.hide()

func accesible(jugador: Jugador) -> bool:
	return is_instance_valid(jugador) and is_visible_in_tree() and global_position.distance_to(jugador.global_position)<=alcance_servicio and not comercio.ofertas.is_empty()

func habilitado() -> bool:
	return catalogo!=null and (catalogo.encargo_requerido==null or Encargos.estado_de(catalogo.encargo_requerido)==Encargos.Estado.COMPLETADO)

func _al_hablar(jugador: Jugador) -> void:
	if not accesible(jugador) or Interfaz.ocupada():return
	if habilitado():Interfaz.abrir_comercio(self,jugador)
	else:
		await Interfaz.dialogo.decir(nombre,"Disculpá que tenga todo guardado. Con lo que pasa en Albor no me animo a abrir el puesto. Cuando se aclare, pasá de nuevo y te atiendo con gusto.")
		Interfaz.dialogo.cerrar()

func a_diccionario() -> Dictionary:
	return comercio.a_diccionario()

func desde_diccionario(datos: Dictionary) -> void:
	comercio.restaurar(datos)
