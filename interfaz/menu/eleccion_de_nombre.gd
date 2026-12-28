extends VBoxContainer
## Identidad elegida antes de los fundidos, con el fondo y la tipografía del menú.
signal confirmado(nombre: String)
signal volver
const NOMBRE=preload("res://interfaz/narrativa/nombre_de_personaje.gd")
var texto_titulo := "Elegí tu nombre"
var texto_campo := "Tu nombre"
var texto_aceptar := "Empezar aventura"
var texto_volver := "Volver"
var campo: LineEdit
var aviso: Label
var aceptar: Button
func _ready() -> void:
	add_theme_constant_override("separation",16)
	var titulo:=Label.new();titulo.text=texto_titulo;titulo.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;titulo.add_theme_font_size_override("font_size",30);add_child(titulo)
	campo=LineEdit.new();campo.name="NombreDelPersonaje";campo.placeholder_text=texto_campo;campo.max_length=NOMBRE.MAXIMO;campo.custom_minimum_size=Vector2(0,48);add_child(campo)
	var estilo:=StyleBoxFlat.new();estilo.bg_color=Color(.035,.07,.08,.48);estilo.set_content_margin_all(10);estilo.border_color=Color("71857e");estilo.border_width_bottom=1
	campo.add_theme_stylebox_override("normal",estilo);campo.add_theme_stylebox_override("focus",estilo.duplicate())
	aviso=Label.new();aviso.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;aviso.theme_type_variation=&"Secundario";add_child(aviso)
	var acciones:=HBoxContainer.new();acciones.add_theme_constant_override("separation",22);add_child(acciones)
	var regresar:=Button.new();regresar.text=texto_volver;regresar.custom_minimum_size=Vector2(90,42);acciones.add_child(regresar);regresar.pressed.connect(func() -> void:volver.emit())
	aceptar=Button.new();aceptar.text=texto_aceptar;aceptar.custom_minimum_size=Vector2(220,42);acciones.add_child(aceptar);aceptar.pressed.connect(_confirmar)
	campo.text_submitted.connect(func(_texto: String) -> void:_confirmar());reiniciar();hide()
func reiniciar() -> void:
	campo.text="";aviso.text="Hasta 24 caracteres.";aceptar.disabled=false
func _confirmar() -> void:
	if aceptar.disabled:return
	var elegido:=NOMBRE.normalizar(campo.text)
	if not NOMBRE.es_valido(elegido):
		aviso.text="Usá un nombre que empiece con una letra, de hasta 24 caracteres.";campo.grab_focus();return
	campo.text=elegido;confirmado.emit(elegido)
