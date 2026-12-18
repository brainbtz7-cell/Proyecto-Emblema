class_name SeleccionDeClase
extends VBoxContainer
signal comenzar
signal volver
signal paso_actualizado
## Tiempo de aparición de cada nueva sección; no añade esperas al seleccionar.
@export_range(0,.8,.05) var duracion_despliegue:=.28
## Fracción del ancho útil reservada a las elecciones; la ficha ocupa el resto.
@export_range(.25,.45,.01) var proporcion_elecciones:=1.0/3.0
const TEXTOS=preload("res://interfaz/menu/textos_de_seleccion.gd")
var clases: OptionButton
var subclases: OptionButton
var descripcion: Label
var aceptar: Button
var _cuerpo: BoxContainer
var _elecciones: VBoxContainer
var _grupo_subclase: VBoxContainer
var _ficha: PanelContainer
var _titulo_ficha: Label
var _subtitulo_ficha: Label
var _encabezado: Label
var _nota: Label
var _acciones: BoxContainer
var _volver: Button
var _apariciones: Dictionary={}

func _ready() -> void:
	add_theme_constant_override("separation",20)
	_cuerpo=BoxContainer.new();_cuerpo.add_theme_constant_override("separation",32);add_child(_cuerpo)
	_elecciones=VBoxContainer.new();_elecciones.custom_minimum_size.x=300;_elecciones.size_flags_horizontal=SIZE_FILL
	_elecciones.add_theme_constant_override("separation",12);_cuerpo.add_child(_elecciones)
	_encabezado=_rotulo("Elegí tu clase",_elecciones)
	_encabezado.add_theme_font_size_override("font_size",30)
	_rotulo("Clase",_elecciones)
	clases=OptionButton.new();clases.name="Clase";clases.custom_minimum_size.y=46;_elecciones.add_child(clases)
	for clase: String in CatalogoDeClases.CLASES:
		clases.add_item(clase);clases.set_item_metadata(clases.item_count-1,clase)
	_grupo_subclase=VBoxContainer.new();_grupo_subclase.add_theme_constant_override("separation",12);_elecciones.add_child(_grupo_subclase)
	_rotulo("Subclase",_grupo_subclase)
	subclases=OptionButton.new();subclases.name="Subclase";subclases.custom_minimum_size.y=46;_grupo_subclase.add_child(subclases)
	_nota=_rotulo("La clase queda fija durante la aventura.",_elecciones);_nota.theme_type_variation=&"Secundario"
	_ficha=PanelContainer.new();_ficha.name="InformacionDeClase";_ficha.custom_minimum_size.x=0;_ficha.size_flags_horizontal=SIZE_EXPAND_FILL;_ficha.size_flags_vertical=SIZE_SHRINK_BEGIN
	_ficha.add_theme_stylebox_override("panel",StyleBoxEmpty.new());_cuerpo.add_child(_ficha)
	preload("res://interfaz/menu/niebla_de_opcion.gd").aplicar(_ficha,.32)
	var margen:=MarginContainer.new()
	for lado: String in ["left","right","top","bottom"]:margen.add_theme_constant_override("margin_"+lado,0)
	_ficha.add_child(margen)
	var texto:=VBoxContainer.new();texto.add_theme_constant_override("separation",8);margen.add_child(texto)
	_titulo_ficha=_rotulo("",texto);_titulo_ficha.add_theme_font_size_override("font_size",30)
	_subtitulo_ficha=_rotulo("",texto);_subtitulo_ficha.add_theme_font_size_override("font_size",24);_subtitulo_ficha.add_theme_color_override("font_color",Color("c6d6d5"))
	descripcion=_rotulo("",texto);descripcion.theme_type_variation=&"Secundario"
	_acciones=BoxContainer.new();_acciones.size_flags_horizontal=SIZE_SHRINK_BEGIN;_acciones.add_theme_constant_override("separation",28);add_child(_acciones)
	_volver=Button.new();_volver.text="Volver";_volver.custom_minimum_size=Vector2(90,42);_volver.pressed.connect(func() -> void:volver.emit());_acciones.add_child(_volver)
	aceptar=Button.new();aceptar.text="Empezar aventura";aceptar.custom_minimum_size=Vector2(240,42)
	aceptar.pressed.connect(func() -> void:
		if CatalogoDeClases.valida(clase_elegida(),subclase_elegida()):comenzar.emit())
	_acciones.add_child(aceptar)
	for desplegable: OptionButton in [clases,subclases]:
		var espacio:=StyleBoxEmpty.new();espacio.content_margin_left=28;espacio.content_margin_right=14
		for estado: String in ["normal","hover","pressed","disabled","focus"]:desplegable.add_theme_stylebox_override(estado,espacio)
	clases.item_selected.connect(_al_elegir_clase);subclases.item_selected.connect(_actualizar_descripcion)
	reiniciar()
	hide()

