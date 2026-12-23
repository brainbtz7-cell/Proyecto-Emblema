extends SceneTree
## Navegación y fundidos reales con destino ligero: no construye el mundo ni toca la partida habitual.
class PreparacionLigera extends "res://interfaz/menu/preparacion_de_escena.gd":
	var fallar:=false
	func _init() -> void:
		super("res://mundo/salbruma/salbruma.tscn")
		var destino:=Node.new();destino.name="DestinoDeApertura"
		recurso=PackedScene.new();recurso.pack(destino);destino.free()
	func iniciar() -> Error:solicitada=true;return OK
	func estado() -> int:return ResourceLoader.THREAD_LOAD_FAILED if fallar else ResourceLoader.THREAD_LOAD_LOADED
	func recoger() -> PackedScene:return null if fallar else recurso
var total:=0
var fallos:=0
var guardado: Node
var fases: Array[Dictionary]=[]
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	total+=1
	if not valor:fallos+=1
	print("SALVATION: ",texto," = ",valor)
func cuadros(n:=6) -> void:
	for i in n:await process_frame
func crear_menu() -> Control:
	var menu: Control=load("res://interfaz/menu_principal.tscn").instantiate()
	root.add_child(menu);current_scene=menu
	menu._preparacion=PreparacionLigera.new()
	menu.fabrica_de_preparacion=func(_destino: String) -> RefCounted:return menu._preparacion
	# Este contrato termina en el negro: la visión real se comprueba por separado.
	menu.escena_primera_vision=null
	menu.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);menu.size=Vector2(1280,720)
	await cuadros()
	menu._acomodar_menu()
	return menu
func elegir(panel: SeleccionDeClase,clase: int,subclase: int) -> void:
	panel.clases.select(clase);panel.clases.item_selected.emit(clase)
	panel.subclases.select(subclase);panel.subclases.item_selected.emit(subclase)
func completar_nombre(menu: Control,texto: String="Luz") -> void:
	menu._identidad.campo.text=texto;menu._identidad.aceptar.pressed.emit()
func anotar_fase(fase: StringName) -> void:fases.append({"fase":str(fase),"tiempo":Time.get_ticks_msec()})
func crear_partida_temporal() -> String:
	var datos:={"version":1,"fecha":"prueba","escenarios":{},"sistemas":{"encargos":{},"fauna_anomala":{}}}
	var texto:=JSON.stringify(datos)
	var archivo:=FileAccess.open(guardado.ruta,FileAccess.WRITE);archivo.store_string(texto);archivo.close()
	return texto
