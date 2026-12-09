extends DadorDeEncargos
## Anuncios locales con los mismos objetivos, solicitantes y requisitos de la aventura.
@export var cadena: CadenaDeEncargos

func _ready() -> void:
	if cadena==null:cadena=load("res://encargos/cadenas/puerto_albor.tres" if name=="TablonAlbor" else "res://encargos/cadenas/puerto_junco.tres")
	super._ready()

func publicaciones() -> Array[Encargo]:
	var lista: Array[Encargo] = []
	for id: StringName in cadena.encargos:
		var encargo: Encargo = load("res://encargos/%s.tres"%id)
		if encargo.de_la_voz or Encargos.estado_de(encargo)==Encargos.Estado.BLOQUEADO:continue
		if encargo.oculto_hasta_iniciar and not Encargos.iniciada(encargo):continue
		if encargo.inicio_en_evento and not Encargos.iniciada(encargo):continue
		lista.append(encargo)
	for encargo: Encargo in encargos:
		if not lista.has(encargo) and not encargo.de_la_voz and Encargos.estado_de(encargo)!=Encargos.Estado.BLOQUEADO and (not encargo.inicio_en_evento or Encargos.iniciada(encargo)):lista.append(encargo)
	return lista

func _actualizar() -> void:
	if _zona==null:return
	_zona.disponible = is_visible_in_tree()
	_zona.accion = "Leer tablón"
	_globo.hide()
	for encargo: Encargo in publicaciones():
		if Encargos.puede_aceptar(encargo) and not Encargos.consulta_pendiente(encargo):
			mostrar_marca(encargo)
			break

func _al_hablar(_jugador: Jugador) -> void:
	Interfaz.abrir_tablon(self)

func _encargo_actual() -> Encargo:
	if cadena==null:return null
	for estado: int in [Encargos.Estado.CUMPLIDO,Encargos.Estado.DISPONIBLE,Encargos.Estado.ACTIVO]:
		for encargo: Encargo in publicaciones():
			if Encargos.estado_de(encargo)==estado:return encargo
	return null