func _rotulo(texto: String,padre: Node) -> Label:
	var etiqueta:=Label.new();etiqueta.text=texto;etiqueta.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	padre.add_child(etiqueta);return etiqueta
func reiniciar() -> void:
	for animacion: Tween in _apariciones.values():
		if animacion.is_valid():animacion.kill()
	_apariciones.clear()
	clases.select(-1);clases.text="Elegí una clase"
	subclases.clear();subclases.select(-1);subclases.text="Elegí una subclase"
	_grupo_subclase.hide();_ficha.hide();_nota.hide();aceptar.hide();aceptar.disabled=true
	_encabezado.text="Elegí tu clase";descripcion.text=""
	_aplicar_argumentos()
	paso_actualizado.emit()
func _aplicar_argumentos() -> void:
	var argumentos:=OS.get_cmdline_user_args()
	if "--clerigo-muro" in argumentos or "--clerigo-asedio" in argumentos:_elegir_por_argumento(1,"asedio" if "--clerigo-asedio" in argumentos else "muro")
	if "--picaro-duelista" in argumentos or "--picaro-asesino" in argumentos:_elegir_por_argumento(2,"asesino" if "--picaro-asesino" in argumentos else "duelista")
func adaptar(ancho: float) -> void:
	_cuerpo.vertical=ancho<740
	var columna:=ancho if _cuerpo.vertical else (ancho-_cuerpo.get_theme_constant("separation"))*proporcion_elecciones
	_elecciones.custom_minimum_size.x=0 if _cuerpo.vertical else columna
	_elecciones.size_flags_horizontal=SIZE_EXPAND_FILL if _cuerpo.vertical else SIZE_FILL
	_ficha.custom_minimum_size.x=0
	_acciones.vertical=columna<365
	_acciones.add_theme_constant_override("separation",16 if _acciones.vertical else 24)
	aceptar.custom_minimum_size.x=190 if columna<260 else 240
func clase_elegida() -> String:
	return str(clases.get_item_metadata(clases.selected)) if clases.selected>=0 else ""
func subclase_elegida() -> String:
	return str(subclases.get_item_metadata(subclases.selected)) if subclases.selected>=0 else ""
func _al_elegir_clase(_indice: int) -> void:
	var clase:=clase_elegida()
	if not CatalogoDeClases.CLASES.has(clase):return
	subclases.clear()
	for id: String in CatalogoDeClases.CLASES[clase]:
		subclases.add_item(CatalogoDeClases.CLASES[clase][id].nombre);subclases.set_item_metadata(subclases.item_count-1,id)
	subclases.select(-1);subclases.text="Elegí una subclase"
	aceptar.hide();aceptar.disabled=true
	_titulo_ficha.text=clase;_subtitulo_ficha.hide();descripcion.text=TEXTOS.CLASES[clase]
	_encabezado.text="Elegí tu subclase"
	_revelar(_ficha);_revelar(_grupo_subclase);_revelar(_nota)
	paso_actualizado.emit()
func _actualizar_descripcion(_indice: int) -> void:
	var clase:=clase_elegida();var subclase:=subclase_elegida()
	if not CatalogoDeClases.valida(clase,subclase):return
	_subtitulo_ficha.text=CatalogoDeClases.CLASES[clase][subclase].nombre;_subtitulo_ficha.show()
	descripcion.text=TEXTOS.CLASES[clase]+"\n\n"+TEXTOS.SUBCLASES.get(subclase,CatalogoDeClases.CLASES[clase][subclase].descripcion)
	_encabezado.text="Tu camino está elegido"
	aceptar.disabled=false;_revelar(aceptar);paso_actualizado.emit()
func _revelar(control: Control) -> void:
	if _apariciones.has(control) and _apariciones[control].is_valid():_apariciones[control].kill()
	control.show();control.modulate.a=0
	var animacion:=create_tween();_apariciones[control]=animacion
	animacion.tween_property(control,"modulate:a",1.0,duracion_despliegue).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
func _elegir_por_argumento(indice: int,subclase: String) -> void:
	clases.select(indice);_al_elegir_clase(indice)
	for i in subclases.item_count:
		if subclases.get_item_metadata(i)==subclase:subclases.select(i);_actualizar_descripcion(i);break
