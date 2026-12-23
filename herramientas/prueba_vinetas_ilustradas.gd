extends SceneTree
var controles:=0
var fallos:=0
var salidas:=0
var guardado: Node
func _initialize() -> void:correr.call_deferred()
func cuadros(n: int) -> void:
	for i in n:await physics_frame
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("VINETAS: ",texto," = ",ok)
func siguiente(vision: Control) -> void:vision.avanzar_tiempo(2.0);vision._avanzar()
func correr() -> void:
	guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://vinetas_prueba.json";guardado.reiniciar_progreso();Sonido.silencio=true
	var recurso:=load("res://interfaz/narrativa/primera_vision.tscn") as PackedScene
	verificar(recurso!=null,"primera visión disponible")
	if recurso==null:print("VINETAS_FINAL controles=",controles," fallos=",fallos);quit(1);return
	var v: Control=recurso.instantiate();root.add_child(v);v.set_process(false);v.fondo.set_process(false);v.terminada.connect(func(_x: bool) -> void:salidas+=1)
	if v.get("pagina")==null:print("VINETAS_FINAL controles=",controles," fallos=1");quit(1);return
	verificar(v.fase==&"silencio" and v.pagina.mostradas==0,"comienza en negro y sin viñetas")
	v.avanzar_tiempo(v.ajustes.silencio_inicial);v.avanzar_tiempo(v.ajustes.revelacion)
	verificar(v.pagina.mostradas==1,"se revela solo la primera")
	v._avanzar();verificar(v.pagina.mostradas==1,"protección ante pulsación repetida durante el fundido")
	v.avanzar_tiempo(.3);verificar(v.pagina._progresos[0]>0 and v.pagina._progresos[0]<1,"aparición progresiva real")
	v.avanzar_tiempo(2)
	verificar(v.avanzar.has_focus(),"foco de teclado disponible tras la aparición")
	var tecla:=InputEventAction.new();tecla.action=&"ui_accept";tecla.pressed=true;root.push_input(tecla);tecla=InputEventAction.new();tecla.action=&"ui_accept";root.push_input(tecla);await cuadros(2)
	verificar(v.pagina.mostradas==2 and v.pagina._progresos[0]==1,"Enter real revela la segunda y conserva la primera")
	v.avanzar_tiempo(2)
	var clic:=InputEventMouseButton.new();clic.button_index=MOUSE_BUTTON_LEFT;clic.position=v.pagina.size*.5;clic.pressed=true;root.push_input(clic,true);clic=InputEventMouseButton.new();clic.button_index=MOUSE_BUTTON_LEFT;clic.position=v.pagina.size*.5;root.push_input(clic,true);await cuadros(2)
	verificar(v.pagina.mostradas==3,"clic real revela la tercera")
	v.avanzar_tiempo(100);verificar(v.pagina.mostradas==3,"esperar no revela viñetas automáticamente")
	v._avanzar();verificar(v.fase==&"nombre" and v.pagina._campo.visible,"nombre dentro de la tercera")
	v.nombre.text="<mal>";v._confirmar_nombre();verificar(guardado.nombre_protagonista.is_empty() and v.fase==&"nombre","validación del nombre conservada")
	var ruta: String=guardado.ruta;guardado.ruta="user://carpeta_ausente/partida.json";v.nombre.text="Emi";v._confirmar_nombre();verificar(guardado.nombre_protagonista.is_empty() and v.fase==&"nombre","fallo de escritura no confirma nombre")
	guardado.ruta=ruta;v.nombre.text="  Émil de Junco  ";v._confirmar_nombre();verificar(guardado.nombre_protagonista=="Émil de Junco" and v.fase==&"respuesta","nombre normalizado y guardado una vez")
	v.nombre.text="Cambio";v._confirmar_nombre();verificar(guardado.nombre_protagonista=="Émil de Junco","doble confirmación no cambia identidad")
	siguiente(v);verificar(v.pagina.mostradas==4 and v.fase==&"invitacion","rostro de ojos cerrados con invitación")
	siguiente(v);verificar(v.pagina.mostradas==5 and v.fase==&"despertar","ojos abiertos completan la página")
	for medida: Vector2 in [Vector2(1280,720),Vector2(1920,1080),Vector2(800,600)]:
		v.size=medida;v.pagina.size=medida;v.pagina._dimensionar();await cuadros(3)
		var dentro:=true
		for fila: Dictionary in v.pagina._dialogos:
			for esquina: Vector2 in [fila.caja.position,fila.caja.position+Vector2(fila.caja.size.x,0),fila.caja.position+fila.caja.size,fila.caja.position+Vector2(0,fila.caja.size.y)]:
				var normal:=Vector2(esquina.x/medida.x*1600,esquina.y/medida.y*1400);var pol:=PackedVector2Array()
				for punto: Array in v.pagina.datos.paneles[int(fila.panel)].poligono:pol.append(Vector2(punto[0],punto[1]))
				var correcto:=Geometry2D.is_point_in_polygon(normal,pol)
				if not correcto:print("LIMITE_TEXTO panel=",fila.panel," rect=",fila.caja.get_rect()," esquina=",normal," medida=",medida," pagina=",v.pagina.size)
				dentro=dentro and correcto
		verificar(dentro,"textos interiores al redimensionar "+str(medida))
	siguiente(v);verificar(v.fase==&"cierre","página completa espera una última interacción")
	v.avanzar_tiempo(v.ajustes.fundido_final*.3);verificar(v.pagina.expansion>0 and not guardado.primera_vision_completada,"última viñeta se expande antes de cerrar")
	guardado.ruta="user://carpeta_ausente/partida.json";v.avanzar_tiempo(v.ajustes.fundido_final);verificar(v.fase==&"reintentar_cierre" and not guardado.primera_vision_completada,"cierre fallido deja la visión pendiente")
	guardado.ruta=ruta;siguiente(v);verificar(salidas==1 and guardado.primera_vision_completada,"cierre guardado continúa a la historia automáticamente")
	v._terminar(true);verificar(salidas==1,"señal única de salida")
	v.free();guardado.reiniciar_progreso();verificar(guardado.cargar() and guardado.nombre_protagonista=="Émil de Junco" and guardado.primera_vision_completada,"recupera identidad y cierre")
	var segunda:=load("res://interfaz/narrativa/segunda_vision.gd").new() as Control
	var confirmado:=false;segunda.confirmar_cierre=func() -> bool:return confirmado
	root.add_child(segunda);segunda.set_process(false)
	verificar(segunda.pagina.datos.paneles[0].poligono!=v_poligono_primero(),"segunda visión tiene disposición propia")
	segunda.avanzar_tiempo(2)
	verificar(segunda.pagina.avanzar.has_focus(),"segunda visión recupera el foco de teclado")
	tecla=InputEventAction.new();tecla.action=&"ui_accept";tecla.pressed=true;root.push_input(tecla);tecla=InputEventAction.new();tecla.action=&"ui_accept";root.push_input(tecla);await cuadros(2)
	verificar(segunda.pagina.mostradas==2,"segunda visión responde a Enter real")
	segunda._avanzar();verificar(segunda.pagina.mostradas==2,"segunda visión impide doble avance en el mismo cuadro")
	for i in 3:segunda.avanzar_tiempo(2);segunda._avanzar()
	verificar(segunda.pagina.mostradas==5,"segunda visión acumulativa completa")
	segunda.avanzar_tiempo(2);segunda._avanzar();segunda.avanzar_tiempo(segunda.duracion_cierre)
	verificar(segunda.fase=="error" and not segunda._terminada,"segunda visión requiere confirmación persistente")
	segunda.confirmar_cierre=func() -> bool:return true
	segunda.avanzar_tiempo(2);segunda._avanzar();verificar(segunda._terminada,"reintento de la segunda visión completa el cierre")
	segunda.free()
	print("VINETAS_FINAL controles=",controles," fallos=",fallos);quit(fallos)
func v_poligono_primero() -> Array:return JSON.parse_string(FileAccess.get_file_as_string("res://interfaz/narrativa/paginas_vinetas.json")).primera.paneles[0].poligono
