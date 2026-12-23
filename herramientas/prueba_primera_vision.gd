extends "res://herramientas/prueba_menu_salvation.gd"
## Visión y persistencia reales con destino mínimo: sin importar ni simular el mundo.
var VISION: PackedScene
const NOMBRE=preload("res://interfaz/narrativa/nombre_de_personaje.gd")
var salidas:=0
func borrar_archivos() -> void:
	for sufijo: String in ["",".bak",".tmp"]:
		if FileAccess.file_exists(guardado.ruta+sufijo):DirAccess.remove_absolute(guardado.ruta+sufijo)
func nueva_vision() -> Control:
	var vision:=VISION.instantiate();root.add_child(vision);vision.set_process(false);vision.fondo.set_process(false);vision.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);vision.size=Vector2(1280,720)
	vision.terminada.connect(func(_continuar: bool) -> void:salidas+=1)
	return vision
func llegar_al_nombre(vision: Control) -> void:
	vision.avanzar_tiempo(vision.ajustes.silencio_inicial);vision.avanzar_tiempo(vision.ajustes.revelacion)
	for i in 3:
		vision.avanzar_tiempo(vision.ajustes.pausa_de_lectura);vision._avanzar()
func cerrar_vision(vision: Control) -> void:
	vision.avanzar_tiempo(vision.ajustes.pausa_de_lectura);vision._avanzar()
	vision.avanzar_tiempo(vision.ajustes.pausa_de_lectura);vision._avanzar()
	vision.avanzar_tiempo(vision.ajustes.fundido_final)
