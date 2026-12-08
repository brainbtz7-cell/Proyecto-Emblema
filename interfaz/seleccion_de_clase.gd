class_name SeleccionDeClase
extends VBoxContainer
signal comenzar
signal volver
var clases: OptionButton
var subclases: OptionButton
var descripcion: Label
var aceptar: Button

func _ready() -> void:
	add_theme_constant_override("separation",10)
	_rotulo("Elegí clase y subclase")
	_rotulo("Clase")
	clases=OptionButton.new()
	clases.custom_minimum_size.y=38
	add_child(clases)
	for clase: String in CatalogoDeClases.CLASES:
		clases.add_item(clase)
		clases.set_item_metadata(clases.item_count-1,clase)
	_rotulo("Subclase")
	subclases=OptionButton.new()
	subclases.custom_minimum_size.y=38
	add_child(subclases)
	descripcion=_rotulo("")
	descripcion.custom_minimum_size=Vector2(420,72)
	descripcion.add_theme_font_size_override("font_size",16)
	_rotulo("La clase queda fija durante la aventura.").add_theme_font_size_override("font_size",16)
	aceptar=Button.new()
	aceptar.text="Empezar aventura"
	aceptar.custom_minimum_size.y=40
	aceptar.pressed.connect(func() -> void:comenzar.emit())
	add_child(aceptar)
	var atras:=Button.new()
	atras.text="Volver"
	atras.custom_minimum_size.y=38
	atras.pressed.connect(func() -> void:volver.emit())
	add_child(atras)
	clases.item_selected.connect(_al_elegir_clase)
	subclases.item_selected.connect(_actualizar_descripcion)
	var argumentos:=OS.get_cmdline_user_args()
	if "--clerigo-muro" in argumentos or "--clerigo-asedio" in argumentos:clases.select(1)
	if "--picaro-duelista" in argumentos or "--picaro-asesino" in argumentos:clases.select(2)
	_al_elegir_clase(clases.selected)
	if "--clerigo-asedio" in argumentos:
		for i in subclases.item_count:
			if subclases.get_item_metadata(i)=="asedio":subclases.select(i)
		_actualizar_descripcion(subclases.selected)
	if "--picaro-asesino" in argumentos:
		for i in subclases.item_count:
			if subclases.get_item_metadata(i)=="asesino":subclases.select(i)
		_actualizar_descripcion(subclases.selected)
	hide()

func _rotulo(texto: String) -> Label:
	var etiqueta:=Label.new()
	etiqueta.text=texto
	etiqueta.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(etiqueta)
	return etiqueta

func clase_elegida() -> String:
	return str(clases.get_item_metadata(clases.selected))

func subclase_elegida() -> String:
	return str(subclases.get_item_metadata(subclases.selected)) if subclases.selected>=0 else ""

func _al_elegir_clase(_indice: int) -> void:
	subclases.clear()
	for id: String in CatalogoDeClases.CLASES[clase_elegida()]:
		subclases.add_item(CatalogoDeClases.CLASES[clase_elegida()][id].nombre)
		subclases.set_item_metadata(subclases.item_count-1,id)
	subclases.select(0)
	_actualizar_descripcion(0)

func _actualizar_descripcion(_indice: int) -> void:
	descripcion.text=CatalogoDeClases.CLASES[clase_elegida()][subclase_elegida()].descripcion