func correr() -> void:
	Sonido.silencio=true;guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://salvation_prueba.json"
	var menu:=await crear_menu()
	verificar(menu._fondo_cueva.ajustes.texto_titulo=="EMBLEMA" and menu._fondo_cueva.titulo.texture is AtlasTexture,"título aprobado EMBLEMA como imagen transparente")
	verificar(not menu._preparacion.solicitada,"la portada no prepara la aventura")
	await menu._abrir_menu();await cuadros(12)
	verificar(menu._inicio.visible and menu._acciones.visible,"Comenzar aventura abre las opciones")
	var inicio: Control=menu._inicio
	verificar(absf(inicio.position.x-(menu.size.y-inicio.position.y-inicio.size.y))<1,"mismo margen izquierdo e inferior del menú")
	verificar(menu._velo_lectura.material==null and menu._velo_lectura.color.a==0,"sin degradé global sobre la cueva")
	for boton: Button in menu._acciones.get_children():
		verificar(boton.has_node("NieblaDeFondo") and boton.get_node("NieblaDeFondo").mouse_filter==Control.MOUSE_FILTER_IGNORE,"neblina sin interceptar clics: "+boton.text)
	menu._pedir_partida_nueva();await cuadros()
	var panel: SeleccionDeClase=menu._seleccion
	verificar(panel.clases.selected==-1 and panel.subclases.item_count==0,"clase sin preselección y sin subclases anticipadas")
	verificar(not panel._grupo_subclase.visible and not panel._ficha.visible and not panel.aceptar.visible,"opciones posteriores ocultas al comenzar")
	menu._confirmar_seleccion();verificar(not menu._cargando_mundo,"no permite empezar sin completar las elecciones")
	for i in panel.clases.item_count:
		panel.clases.select(i);panel.clases.item_selected.emit(i);await cuadros()
		var clase:=panel.clase_elegida()
		verificar(panel._grupo_subclase.visible and panel._ficha.visible and panel.subclases.selected==-1,"elegir "+clase+" revela información y solicita subclase")
		verificar(not panel.descripcion.text.is_empty() and panel.aceptar.disabled,"descripción de clase legible sin iniciar automáticamente")
		for j in panel.subclases.item_count:
			panel.subclases.select(j);panel.subclases.item_selected.emit(j);await cuadros()
			verificar(CatalogoDeClases.valida(clase,panel.subclase_elegida()) and not panel.aceptar.disabled and panel.aceptar.visible,"elección jugable completa: "+panel.subclase_elegida())
			verificar(panel._subtitulo_ficha.visible and panel.descripcion.text.contains("\n\n"),"ficha conserva clase y añade el enfoque de subclase")
			verificar(CatalogoDeClases.crear(clase,panel.subclase_elegida())!=null,"catálogo conserva el estilo de combate elegido")
	panel.clases.select(0);panel.clases.item_selected.emit(0)
	verificar(panel.subclases.selected==-1 and not panel.aceptar.visible,"cambiar clase invalida la subclase previa")
	elegir(panel,3,0);await cuadros(12)
	for medida: Vector2 in [Vector2(1280,720),Vector2(960,540),Vector2(640,480),Vector2(1920,1080)]:
		menu.size=medida;menu._acomodar_menu();await cuadros(12)
		verificar(Rect2(Vector2.ZERO,medida).encloses(menu._inicio.get_rect()),"selección dentro de pantalla: "+str(medida))
		verificar(panel._cuerpo.vertical==(menu._inicio.size.x<740),"ficha adaptada al ancho: "+str(medida))
		if medida.x==640:
			panel.aceptar.grab_focus();await cuadros(12)
			verificar(menu._zona_seleccion.get_global_rect().encloses(panel.aceptar.get_global_rect()),"teclado alcanza Empezar aventura en ventana pequeña")
	menu.size=Vector2(1280,720);menu._acomodar_menu();await cuadros()
	guardado.automatico=true
	var archivo_antes:=crear_partida_temporal()
	panel.aceptar.pressed.emit();completar_nombre(menu)
	verificar(menu._confirmacion.visible and not menu._cargando_mundo,"partida existente pide confirmación antes del fundido")
	menu._cancelar.pressed.emit()
	verificar(FileAccess.get_file_as_string(guardado.ruta)==archivo_antes,"cancelar conserva íntegra la partida temporal")
	menu._pedir_partida_nueva();elegir(panel,1,1);await cuadros(12)
	panel.aceptar.pressed.emit();completar_nombre(menu);menu.get_node("Inicio/Columna/Confirmacion/Confirmar").pressed.emit()
	menu.fase_de_apertura.connect(anotar_fase)
	# La primera fase se emitió en la misma pulsación; registrar su instante inicial.
	fases.append({"fase":"menu","tiempo":Time.get_ticks_msec()})
	verificar(menu._cargando_mundo and panel.clases.disabled,"selección bloqueada durante el fundido")
	verificar(not menu._estado.visible,"sin línea de carga que desplace el menú antes del fundido")
	verificar(guardado.clase_inicial=="Clérigo" and guardado.subclase_inicial=="asedio","la clase elegida se aplica antes de cargar")
	await create_timer(.75).timeout
	verificar(menu.fase_salida==&"menu" and menu._inicio.modulate.a>0 and menu._inicio.modulate.a<1 and menu._capa_negra.color.a==0,"primero desaparece solo el menú")
	await create_timer(.9).timeout
	verificar(menu.fase_salida==&"entorno" and not menu._inicio.visible and menu._capa_negra.visible,"después se oscurece la cueva")
	await create_timer(1.7).timeout
	verificar(menu.fase_salida==&"negro" and menu._capa_negra.color.a==1 and not menu.get_node("Fondo").visible,"negro completo antes del cambio de escena")
	verificar(fases.size()==3 and fases[0].fase=="menu" and fases[1].fase=="entorno" and fases[2].fase=="negro","instancias de apertura en orden")
	verificar(absf((fases[1].tiempo-fases[0].tiempo)/1000.0-1.5)<.16,"salida de menú dura 1,5 segundos")
	await scene_changed
	verificar(current_scene.name=="DestinoDeApertura","solo cambia de escena después del negro")
	current_scene.free();current_scene=null
	guardado.automatico=true
	var continuada:=crear_partida_temporal()
	menu=await crear_menu()
	menu._cargar_partida();await scene_changed
	verificar(current_scene.name=="DestinoDeApertura","Continuar conserva su acceso a la aventura")
	verificar(FileAccess.get_file_as_string(guardado.ruta)==continuada,"Continuar no reemplaza la partida por la selección nueva")
	current_scene.free();current_scene=null
	DirAccess.remove_absolute(guardado.ruta)
	guardado.automatico=false
	menu=await crear_menu();menu._preparacion.fallar=true
	menu._en_portada=false;menu._inicio.show();menu._comenzar.hide();menu._pedir_partida_nueva();elegir(menu._seleccion,0,0);await cuadros()
	menu._seleccion.aceptar.pressed.emit();completar_nombre(menu);await create_timer(4.1).timeout
	verificar(not menu._cargando_mundo and not menu._capa_negra.visible and menu._inicio.visible and menu._estado.visible,"fallo de carga vuelve a un menú utilizable")
	menu.free();current_scene=null
	for archivo: String in [guardado.ruta,guardado.ruta+".bak",guardado.ruta+".tmp"]:
		if FileAccess.file_exists(archivo):DirAccess.remove_absolute(archivo)
	print("SALVATION_MENU_FINAL controles=",total," fallos=",fallos);quit(fallos)
