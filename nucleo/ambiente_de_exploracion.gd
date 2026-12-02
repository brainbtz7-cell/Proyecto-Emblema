extends Node
## Un único ambiente sigue al jugador real, nunca a su copia de combate ni a la cámara.
## Ajustes compartidos que se pueden editar en el Inspector del recurso.
@export var perfil: PerfilDeAmbiente = preload("res://nucleo/ambiente_salbruma.tres")
var olas: AudioStreamPlayer
var viento: AudioStreamPlayer
var distancia_al_agua := INF
var cercania := 0.0
var _tiempo := 0.0
var _objetivo_olas := 0.0
var _objetivo_viento := 0.0
var _ganancia_olas := 0.0
var _ganancia_viento := 0.0
var _jugador: Node3D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	olas = _bucle("Olas",&"ambiente_olas")
	viento = _bucle("Viento",&"ambiente_viento")
	add_to_group("ambiente_de_exploracion")

func _bucle(nombre: String,archivo: StringName) -> AudioStreamPlayer:
	var voz := AudioStreamPlayer.new()
	voz.name = nombre
	voz.volume_db = -80.0
	var original := Sonido._cargar(archivo) as AudioStreamWAV
	if original:
		var corriente := original.duplicate() as AudioStreamWAV
		corriente.loop_mode = AudioStreamWAV.LOOP_FORWARD
		corriente.loop_begin = 0
		corriente.loop_end = corriente.data.size()/2
		voz.stream = corriente
	add_child(voz)
	if voz.stream:
		voz.play()
		voz.stream_paused = true
	return voz

func _process(delta: float) -> void:
	_tiempo -= delta
	var jugador := get_tree().get_first_node_in_group("protagonista") as Node3D
	if jugador!=_jugador:
		_jugador = jugador
		_tiempo = 0.0
	if _tiempo<=0:
		_tiempo = perfil.intervalo
		_actualizar_objetivos()
	var ajuste := 1.0-exp(-perfil.rapidez_del_fundido*delta)
	_ganancia_olas = lerpf(_ganancia_olas,_objetivo_olas,ajuste) if not Sonido.silencio else 0.0
	_ganancia_viento = lerpf(_ganancia_viento,_objetivo_viento,ajuste) if not Sonido.silencio else 0.0
	_mezclar(olas,_ganancia_olas)
	_mezclar(viento,_ganancia_viento)

func _actualizar_objetivos() -> void:
	_objetivo_olas = 0.0
	_objetivo_viento = 0.0
	cercania = 0.0
	distancia_al_agua = INF
	if not is_instance_valid(_jugador) or not _jugador.is_inside_tree():return
	var interior := 0.0
	for edificio in get_tree().get_nodes_in_group("tabernas")+get_tree().get_nodes_in_group("interiores"):
		if edificio.contiene(_jugador.global_position):
			interior = perfil.interior_db
			break
	_objetivo_viento = db_to_linear(perfil.viento_db+Sonido.volumen_ambiente+interior)
	var mundo := Suelo.region_en(_jugador, _jugador.global_position)
	if mundo == null: return
	var terreno := mundo.get_node_or_null("Terreno") as Node3D
	var agua := mundo.get_node_or_null("Agua") as MeshInstance3D
	if terreno==null or agua==null or not terreno.has_method("altura_en"):return
	# Mide desde la superficie bajo los pies: un salto no cambia el ambiente.
	var suelo := _jugador.global_position
	suelo.y = maxf(agua.global_position.y, float(terreno.altura_en(suelo.x, suelo.z)))
	distancia_al_agua = medir_distancia(suelo,terreno,agua)
	cercania = 1.0-smoothstep(perfil.distancia_plena,perfil.alcance_del_agua,distancia_al_agua)
	_objetivo_olas = cercania*db_to_linear(perfil.olas_db+Sonido.volumen_ambiente+interior)

## Busca superficie inundada real; la altura del personaje sola no indica cercanía al agua.
func medir_distancia(p: Vector3,terreno: Node3D,agua: MeshInstance3D) -> float:
	var vertical := absf(p.y-agua.global_position.y)
	if vertical>perfil.alcance_del_agua or not agua.mesh is PlaneMesh:return INF
	if _hay_agua(Vector2(p.x,p.z),terreno,agua):return vertical
	var mejor := INF
	var vecino := Vector2.ZERO
	var origen := Vector2(p.x,p.z)
	var paso := perfil.paso_de_muestreo
	var inicio := ((origen-Vector2.ONE*perfil.alcance_del_agua)/paso).floor()*paso
	var cantidad := ceili(perfil.alcance_del_agua*2/paso)+1
	for x in cantidad:
		for z in cantidad:
			var punto := inicio+Vector2(x,z)*paso
			var distancia := sqrt(origen.distance_squared_to(punto)+vertical*vertical)
			if distancia>=minf(mejor,perfil.alcance_del_agua):continue
			if _hay_agua(punto,terreno,agua):
				mejor = distancia
				vecino = punto
	if is_inf(mejor):return INF
	# Refina el borde entre la muestra mojada y los pies, sin rayos contra edificios o puentes.
	var seco := origen
	for i in 6:
		var medio := vecino.lerp(seco,.5)
		if _hay_agua(medio,terreno,agua):vecino = medio
		else:seco = medio
	return sqrt(origen.distance_squared_to(vecino)+vertical*vertical)

func _hay_agua(p: Vector2,terreno: Node3D,agua: MeshInstance3D) -> bool:
	var local := agua.to_local(Vector3(p.x,agua.global_position.y,p.y))
	var extension: Vector2 = agua.mesh.size*.5
	if absf(local.x)>extension.x or absf(local.z)>extension.y:return false
	var en_terreno := terreno.to_local(Vector3(p.x,agua.global_position.y,p.y))
	if absf(en_terreno.x)>terreno.tamano*.5 or absf(en_terreno.z)>terreno.tamano*.5:
		return true # El shader también dibuja mar abierto fuera de la malla del terreno.
	return terreno.altura_en(p.x,p.y)<agua.global_position.y-.025

func _mezclar(voz: AudioStreamPlayer,ganancia: float) -> void:
	voz.volume_db = linear_to_db(maxf(ganancia,.00001))
	voz.stream_paused = ganancia<.00001 or Sonido.silencio
