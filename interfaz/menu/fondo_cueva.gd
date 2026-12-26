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

class Burbujas extends Node2D:
	var puntos: Array[Vector2]=[]
	var radios: Array[float]=[]
	var opacidades: Array[float]=[]
	func _draw() -> void:
		for i in puntos.size():
			var ancho:=maxf(.7,radios[i]*.15)
			draw_circle(puntos[i],radios[i],Color(.43,.65,.71,opacidades[i]),false,ancho,true)
			draw_arc(puntos[i],radios[i]*.72,-2.7,-1.4,8,Color(.72,.85,.88,opacidades[i]*.85),ancho*.8,true)

var sedimento: Sedimento
var burbujas: Burbujas
var algas: Node2D
var titulo: TextureRect
var material_agua: ShaderMaterial
var tiempo := 0.0
var pulso := 0.0
var corriente_actual := 0.0
var pulso_medio := 0.0
var pulso_boca := 0.0
var resonancia: AudioStreamPlayer
var _duracion_grupo := 0.0
var _grupo_sonoro := false
var _grupo_ya_sono := false
var _ultima_resonancia := -100.0
var _proximo_pulso := 0.0
var _inicio_pulso := -100.0
var _acumulado := 0.0
var _azar := RandomNumberGenerator.new()
var _azar_luz := RandomNumberGenerator.new()
var _destellos: Array[Dictionary]=[]
var _ultima_cantidad := 0
var _repeticiones_cantidad := 0
var _particulas: Array[Vector4]=[]
var _recorte := Vector2.ONE
var _imagen_mascara: Image

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode=TextureRect.STRETCH_SCALE
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	texture=preload("res://interfaz/menu/arte/cueva_abisal_siluetas_v3.png")
	material_agua=ShaderMaterial.new()
	material_agua.shader=preload("res://interfaz/menu/imagen_sumergida.gdshader")
	material=material_agua
	material_agua.set_shader_parameter("centro_luz",ajustes.centro_luz)
	material_agua.set_shader_parameter("radio_luz",ajustes.radio_luz)
	material_agua.set_shader_parameter("color_luz",ajustes.identidad.color_reflejo)
	material_agua.set_shader_parameter("color_nucleo",ajustes.identidad.color_nucleo)
	material_agua.set_shader_parameter("fuerza_medio",ajustes.fuerza_medio)
	material_agua.set_shader_parameter("fuerza_boca",ajustes.fuerza_boca)
	material_agua.set_shader_parameter("intensidad_luz",ajustes.luz_destello)
	material_agua.set_shader_parameter("apagado_luz",ajustes.apagado_luz)
	material_agua.set_shader_parameter("distorsion",0.0)
	material_agua.set_shader_parameter("velocidad_agua",ajustes.velocidad_agua)
	material_agua.set_shader_parameter("luz_ambiente",ajustes.luz_ambiente)
	material_agua.set_shader_parameter("luz_fondo",ajustes.luz_fondo)
	material_agua.set_shader_parameter("textura_alrededores",ajustes.textura_alrededores)
	material_agua.set_shader_parameter("gamma_alrededores",ajustes.gamma_alrededores)
	material_agua.set_shader_parameter("ocultar_suelo_alrededores",ajustes.ocultar_suelo_alrededores)
	material_agua.set_shader_parameter("mascara_cueva",ajustes.mascara_cueva)
	material_agua.set_shader_parameter("planos_roca",ajustes.planos_roca)
	material_agua.set_shader_parameter("ambiente_planos",ajustes.ambiente_planos)
	material_agua.set_shader_parameter("recuperacion_relieve",ajustes.recuperacion_relieve)
	_imagen_mascara=ajustes.mascara_cueva.get_image()
	material_agua.set_shader_parameter("umbral_silueta",ajustes.umbral_silueta)
	material_agua.set_shader_parameter("vineta",ajustes.vineta)
	material_agua.set_shader_parameter("ocultar_primer_plano",ajustes.ocultar_primer_plano)
	material_agua.set_shader_parameter("intensidad_reflejos",ajustes.intensidad_reflejos)
	_azar.seed=ajustes.semilla
	if ajustes.semilla_luz==0:_azar_luz.randomize()
	else:_azar_luz.seed=ajustes.semilla_luz
	titulo=load("res://interfaz/menu/titulo_de_cueva.gd").new()
	titulo.name="TituloTrasLasRocas"
	add_child(titulo)
	titulo.configurar(ajustes)
	algas=load("res://interfaz/menu/algas_cueva.gd").new()
	algas.name="AlgasDeLaCueva"
	algas.configurar(ajustes,texture.get_width()/float(texture.get_height()))
	add_child(algas)
	sedimento=Sedimento.new()
	sedimento.name="SedimentoSuspendido"
	add_child(sedimento)
	for i in ajustes.particulas:
		_particulas.append(Vector4(_azar.randf(),_azar.randf(),_azar.randf_range(.65,1.3),_azar.randf_range(0,TAU)))
	burbujas=Burbujas.new()
	burbujas.name="BurbujasAscendentes"
	add_child(burbujas)
	_proximo_pulso=ajustes.espera_inicial
	resonancia=AudioStreamPlayer.new()
	resonancia.name="ResonanciaDeLaPresencia"
	resonancia.stream=ajustes.identidad.resonancia
	resonancia.max_polyphony=1
	add_child(resonancia)
	resized.connect(_dimensionar)
	_dimensionar()

