extends Node3D
## Punto único de clase; su derrota vive en el guardado del Explorador, no en el respawn de fauna.
## Frecuencia de actualización de los cuatro puntos, sin recorrerlos en cada cuadro.
@export var intervalo := .5
var ejemplares: Dictionary[String,CriaturaDePrueba]={}
var criatura: CriaturaDePrueba:
	get:return ejemplares.get("uscita_especial_bajios") if is_instance_valid(ejemplares.get("uscita_especial_bajios")) else null
var _espera := .2

func _ready() -> void:Encargos.hito.connect(_al_entregar_hito)

func _al_entregar_hito(encargo: Encargo,estado: int) -> void:
	if estado!=Encargos.Estado.COMPLETADO:return
	var jugador:=get_tree().get_first_node_in_group("protagonista") as Node3D
	if jugador==null or not jugador.estilo_de_pelea is EstiloDelExplorador:return
	var c: CaceriasDelExplorador=jugador.estilo_de_pelea.cacerias
	for ficha: Resource in c.kit.definiciones_de_caceria:
		if ficha.encargo_de_desbloqueo!=encargo.id or c.completada(str(ficha.clave)):continue
		c.cambiado.emit()
		Interfaz.mostrar_aviso_contextual("El Maestro de cacerías te llama" if c.kit.asignacion_por_maestro else "Nueva cacería · "+str(ficha.titulo),c.resumen_de(ficha,jugador.nivel_de_prueba)+"\nConsultá el Diario.")

func _process(delta: float) -> void:
	_espera-=delta
	if _espera>0:return
	_espera=intervalo
	for clave: String in ejemplares.keys():
		if not is_instance_valid(ejemplares[clave]):ejemplares.erase(clave)
	var jugador := get_tree().get_first_node_in_group("protagonista") as Node3D
	if jugador==null or not jugador.estilo_de_pelea is EstiloDelExplorador:
		for animal: CriaturaDePrueba in ejemplares.values():
			if is_instance_valid(animal) and not animal._en_combate:animal.queue_free()
		return
	var c: CaceriasDelExplorador=jugador.estilo_de_pelea.cacerias
	for ficha: Resource in c.kit.definiciones_de_caceria:
		var clave: String=str(ficha.clave)
		var animal: CriaturaDePrueba=ejemplares.get(clave)
		if not c.pendiente(clave,jugador.nivel_de_prueba):
			if is_instance_valid(animal) and not animal._en_combate:animal.queue_free()
			continue
		if is_instance_valid(animal):continue
		var region := get_parent().get_node_or_null(ficha.region) as Node3D
		if region==null:continue
		var suelo := region.get_node_or_null("Terreno") as Terreno
		if suelo==null:continue
		var punto: Vector3=region.to_global(Vector3(ficha.sitio.x,0,ficha.sitio.y))
		punto.y=suelo.altura_en(punto.x,punto.z)+.1
		animal=load(ficha.escena).instantiate() as CriaturaDePrueba
		animal.name=clave.to_pascal_case()
		animal.clave_de_experiencia="caceria:"+clave
		# CriaturaDePrueba fija su hogar en _ready; situarla antes de entrar al árbol.
		animal.position=to_local(punto)
		add_child(animal)
		animal.get_node("Interactuable").accion="Desafiar al "+animal.nombre_de_combate
		ejemplares[clave]=animal
