extends SceneTree
## Lector real y archivos reales, sin construir la capital ni cargar modelos 3D.
var controles:=0
var fallos:=0
var confirmaciones:=0
var salidas: Array[bool]=[]
var guardado: Node
var estado: Node

func _initialize() -> void:correr.call_deferred()
func cuadros(n:=3) -> void:
	for i in n:await process_frame
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("SEGUNDA_VISION: ",texto," = ",ok)
func confirmar() -> bool:
	confirmaciones+=1
	var antes: Dictionary=estado.a_diccionario()
	if not estado.aplicar("segunda_vision"):return false
	if guardado.guardar():return true
	estado.desde_diccionario(antes);return false
func crear() -> Control:
	var vision: Control=load("res://interfaz/narrativa/segunda_vision.gd").new()
	vision.confirmar_cierre=confirmar;vision.terminada.connect(func(ok: bool)->void:salidas.append(ok))
	root.add_child(vision);vision.set_process(false)
	return vision
func area(poligono: PackedVector2Array) -> float:
	var suma:=0.0
	for i in poligono.size():suma+=poligono[i].cross(poligono[(i+1)%poligono.size()])
	return absf(suma)*.5
func poligono(panel: Dictionary) -> PackedVector2Array:
	var puntos:=PackedVector2Array()
	for p: Array in panel.poligono:puntos.append(Vector2(p[0],p[1]))
	return puntos
func siguiente(vision: Control) -> void:
	vision.avanzar_tiempo(2);vision._avanzar()