func _dimensionar() -> void:
	if texture==null:return
	# Recorte simétrico: conserva proporciones y el centro de la cueva en cada pantalla.
	var aspecto_imagen:=texture.get_width()/float(texture.get_height())
	var aspecto_pantalla:=size.x/maxf(1,size.y)
	var recorte:=Vector2(minf(1,aspecto_pantalla/aspecto_imagen),minf(1,aspecto_imagen/aspecto_pantalla))
	_recorte=recorte/maxf(1,ajustes.acercamiento)
	material_agua.set_shader_parameter("recorte",_recorte)
	titulo.encuadrar(size,_recorte,texture.get_size())
	_actualizar_sedimento()
	_actualizar_burbujas()
	algas.actualizar(tiempo,size,_recorte,maxf(pulso,pulso_medio))

func _process(delta: float) -> void:
	_actualizar_animacion(delta,get_window().has_focus())

func _actualizar_animacion(delta: float,con_foco: bool) -> void:
	resonancia.stream_paused=not con_foco or not is_visible_in_tree() or not ajustes.animado
	if Sonido.silencio or not ajustes.resonancia_habilitada:resonancia.stop()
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
		var duracion:=_preparar_grupo()
		_proximo_pulso=tiempo+duracion+_azar_luz.randf_range(ajustes.pausa_grupos.x,ajustes.pausa_grupos.y)
		_grupo_sonoro=_azar_luz.randf()<ajustes.probabilidad_resonancia
		_grupo_ya_sono=false
	var edad:=tiempo-_inicio_pulso
	pulso=_intensidad_descarga(edad)
	pulso_medio=_intensidad_descarga(edad-ajustes.retardo_medio)
	pulso_boca=_intensidad_descarga(edad-ajustes.retardo_boca)
	material_agua.set_shader_parameter("pulso",pulso)
	material_agua.set_shader_parameter("pulso_medio",pulso_medio)
	material_agua.set_shader_parameter("pulso_boca",pulso_boca)
	material_agua.set_shader_parameter("tiempo",tiempo)
	corriente_actual=envolvente_corriente(tiempo)
	material_agua.set_shader_parameter("distorsion",ajustes.distorsion*corriente_actual*2.0)
	titulo.actualizar(tiempo,maxf(pulso,pulso_medio),corriente_actual*2.0)
	_actualizar_sedimento()
	_actualizar_burbujas()
	algas.actualizar(tiempo,size,_recorte,maxf(pulso,pulso_medio))
	if pulso>.45 and _grupo_sonoro and not _grupo_ya_sono:_resonar()

func _resonar() -> void:
	if Sonido.silencio or not ajustes.resonancia_habilitada or tiempo-_ultima_resonancia<ajustes.silencio_resonancia:return
	_grupo_ya_sono=true
	_ultima_resonancia=tiempo
	resonancia.volume_db=clampf(ajustes.identidad.volumen_db+Sonido.volumen_ambiente,-60,-18)
	resonancia.play()

func _intensidad_descarga(edad: float) -> float:
	var intensidad:=0.0
	for destello in _destellos:
		var t: float=(edad-float(destello.inicio))/maxf(.01,float(destello.duracion))
		if t<0 or t>=1:continue
		var envolvente:=smoothstep(0,.30,t)*(1-smoothstep(.40,1,t))
		intensidad=maxf(intensidad,envolvente*float(destello.intensidad))
	return clampf(intensidad,0,1)

