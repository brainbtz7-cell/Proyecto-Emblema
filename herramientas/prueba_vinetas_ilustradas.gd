extends SceneTree
var controles:=0
var fallos:=0
var salidas:=0
var guardado: Node
func _initialize() -> void:correr.call_deferred()
func cuadros(n: int) -> void:
	for i in n:await process_frame
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("VINETAS: ",texto," = ",ok)
func siguiente(v: Control) -> void:v.avanzar_tiempo(2);v._avanzar()
func comprobar_textos(v: Control) -> void:
	for medida: Vector2 in [Vector2(1280,720),Vector2(1920,1080),Vector2(800,600)]:
		v.size=medida;v.pagina.size=medida;v.pagina._dimensionar();await cuadros(2)
		var dentro:=true
		for fila: Dictionary in v.pagina._dialogos:
			var pol:=PackedVector2Array()
			for p: Array in v.pagina.datos.paneles[int(fila.panel)].poligono:pol.append(Vector2(p[0],p[1]))
			for esquina: Vector2 in [fila.caja.position,fila.caja.position+Vector2(fila.caja.size.x,0),fila.caja.position+fila.caja.size,fila.caja.position+Vector2(0,fila.caja.size.y)]:
				dentro=dentro and Geometry2D.is_point_in_polygon(Vector2(esquina.x/medida.x*1600,esquina.y/medida.y*1400),pol)
		verificar(dentro,"textos interiores: "+v.pagina.tipo+" "+str(medida))