func correr() -> void:
	Engine.max_fps=60;Sonido.silencio=true
	guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://segunda_vision.json"
	guardado.reiniciar_progreso();guardado.nombre_protagonista="Émil de Kharzun";guardado.primera_vision_completada=true;guardado.origen_kharzun=true
	var alojamiento:=Node3D.new();alojamiento.name="Alojamiento";alojamiento.scene_file_path="res://mundo/kharzun/kharzun.tscn"
	root.add_child(alojamiento);current_scene=alojamiento
	var actor:=Node3D.new();actor.name="Jugador";alojamiento.add_child(actor)
	estado=load("res://mundo/kharzun/estado_bloque.gd").new();estado.name="ProgresoDelOrigen";alojamiento.add_child(estado)
	for accion: String in ["encargo_forja","duelo_0","duelo_1","forjar","coliseo"]:estado.aplicar(accion)
	verificar(estado.origen.paso=="segunda_vision" and guardado.guardar(),"checkpoint real antes de la segunda visión")
	var posicion:=alojamiento.position;var archivo_antes:=FileAccess.get_file_as_string(guardado.ruta)
	var v:=crear();var pagina: Control=v.pagina
	verificar(v.fase=="silencio" and pagina.mostradas==0 and pagina.opacidad_borde()==0,"negro inicial sin paneles ni entramado")
	v.avanzar_tiempo(.99);v._avanzar();verificar(pagina.mostradas==0,"no se adelanta el segundo inicial")
	v.avanzar_tiempo(.01);verificar(pagina.mostradas==1 and pagina._progresos[0]==0,"el primer panel empieza al segundo exacto")
	v.avanzar_tiempo(.2);verificar(pagina._progresos[0]>0 and pagina._progresos[0]<1,"primera aparición gradual")
	v._avanzar();verificar(pagina.mostradas==1,"doble pulsación temprana bloqueada")
	v.avanzar_tiempo(100);verificar(pagina.mostradas==1 and confirmaciones==0,"esperar no revela el resto ni completa la visión")
	var datos: Dictionary=pagina.datos
	var paneles: int=datos.paneles.size()
	verificar(paneles==7 and datos.dialogos.size()==3,"siete imágenes y los tres parlamentos aprobados")
	var textos: Array[String]=["Émil de Kharzun.","¿Quién es?","No temas. Yo estaré contigo."]
	var nombres: Array[String]=["Voz en la cueva","Émil de Kharzun","Voz en la cueva"]
	for i in 3:
		var columna: VBoxContainer=pagina._dialogos[i].caja.get_child(0)
		verificar(columna.get_child(0).text==nombres[i] and columna.get_child(1).text==textos[i],"texto e identidad del parlamento "+str(i+1))
	verificar(datos.dialogos[0].panel==1 and datos.dialogos[1].panel==4 and datos.dialogos[2].panel==5,"llamado, pregunta y promesa en sus paneles")
	verificar(datos.paneles[0].imagen==datos.paneles[6].imagen and datos.paneles[0].foco==datos.paneles[6].foco,"misma fuente y cámara del coliseo al volver")
	verificar(datos.paneles[2].imagen.ends_with("presencia_ojos_rojos.png") and datos.paneles[3].imagen.ends_with("salvacion_del_portavoz.png") and datos.paneles[4].imagen.ends_with("rostro_inquieto.png"),"a la mirada le sigue la salvación y después la reacción")
	verificar(datos.paneles[3].conservar_altura,"la figura suspendida se conserva entera al ampliar la pantalla")
	verificar(float(datos.paneles[5].luminosidad)>float(datos.paneles[1].luminosidad),"la promesa revela más la cueva que el llamado")
	verificar(datos.paneles[5].marco[2]>datos.paneles[6].marco[2],"la promesa ocupa dos tercios del cierre")
	var total:=0.0
	for i in paneles:
		var poli:=poligono(datos.paneles[i]);total+=area(poli)
		verificar(pagina._texturas[i]!=null,"imagen disponible sin importación global "+str(i+1))
		for j in range(i+1,paneles):
			var superpuesta:=0.0
			for interseccion: PackedVector2Array in Geometry2D.intersect_polygons(poli,poligono(datos.paneles[j])):superpuesta+=area(interseccion)
			verificar(superpuesta<.1,"paneles contiguos sin superposición "+str(i+1)+"/"+str(j+1))
	verificar(is_equal_approx(total,1600.0*1400.0),"la página queda cubierta sin huecos")
	v.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	pagina.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	for medida: Vector2 in [Vector2(800,600),Vector2(1280,720),Vector2(1920,1080)]:
		v.size=medida;pagina.size=medida;pagina._dimensionar()
		for fila: Dictionary in pagina._dialogos:fila.caja.show()
		await cuadros()
		for fila: Dictionary in pagina._dialogos:
			var caja: Panel=fila.caja;var contenido: VBoxContainer=caja.get_child(0)
			var dentro:=true;var poli:=poligono(datos.paneles[int(fila.panel)])
			for esquina: Vector2 in [caja.position,caja.position+Vector2(caja.size.x,0),caja.position+caja.size,caja.position+Vector2(0,caja.size.y)]:
				dentro=dentro and Geometry2D.is_point_in_polygon(Vector2(esquina.x/medida.x*1600,esquina.y/medida.y*1400),poli)
			verificar(dentro and contenido.get_combined_minimum_size().y<=caja.size.y-11,"texto interior sin recorte "+str(fila.panel)+" "+str(medida))
	pagina.actualizar_ui()
	# Clic y teclado reales sobre el botón transparente del lector.
	var clic:=InputEventMouseButton.new();clic.button_index=MOUSE_BUTTON_LEFT;clic.position=pagina.size*.5;clic.pressed=true;root.push_input(clic,true)
	clic=InputEventMouseButton.new();clic.button_index=MOUSE_BUTTON_LEFT;clic.position=pagina.size*.5;root.push_input(clic,true);await cuadros()
	verificar(pagina.mostradas==2,"clic revela el llamado sin borrar el coliseo")
	v.avanzar_tiempo(2);pagina.avanzar.grab_focus()
	var tecla:=InputEventAction.new();tecla.action=&"ui_accept";tecla.pressed=true;root.push_input(tecla)
	tecla=InputEventAction.new();tecla.action=&"ui_accept";root.push_input(tecla);await cuadros()
	verificar(pagina.mostradas==3,"Enter revela la presencia")
	v.avanzar_tiempo(.8);verificar(pagina._progresos[2]<1 and pagina.avanzar.disabled,"aparición de los ojos más lenta y sin salto por pulsaciones")
	v._avanzar();verificar(pagina.mostradas==3,"la reacción espera a terminar la presencia")
	for i in range(3,paneles):
		siguiente(v);verificar(pagina.opacidad_borde()==0,"sin entramado antes de acabar el panel "+str(pagina.mostradas))
	verificar(pagina.mostradas==paneles and v.fase=="lectura","la página completa espera una última interacción")
	v.avanzar_tiempo(2);v.avanzar_tiempo(.5)
	verificar(pagina.todas_aparecieron() and pagina.opacidad_borde()>0,"entramado posterior a las siete apariciones")
	verificar(FileAccess.get_file_as_string(guardado.ruta)==archivo_antes and estado.origen.paso=="segunda_vision","leer la página no adelanta el progreso guardado")
	v._avanzar();verificar(v.fase=="cierre" and confirmaciones==0,"la última interacción inicia el cierre, no guarda antes")
	v.avanzar_tiempo(v.duracion_cierre*.1)
	verificar(pagina.opacidad_dialogos>0 and pagina.opacidad_dialogos<1 and pagina.expansion==0,"las cartelas se retiran antes de ampliar el coliseo")
	v.avanzar_tiempo(v.duracion_cierre*.2);verificar(pagina.expansion>0 and not v._terminada,"regreso gradual al coliseo")
	verificar(pagina.opacidad_dialogos==0 and pagina._dialogos.all(func(fila: Dictionary)->bool:return fila.caja.modulate.a==0),"sin palabras anteriores superpuestas al regreso")
	var ruta: String=guardado.ruta;guardado.ruta="user://ausente/partida.json"
	v.avanzar_tiempo(v.duracion_cierre)
	verificar(v.fase=="error" and not v._terminada and estado.origen.paso=="segunda_vision" and salidas.is_empty(),"fallo de escritura conserva la visión pendiente")
	verificar(pagina.opacidad_dialogos==1 and pagina.expansion==0,"reintentar restaura las cartelas de la página completa")
	guardado.ruta=ruta;siguiente(v)
	verificar(v._terminada and salidas==[true] and estado.origen.paso=="mision_antico","reintentar confirma y devuelve el control una sola vez")
	var leidos: Dictionary=guardado._leer(guardado.ruta)
	var recuperado:=preload("res://mundo/kharzun/progreso_del_origen.gd").new()
	verificar(recuperado.desde_diccionario(leidos.get("escenarios",{}).get(alojamiento.scene_file_path,{}).get("ProgresoDelOrigen",{})) and recuperado.paso=="mision_antico","archivo real conserva el cierre al restaurar el origen")
	var numero:=confirmaciones;v._avanzar();v.avanzar_tiempo(20)
	verificar(confirmaciones==numero and salidas.size()==1 and alojamiento.position==posicion,"sin doble confirmación, traslado o recompensa extra")
	v.free()
	var cancelada:=crear();var cancelar:=InputEventAction.new();cancelar.action=&"ui_cancel";cancelar.pressed=true
	cancelada._unhandled_input(cancelar);cancelada.avanzar_tiempo(100)
	verificar(salidas==[true,false] and confirmaciones==numero,"cancelar conserva la salida anterior sin confirmar otra fase")
	cancelada.free();current_scene=null;alojamiento.free();await cuadros(8)
	print("SEGUNDA_VISION_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