func _preparar_grupo() -> float:
	var pesos: Vector3=ajustes.pesos_destellos.max(Vector3.ZERO)
	var sorteo:=_azar_luz.randf()*maxf(.001,pesos.x+pesos.y+pesos.z)
	var cantidad:=1 if sorteo<pesos.x else 2 if sorteo<pesos.x+pesos.y else 3
	# Evita largas repeticiones sin convertir la secuencia en una alternancia fija.
	if cantidad==_ultima_cantidad and _repeticiones_cantidad>=2 and pesos.x+pesos.y+pesos.z>pesos[cantidad-1]:
		pesos[cantidad-1]=0
		sorteo=_azar_luz.randf()*(pesos.x+pesos.y+pesos.z)
		cantidad=1 if sorteo<pesos.x else 2 if sorteo<pesos.x+pesos.y else 3
	_repeticiones_cantidad=_repeticiones_cantidad+1 if cantidad==_ultima_cantidad else 1
	_ultima_cantidad=cantidad
	_destellos.clear()
	var inicio:=0.0
	for i in cantidad:
		var duracion:=maxf(.05,_azar_luz.randf_range(ajustes.duracion_destellos.x,ajustes.duracion_destellos.y))
		var intensidad:=clampf(_azar_luz.randf_range(ajustes.intensidad_destellos.x,ajustes.intensidad_destellos.y),0,1)
		_destellos.append({"inicio":inicio,"duracion":duracion,"intensidad":intensidad})
		inicio+=duracion
		if i<cantidad-1:inicio+=maxf(.05,_azar_luz.randf_range(ajustes.separacion_destellos.x,ajustes.separacion_destellos.y))
	_duracion_grupo=inicio+maxf(ajustes.retardo_medio,ajustes.retardo_boca)
	return _duracion_grupo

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
		sedimento.opacidades.append(ajustes.opacidad_sedimento*base.z*borde*_visibilidad_cueva(uv))
	sedimento.queue_redraw()

func _actualizar_burbujas() -> void:
	if burbujas==null:return
	burbujas.puntos.clear()
	burbujas.radios.clear()
	burbujas.opacidades.clear()
	var escala:=maxf(.5,size.y/720.0)
	for grupo in mini(3,ajustes.focos_burbujas.size()):
		var periodo: float=maxf(1,ajustes.intervalos_burbujas[grupo])
		if tiempo<periodo:continue
		var edad:=fposmod(tiempo,periodo)
		var foco: Vector2=ajustes.focos_burbujas[grupo]
		for i in ajustes.burbujas_por_grupo:
			var t: float=(edad-i*.17)/maxf(.1,ajustes.duracion_grupo_burbujas)
			if t<0 or t>=1:continue
			var fase: float=grupo*2.1+i*1.7
			var x: float=foco.x+sin(t*4+fase)*.008+float(i%3-1)*.007
			var y: float=foco.y-t*(.24+.025*(i%3))
			var borde: float=smoothstep(0,.12,t)*(1-smoothstep(.7,1,t))
			burbujas.puntos.append(Vector2(x,y)*size)
			burbujas.radios.append(lerpf(ajustes.radio_burbujas.x,ajustes.radio_burbujas.y,float(i%4)/3)*escala*(.85+t*.25))
			burbujas.opacidades.append(ajustes.opacidad_burbujas*borde)
	burbujas.queue_redraw()

func _visibilidad_cueva(uv_pantalla: Vector2) -> float:
	# El sedimento conserva el contorno de roca; los tres respiraderos usan sus propias zonas.
	var uv: Vector2=(uv_pantalla-Vector2(.5,.5))*_recorte+Vector2(.5,.5)
	if uv.x<0 or uv.x>1 or uv.y<0 or uv.y>1:return 0.0
	var x:=mini(_imagen_mascara.get_width()-1,int(uv.x*_imagen_mascara.get_width()))
	var y:=mini(_imagen_mascara.get_height()-1,int(uv.y*_imagen_mascara.get_height()))
	var contorno:=_imagen_mascara.get_pixel(x,y).r
	return contorno*(1-smoothstep(ajustes.ocultar_primer_plano.x,ajustes.ocultar_primer_plano.y,uv.y))

func envolvente_corriente(instante: float) -> float:
	var periodo: float=maxf(1,ajustes.intervalo_corriente)
	if instante<periodo:return 0.0
	var t: float=fposmod(instante,periodo)/minf(periodo,ajustes.duracion_corriente)
	if t>=1:return 0.0
	return smoothstep(0,.3,t)*(1-smoothstep(.65,1,t))
