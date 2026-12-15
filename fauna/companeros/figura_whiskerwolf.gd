extends Node3D
## Presentación del compañero: no tira dados, concede premios ni crea turnos.
const MODELO := preload("res://fauna/companeros/whiskerwolf/whiskerwolf.glb")
## Tamaño técnico provisional, independiente de las evoluciones futuras.
@export var escala_visual := 1.0
## El modelo fuente mira hacia +Z; la aventura usa -Z.
@export var giro_del_modelo := PI
## Caminar conserva su clip original: este desplazamiento alinea su apoyo con el suelo.
@export var apoyo_al_caminar := .09
## Selección visual editable; no altera los efectos de las órdenes.
@export var ataques := {"acoso":"leopard_skill_feipu","orden_impacto":"leopard_skill_feipu","orden_cegadora":"leopard_skill2","orden_desgarro":"leopard_skill_shuaiwei"}
## Momento del contacto dentro de cada clip, en fracción de su duración.
@export var contactos := {"acoso":.46,"orden_impacto":.46,"orden_cegadora":.58,"orden_desgarro":.60}
var cuerpo: Node3D
var animaciones: AnimationPlayer
var estado := ""
var _alineacion: Tween

func _ready() -> void:
	cuerpo = MODELO.instantiate()
	cuerpo.rotation.y = giro_del_modelo
	cuerpo.scale = Vector3.ONE*escala_visual
	add_child(cuerpo)
	animaciones = cuerpo.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
	# Sólo se duplican recursos para indicar bucles; las curvas importadas quedan intactas.
	for nombre in animaciones.get_animation_library_list():
		var copia := animaciones.get_animation_library(nombre).duplicate(true) as AnimationLibrary
		animaciones.remove_animation_library(nombre)
		animaciones.add_animation_library(nombre,copia)
	for clip in ["dog_walk","dog_run","horse_Swim_Forward"]:
		animaciones.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	locomocion(0.0,false)

func locomocion(rapidez: float,nadando: bool) -> void:
	var nuevo := "nado" if nadando else "carrera" if rapidez>6.0 else "caminar" if rapidez>.1 else "reposo"
	if estado == nuevo:return
	estado = nuevo
	if is_instance_valid(_alineacion):_alineacion.kill()
	if nuevo in ["caminar","reposo"]:cuerpo.position.y = apoyo_al_caminar*escala_visual
	elif nuevo=="carrera" and cuerpo.position.y>0:
		# Durante la mezcla aún hay pose de caminar: no retirar su apoyo antes de tiempo.
		_alineacion = create_tween()
		_alineacion.tween_interval(.10)
		_alineacion.tween_property(cuerpo,"position:y",0.0,.08)
	else:cuerpo.position.y = 0.0
	var clip := "horse_Swim_Forward" if nadando else "dog_run" if nuevo=="carrera" else "dog_walk"
	animaciones.play(clip,.10)
	if nuevo=="reposo":
		animaciones.seek(0.0,true)
		animaciones.pause()

func atacar(orden: String) -> float:
	estado = "ataque"
	if is_instance_valid(_alineacion):_alineacion.kill()
	cuerpo.position.y = 0.0
	var clip: String = ataques.get(orden,ataques.acoso)
	animaciones.play(clip,0.0)
	animaciones.seek(0.0,true)
	return animaciones.get_animation(clip).length

func fraccion_de_contacto(orden: String) -> float:
	return clampf(float(contactos.get(orden,contactos.acoso)),.05,.95)
