extends Node3D
## Punto único de clase; su derrota vive en el guardado del Explorador, no en el respawn de fauna.
## Coordenada regional fija, al sur del sendero central y lejos de los dos secretos.
@export var sitio := Vector2(-2,35)
## Escena sustituible para futuras cacerías con otros rasgos y fichas.
@export var ejemplar: PackedScene=preload("res://fauna/uscita_especial.tscn")
var criatura: CriaturaDePrueba
var _espera := .2

func _process(delta: float) -> void:
	_espera-=delta
	if _espera>0:return
	_espera=.5
	var jugador := get_tree().get_first_node_in_group("protagonista") as Node3D
	var activa := false
	if jugador!=null and jugador.estilo_de_pelea is EstiloDelExplorador:
		var c: CaceriasDelExplorador=jugador.estilo_de_pelea.cacerias
		activa=c.disponible(jugador.nivel_de_prueba) and not c.vinculo
	if not activa:
		if is_instance_valid(criatura) and not criatura._en_combate:
			criatura.queue_free()
		return
	if is_instance_valid(criatura):return
	var suelo := get_parent().get_node("Terreno") as Terreno
	position=Vector3(sitio.x,suelo.altura_en(sitio.x,sitio.y),sitio.y)
	criatura=ejemplar.instantiate() as CriaturaDePrueba
	criatura.name="EjemplarEspecial"
	criatura.clave_de_experiencia="caceria:uscita_especial_bajios"
	add_child(criatura)
	criatura.position=Vector3.UP*.1
	criatura.get_node("Interactuable").accion="Desafiar al Uscita especial"
