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

static var _signo: ImageTexture

func _actualizar() -> void:
	if _zona == null:return
	_zona.disponible = is_visible_in_tree()
	_zona.accion = "Leer tablón"
	var entregar := false
	var aceptar := false
	for encargo: Encargo in publicaciones():
		if Encargos.estado_de(encargo) == Encargos.Estado.CUMPLIDO:
			entregar = true
			break
		aceptar = aceptar or (Encargos.puede_aceptar(encargo) and not Encargos.consulta_pendiente(encargo))
	if not entregar and not aceptar:
		var c := progreso_cacerias()
		if c != null:
			for ficha: Resource in cacerias_publicadas():
				var clave := str(ficha.clave)
				if not c.completada(clave) and not clave in c.asignadas:
					aceptar = true
					break
	_globo.visible = _zona.disponible and (entregar or aceptar)
	if not _globo.visible:return
	if _signo == null:
		var imagen := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
		imagen.fill(Color.TRANSPARENT)
		imagen.fill_rect(Rect2i(3, 1, 10, 11), Color.BLACK)
		imagen.fill_rect(Rect2i(4, 2, 8, 9), Color.WHITE)
		imagen.fill_rect(Rect2i(5, 11, 4, 3), Color.BLACK)
		imagen.fill_rect(Rect2i(6, 10, 2, 3), Color.WHITE)
		imagen.fill_rect(Rect2i(7, 3, 2, 5), Color.BLACK)
		imagen.fill_rect(Rect2i(7, 9, 2, 1), Color.BLACK)
		_signo = ImageTexture.create_from_image(imagen)
	_globo.texture = _signo
	_globo.modulate = Color("ffda57") if entregar else Color.WHITE


func _al_hablar(_jugador: Jugador) -> void:
	Interfaz.abrir_tablon(self)

func _encargo_actual() -> Encargo:
	if cadena==null:return null
	for estado: int in [Encargos.Estado.CUMPLIDO,Encargos.Estado.DISPONIBLE,Encargos.Estado.ACTIVO]:
		for encargo: Encargo in publicaciones():
			if Encargos.estado_de(encargo)==estado:return encargo
	return null

## Las cacerías mantienen su progreso propio, sin contarlas como encargos del pueblo.
func cacerias_publicadas() -> Array[Resource]:
	var lista: Array[Resource]=[]
	var c:=progreso_cacerias()
	if c==null:return lista
	for ficha: Resource in c.kit.definiciones_de_caceria:
		if c.ofertable(str(ficha.clave),get_tree().get_first_node_in_group("protagonista").nivel_de_prueba):lista.append(ficha)
	return lista

func progreso_cacerias() -> CaceriasDelExplorador:
	if cadena==null or cadena.nombre!="Puerto Junco":return null
	var jugador:=get_tree().get_first_node_in_group("protagonista")
	if jugador==null or not jugador.estilo_de_pelea is EstiloDelExplorador:return null
	var c: CaceriasDelExplorador=jugador.estilo_de_pelea.cacerias
	return c if c.kit.asignacion_por_maestro else null