func correr() -> void:
	guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://vinetas_nombre.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Émil de Junco";Sonido.silencio=true
	var recurso:=load("res://interfaz/narrativa/primera_vision.tscn") as PackedScene
	verificar(recurso!=null,"primera visión disponible")
	if recurso==null:print("VINETAS_FINAL controles=",controles," fallos=1");quit(1);return
	var v: Control=recurso.instantiate();root.add_child(v);v.set_process(false);v.fondo.set_process(false);v.terminada.connect(func(_x: bool) -> void:salidas+=1)
	verificar(v.fase==&"silencio" and v.pagina.mostradas==0,"inicio en negro sin viñetas")
	verificar(v.pagina.datos.paneles.size()==6 and v.pagina.find_children("*","LineEdit").is_empty(),"seis paneles sin campo de nombre")
	v.avanzar_tiempo(v.ajustes.silencio_inicial)
	verificar(v.pagina.mostradas==1,"solo primera viñeta al comenzar")
	v._avanzar();verificar(v.pagina.mostradas==1,"pulsación temprana bloqueada")
	v.avanzar_tiempo(.3);verificar(v.pagina._progresos[0]>0 and v.pagina._progresos[0]<1,"aparición gradual")
	v.avanzar_tiempo(2);verificar(v.avanzar.has_focus(),"foco de teclado tras la aparición")
	var tecla:=InputEventAction.new();tecla.action=&"ui_accept";tecla.pressed=true;root.push_input(tecla);tecla=InputEventAction.new();tecla.action=&"ui_accept";root.push_input(tecla);await cuadros(2)
	verificar(v.pagina.mostradas==2 and v.pagina._progresos[0]==1,"Enter revela la segunda sin borrar la primera")
	v.avanzar_tiempo(2)
	var clic:=InputEventMouseButton.new();clic.button_index=MOUSE_BUTTON_LEFT;clic.position=v.pagina.size*.5;clic.pressed=true;root.push_input(clic,true);clic=InputEventMouseButton.new();clic.button_index=MOUSE_BUTTON_LEFT;clic.position=v.pagina.size*.5;root.push_input(clic,true);await cuadros(2)
	verificar(v.pagina.mostradas==3,"clic revela la tercera")
	v.avanzar_tiempo(100);verificar(v.pagina.mostradas==3,"esperar no avanza solo")
	for i in 3:siguiente(v)
	verificar(v.pagina.mostradas==6 and v.fase==&"dialogo","primera página completa espera al jugador")
	var esperados: Array[String]=["Émil de Junco.","¿Eh?","Émil de Junco.","¿Quién anda ahí?","Émil de Junco.","¿Qué quieres de mí?"]
	for i in 6:
		verificar(v.pagina._dialogos[i].caja.get_child(0).get_child(1).text==esperados[i],"texto personalizado y orden de lectura "+str(i+1))
		var p: Dictionary=v.pagina.datos.paneles[i];verificar(is_equal_approx(float(p.poligono[0][0]),(i%2)*800.0) and is_equal_approx(float(p.poligono[0][1]),floori(i/2.0)*1400.0/3),"dos columnas por fila "+str(i+1))
	var anterior_luz:=0.0
	for i in [0,2,4]:
		var panel: Dictionary=v.pagina.datos.paneles[i]
		verificar(panel.imagen==v.pagina.datos.paneles[0].imagen and panel.foco==v.pagina.datos.paneles[0].foco and panel.marco[2]==v.pagina.datos.paneles[0].marco[2] and panel.marco[3]==v.pagina.datos.paneles[0].marco[3],"mismo encuadre de cueva en llamado "+str(i+1))
		verificar(float(panel.luminosidad)>anterior_luz,"cueva progresivamente más visible "+str(i+1));anterior_luz=float(panel.luminosidad)
	for i in [1,3,5]:
		var estilo: StyleBoxFlat=v.pagina._dialogos[i].caja.get_theme_stylebox("panel")
		verificar(v.pagina._texturas[i]==null and estilo.bg_color==Color.BLACK and estilo.border_color==Color.BLACK,"respuesta del protagonista sobre negro puro "+str(i+1))
	await comprobar_textos(v)
	siguiente(v);verificar(v.fase==&"cambio_pagina" and v.pagina.tipo=="primera","el cambio de página requiere interacción")
	v.avanzar_tiempo(v.ajustes.cambio_de_pagina*.5);verificar(v.pagina.modulate.a>0 and v.pagina.modulate.a<1,"página anterior desaparece gradualmente")
	v.avanzar_tiempo(v.ajustes.cambio_de_pagina);verificar(v.pagina.tipo=="despertar" and v.pagina.mostradas==1,"segunda página comienza solo con viñeta siete")
	verificar(v.pagina._dialogos[0].caja.get_child(0).get_child(1).text=="Hay algo que debes ver." and v.pagina._dialogos[1].caja.get_child(0).get_child(1).text=="¡Despierta!","invitación y despertar en el orden indicado")
	for i in 4:siguiente(v)
	verificar(v.pagina.datos.paneles[2].imagen.ends_with("rostro_cerrado.png") and v.pagina.datos.paneles[3].imagen.ends_with("coliseo_general.png") and v.pagina.datos.paneles[4].imagen.ends_with("presencia_ojos_rojos.png"),"viñetas nueve, diez y once: ojos cerrados, coliseo y mirada")
	await comprobar_textos(v)
	v.avanzar_tiempo(100);verificar(v.fase==&"dialogo","la mirada permanece hasta la última interacción")
	v._avanzar();v.avanzar_tiempo(v.ajustes.fundido_final*.3);verificar(v.pagina.expansion>0 and not guardado.primera_vision_completada,"la mirada se amplía antes del fundido")
	var ruta: String=guardado.ruta;guardado.ruta="user://carpeta_ausente/partida.json";v.avanzar_tiempo(v.ajustes.fundido_final);verificar(v.fase==&"reintentar_cierre" and not guardado.primera_vision_completada,"fallo al guardar conserva el sueño pendiente")
	guardado.ruta=ruta;siguiente(v);verificar(salidas==1 and guardado.primera_vision_completada,"cierre confirmado continúa automáticamente")
	v._terminar(true);verificar(salidas==1,"salida única")
	v.free();guardado.reiniciar_progreso();verificar(guardado.cargar() and guardado.nombre_protagonista=="Émil de Junco" and guardado.primera_vision_completada,"nombre y cierre persistentes")
	var segunda:=load("res://interfaz/narrativa/segunda_vision.gd").new() as Control
	segunda.confirmar_cierre=func() -> bool:return true
	root.add_child(segunda);segunda.set_process(false)
	verificar(segunda.pagina.tipo=="segunda" and segunda.pagina.datos.paneles.size()==7,"visión posterior al coliseo conservada aparte")
	segunda.avanzar_tiempo(segunda.silencio_inicial)
	for i in segunda.pagina.datos.paneles.size():segunda.avanzar_tiempo(2);segunda._avanzar()
	segunda.avanzar_tiempo(segunda.duracion_cierre);verificar(segunda._terminada,"segunda visión conserva su confirmación")
	segunda.free();print("VINETAS_FINAL controles=",controles," fallos=",fallos);quit(fallos)
