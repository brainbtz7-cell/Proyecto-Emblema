extends TextureRect
## Ilustración aprobada con movimiento ambiental; no carga el mundo de la aventura.
@export var ajustes: Resource=preload("res://interfaz/menu/ajustes_cueva.tres")

class Sedimento extends Node2D:
	var puntos: Array[Vector2]=[]
	var radios: Array[float]=[]
	var opacidades: Array[float]=[]
	func _draw() -> void:
		for i in puntos.size():
			draw_circle(puntos[i],radios[i],Color(.48,.65,.68,opacidades[i]),true,-1,true)

var sedimento: Sedimento
var material_agua: ShaderMaterial
var tiempo := 0.0
var pulso := 0.0
var _proximo_pulso := 0.0
var _inicio_pulso := -100.0
var _acumulado := 0.0
var _azar := RandomNumberGenerator.new()
var _particulas: Array[Vector4]=[]

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode=TextureRect.STRETCH_SCALE
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	texture=preload("res://interfaz/menu/arte/cueva_profunda_aprobada.png")
	material_agua=ShaderMaterial.new()
	material_agua.shader=preload("res://interfaz/menu/imagen_sumergida.gdshader")
	material=material_agua
	material_agua.set_shader_parameter("centro_luz",ajustes.centro_luz)
	material_agua.set_shader_parameter("radio_luz",ajustes.radio_luz)
	material_agua.set_shader_parameter("color_luz",ajustes.presencia)
	material_agua.set_shader_parameter("intensidad_luz",ajustes.luz_destello)
	material_agua.set_shader_parameter("distorsion",ajustes.distorsion)
	_azar.seed=ajustes.semilla
	sedimento=Sedimento.new()
	sedimento.name="SedimentoSuspendido"
	add_child(sedimento)
	for i in ajustes.particulas:
		_particulas.append(Vector4(_azar.randf(),_azar.randf(),_azar.randf_range(.65,1.3),_azar.randf_range(0,TAU)))
	_proximo_pulso=_azar.randf_range(ajustes.intervalo_pulsos.x,ajustes.intervalo_pulsos.y)
	resized.connect(_dimensionar)
	_dimensionar()

func _dimensionar() -> void:
	if texture==null:return
	# Recorte simétrico: conserva proporciones y el centro de la cueva en cada pantalla.
	var aspecto_imagen:=texture.get_width()/float(texture.get_height())
	var aspecto_pantalla:=size.x/maxf(1,size.y)
	var recorte:=Vector2(minf(1,aspecto_pantalla/aspecto_imagen),minf(1,aspecto_imagen/aspecto_pantalla))
	material_agua.set_shader_parameter("recorte",recorte)
	_actualizar_sedimento()

func _process(delta: float) -> void:
	_actualizar_animacion(delta,get_window().has_focus())

func _actualizar_animacion(delta: float,con_foco: bool) -> void:
	if not is_visible_in_tree() or not ajustes.animado or not con_foco:
		_acumulado=0
		return
	_acumulado+=maxf(0,delta)
	if _acumulado<1.0/maxf(1,ajustes.cuadros_por_segundo):return
	var paso:=_acumulado
	_acumulado=0
	avanzar_animacion(paso)

func avanzar_animacion(delta: float) -> void:
	tiempo+=maxf(0,delta)
	if tiempo>=_proximo_pulso:
		_inicio_pulso=tiempo
		_proximo_pulso=tiempo+maxf(ajustes.duracion_pulso+1.0,_azar.randf_range(ajustes.intervalo_pulsos.x,ajustes.intervalo_pulsos.y))
	var edad:=tiempo-_inicio_pulso
	var t:=clampf(edad/maxf(.1,ajustes.duracion_pulso),0,1)
	var envolvente:=pow(sin(t*PI),2.0) if edad>=0 and edad<ajustes.duracion_pulso else 0.0
	pulso=envolvente*(.8+.2*pow(sin(t*PI*2),2.0))
	material_agua.set_shader_parameter("pulso",pulso)
	material_agua.set_shader_parameter("tiempo",tiempo)
	_actualizar_sedimento()

func _actualizar_sedimento() -> void:
	if sedimento==null:return
	sedimento.puntos.clear()
	sedimento.radios.clear()
	sedimento.opacidades.clear()
	var escala:=maxf(.5,size.y/1080.0)
	for base in _particulas:
		var uv:=Vector2(fposmod(base.x+sin(tiempo*.045+base.w)*.008,1.0),fposmod(base.y-tiempo*ajustes.velocidad_sedimento*base.z,1.0))
		var borde:=smoothstep(0,.08,uv.y)*(1-smoothstep(.92,1,uv.y))
		sedimento.puntos.append(uv*size)
		sedimento.radios.append(base.z*escala)
		sedimento.opacidades.append(ajustes.opacidad_sedimento*base.z*borde)
	sedimento.queue_redraw()