func correr() -> void:
	VISION=load("res://interfaz/narrativa/primera_vision.tscn")
	Sonido.silencio=true;guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://vision_prueba.json";borrar_archivos();guardado.reiniciar_progreso()
	verificar(NOMBRE.normalizar("  Émil   de Junco  ")=="Émil de Junco" and NOMBRE.es_valido("Émil de Junco"),"nombre con acentos y espacios normalizado")
	verificar(NOMBRE.es_valido("D'Álbor") and NOMBRE.es_valido("Ana-Luz"),"apóstrofes y guiones válidos")
	verificar(not NOMBRE.es_valido("") and not NOMBRE.es_valido("   ") and not NOMBRE.es_valido("<b>Nombre</b>") and not NOMBRE.es_valido("A".repeat(25)),"rechaza vacíos, marcas y longitud excesiva")
	var vision:=nueva_vision()
	verificar(vision.fase==&"silencio" and vision.fondo.modulate.a==0,"la visión comienza en negro")
	verificar(not vision.fondo.titulo.visible and not vision.omitir.visible,"sin título ni omisión antes de elegir nombre")
	vision._iniciar_cierre();verificar(vision.fase==&"silencio","omitir no permite perder la elección del nombre")
	vision.avanzar_tiempo(vision.ajustes.silencio_inicial);verificar(vision.fase==&"revelacion","el silencio precede a la revelación")
	vision.avanzar_tiempo(vision.ajustes.revelacion*.5);verificar(vision.fondo.modulate.a>0 and vision.fondo.modulate.a<1,"la cueva se revela gradualmente")
	vision.avanzar_tiempo(vision.ajustes.revelacion*.5)
	verificar(vision.interlocutor.text=="La Voz" and vision.palabras.text=="Escucha.","primer llamado aprobado")
	vision._avanzar();verificar(vision._indice==0,"pulsación repetida no salta la primera frase")
	vision.avanzar_tiempo(vision.ajustes.pausa_de_lectura)
	verificar(vision.avanzar.has_focus(),"Continuar conserva el foco para teclado")
	var tecla:=InputEventAction.new();tecla.action=&"ui_accept";tecla.pressed=true;root.push_input(tecla)
	var soltar:=InputEventAction.new();soltar.action=&"ui_accept";soltar.pressed=false;root.push_input(soltar)
	await cuadros(2)
	verificar(vision._indice==1,"teclado avanza exactamente una intervención")
	for i in 2:
		vision.avanzar_tiempo(vision.ajustes.pausa_de_lectura);vision._avanzar()
	verificar(vision.fase==&"nombre" and vision.nombre.visible,"nombre después del intercambio inicial")
	vision.nombre.text="   ";vision._confirmar_nombre()
	verificar(vision.fase==&"nombre" and not guardado.hay_partida(),"vacío no avanza ni guarda")
	guardado.clase_inicial="Explorador";guardado.subclase_inicial="domador"
	var ruta_previa: String=guardado.ruta;guardado.ruta="user://no_existe/partida.json"
	vision.nombre.text="Émil";vision._confirmar_nombre()
	verificar(vision.fase==&"nombre" and guardado.nombre_protagonista=="" and vision.aviso.text.contains("No se pudo"),"fallo de escritura conserva el campo y permite reintentar")
	guardado.ruta=ruta_previa
	vision.nombre.text="  Émil   de Junco  ";vision._confirmar_nombre()
	verificar(vision.fase==&"respuesta" and guardado.nombre_protagonista=="Émil de Junco" and guardado.hay_partida(),"confirmar conserva el nombre antes de terminar la visión")
	verificar(vision.palabras.text=="Me llamo Émil de Junco." and vision.omitir.visible,"respuesta usa el nombre confirmado y habilita omitir lo restante")
	vision.nombre.text="Otro";vision._confirmar_nombre();verificar(guardado.nombre_protagonista=="Émil de Junco","confirmación duplicada no cambia la identidad")
	var punto:=JSON.parse_string(FileAccess.get_file_as_string(guardado.ruta)) as Dictionary
	verificar(punto.inicio.clase=="Explorador" and punto.inicio.subclase=="domador" and not punto.inicio.vision_completada,"checkpoint conserva clase, estilo y visión pendiente")
	vision._terminar(true);verificar(salidas==0,"no entra a la aventura antes de cerrar la visión")
	vision.avanzar_tiempo(vision.ajustes.pausa_de_lectura);vision._avanzar()
	verificar(vision.fase==&"invitacion" and vision.palabras.text=="Hay algo que debes ver.","invitación sin revelaciones anticipadas")
	vision.avanzar_tiempo(vision.ajustes.pausa_de_lectura);vision._avanzar();vision.avanzar_tiempo(vision.ajustes.fundido_final*.5)
	verificar(vision.fase==&"cierre" and not guardado.primera_vision_completada and vision.fondo.modulate.a>0,"cierre gradual sin marcarlo terminado prematuramente")
	guardado.ruta="user://no_existe/partida.json"
	vision.avanzar_tiempo(vision.ajustes.fundido_final*.5)
	verificar(vision.fase==&"reintentar_cierre" and not guardado.primera_vision_completada,"fallo al cerrar conserva el punto pendiente y permite reintentar")
	guardado.ruta=ruta_previa;vision.avanzar_tiempo(vision.ajustes.pausa_de_lectura);vision._avanzar()
	verificar(vision.fase==&"final" and guardado.primera_vision_completada and not vision.fondo.visible,"cierre guardado y negro completo")
	verificar(vision.seguir.text=="Continuar a Kharzun" and vision._salida.visible,"nuevas partidas enlazan la visión con Kharzun")
	for medida: Vector2 in [Vector2(1280,720),Vector2(1920,1080),Vector2(640,480)]:
		vision.size=medida;vision._dimensionar();await cuadros(5)
		verificar(vision.seguir.get_global_rect().position.x>=0 and vision.seguir.get_global_rect().end.x<=medida.x,"salida dentro de pantalla: "+str(medida))
	vision._terminar(true);vision._terminar(true);verificar(salidas==1,"una única salida ante doble pulsación")
	vision.free()
	guardado.reiniciar_progreso();verificar(guardado.cargar() and guardado.nombre_protagonista=="Émil de Junco" and guardado.primera_vision_completada and guardado.clase_inicial=="Explorador" and guardado.subclase_inicial=="domador","recuperación del nombre y clase tras reiniciar memoria")
	var mundo:=Node.new();mundo.name="DestinoMinimo";mundo.scene_file_path="res://herramientas/destino_minimo.tscn";var jugador:=Node.new();jugador.name="Jugador";mundo.add_child(jugador);root.add_child(mundo);current_scene=mundo
	verificar(guardado.guardar(),"guardado habitual sigue funcionando después de la visión")
	verificar((JSON.parse_string(FileAccess.get_file_as_string(guardado.ruta)) as Dictionary).inicio.nombre=="Émil de Junco","guardado de mundo conserva la identidad")
	mundo.free();current_scene=null
	guardado.primera_vision_completada=false;guardado.guardar_inicio();guardado.reiniciar_progreso();verificar(guardado.cargar() and not guardado.primera_vision_completada,"un cierre pendiente se recupera como pendiente")
	vision=nueva_vision();verificar(vision.omitir.visible,"nombre confirmado permite omitir al retomar")
	llegar_al_nombre(vision);verificar(vision.fase==&"respuesta" and not vision._identidad.visible,"retomar no vuelve a pedir ni cambia el nombre")
	vision._iniciar_cierre();vision.avanzar_tiempo(vision.ajustes.fundido_final);vision.free()
	borrar_archivos();guardado.reiniciar_progreso()
	var menu:=await crear_menu();menu.escena_primera_vision=VISION
	menu.duracion_salida_menu=.01;menu.duracion_salida_entorno=.01;menu.pausa_en_negro=.01
	await menu._abrir_menu();menu._pedir_partida_nueva();elegir(menu._seleccion,1,1);await cuadros(8)
	menu._seleccion.aceptar.pressed.emit()
	for i in 90:
		if menu._vision!=null:break
		await create_timer(.01).timeout
	verificar(menu._vision!=null and current_scene==menu and menu._capa_negra.color.a==1,"Nueva partida abre la visión real después del fundido completo")
	vision=menu._vision;vision.set_process(false);vision.fondo.set_process(false);llegar_al_nombre(vision);vision.nombre.text="Luz";vision._confirmar_nombre();cerrar_vision(vision)
	verificar(guardado.clase_inicial=="Clérigo" and guardado.subclase_inicial=="asedio","la visión conserva la selección de clase")
	vision.seguir.pressed.emit();await scene_changed
	verificar(current_scene.name=="DestinoDeApertura" and guardado.nombre_protagonista=="Luz","paso a la aventura con identidad conservada")
	current_scene.free();current_scene=null
	guardado.automatico=true;menu=await crear_menu();menu.escena_primera_vision=VISION
	menu._cargar_partida();await scene_changed
	verificar(current_scene.name=="DestinoDeApertura","Continuar una visión terminada no la repite")
	current_scene.free();current_scene=null
	guardado.primera_vision_completada=false;guardado.guardar_inicio()
	menu=await crear_menu();menu.escena_primera_vision=VISION;menu.duracion_salida_menu=.01;menu.duracion_salida_entorno=.01;menu.pausa_en_negro=.01
	menu._cargar_partida()
	for i in 90:
		if menu._vision!=null:break
		await create_timer(.01).timeout
	verificar(menu._vision!=null and menu._vision.omitir.visible,"Continuar retoma una visión pendiente con nombre confirmado")
	menu._vision._terminar(false);await cuadros(8)
	verificar(not menu._cargando_mundo and menu._inicio.visible and not menu._continuar.disabled,"volver al menú permite continuar el punto guardado")
	menu.free();current_scene=null;borrar_archivos();guardado.reiniciar_progreso()
	var datos_antiguos:={"version":1,"fecha":"prueba","escenarios":{},"sistemas":{"encargos":{},"fauna_anomala":{}}}
	var archivo:=FileAccess.open(guardado.ruta,FileAccess.WRITE);archivo.store_string(JSON.stringify(datos_antiguos));archivo.close()
	verificar(guardado.cargar() and guardado.primera_vision_completada and guardado.nombre_protagonista=="","partida anterior sin identidad carga sin obligar a repetir la introducción")
	verificar(not guardado.origen_kharzun and guardado.escena_de_entrada().contains("salbruma"),"partida anterior conserva Salbruma y no recibe el origen retroactivamente")
	borrar_archivos();guardado.automatico=false
	print("PRIMERA_VISION_FINAL controles=",total," fallos=",fallos);quit(fallos)
