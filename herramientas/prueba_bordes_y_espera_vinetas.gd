extends SceneTree
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func cuadros(n:=3) -> void:
	for i in n:await process_frame
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("BORDES_VINETAS: ",texto," = ",ok)
func correr() -> void:
	var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.reiniciar_progreso();guardado.nombre_protagonista="Émil";Sonido.silencio=true
	var vision: Control=load("res://interfaz/narrativa/primera_vision.tscn").instantiate();root.add_child(vision);vision.set_process(false);vision.fondo.set_process(false)
	verificar(is_equal_approx(vision.ajustes.silencio_inicial,1.0),"espera inicial configurada en un segundo")
	verificar(vision.pagina.mostradas==0 and vision.pagina.opacidad_borde()==0,"pantalla inicial sin viñetas ni divisiones")
	vision.avanzar_tiempo(.99);vision._avanzar()
	verificar(vision.fase==&"silencio" and vision.pagina.mostradas==0,"no aparece ni se adelanta antes del segundo")
	vision.avanzar_tiempo(.01)
	verificar(vision.fase==&"dialogo" and vision.pagina.mostradas==1,"primera viñeta inicia al cumplir un segundo")
	verificar(vision.pagina._dialogos[0].caja.get_child(0).get_child(0).text=="Voz en la cueva","primer llamado identificado como Voz en la cueva")
	vision.avanzar_tiempo(.3)
	verificar(vision.pagina._progresos[0]>0 and vision.pagina._progresos[0]<1,"la espera no elimina la aparición gradual")
	vision._terminar(false);vision.free()
	var pagina: Control=load("res://interfaz/narrativa/pagina_de_vinetas.gd").new();root.add_child(pagina);pagina.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);pagina.size=Vector2(1280,720)
	for tipo: String in ["primera","despertar","segunda"]:
		pagina.cargar_pagina(tipo)
		verificar(pagina.opacidad_borde()==0 and not pagina.todas_aparecieron(),"página sin revelar no anticipa bordes: "+tipo)
		for i in pagina.datos.paneles.size():
			var duracion: float=pagina.datos.paneles[i].get("duracion_aparicion",pagina.duracion_aparicion)
			pagina.revelar(i);pagina.avanzar_tiempo(duracion*.5)
			verificar(pagina.opacidad_borde()==0,"sin bordes con panel parcial: "+tipo+"/"+str(i+1))
			pagina.avanzar_tiempo(duracion*.5)
			verificar(pagina.opacidad_borde()==0,"terminar un panel no adelanta la trama: "+tipo+"/"+str(i+1))
			if i==0:
				pagina.avanzar_tiempo(20)
				verificar(pagina.mostradas==1 and pagina.opacidad_borde()==0,"esperar no revela paneles ni bordes faltantes: "+tipo)
		verificar(pagina.todas_aparecieron(),"todos los paneles terminaron su aparición: "+tipo)
		var malla: ArrayMesh=pagina._malla_borde
		pagina.avanzar_tiempo(pagina.duracion_entrada_borde*.5)
		verificar(pagina.opacidad_borde()>0 and pagina.opacidad_borde()<1,"entrada suave posterior a completar la página: "+tipo)
		pagina.avanzar_tiempo(pagina.duracion_entrada_borde*.5)
		verificar(is_equal_approx(pagina.opacidad_borde(),1.0),"entramado completo al terminar su fundido: "+tipo)
		verificar(pagina._malla_borde==malla and malla.get_surface_count()==1,"geometría reutilizada en una superficie: "+tipo)
		var arrays:=malla.surface_get_arrays(0);var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var finitos:=vertices.size()>0 and vertices.size()<20000 and vertices.size()%3==0
		for vertice: Vector3 in vertices:finitos=finitos and vertice.is_finite()
		verificar(finitos,"entramado válido y acotado: "+tipo)
		pagina.expansion=.1
		verificar(pagina.opacidad_borde()==0,"el borde desaparece al expandir el cierre: "+tipo)
		pagina.expansion=0
		for tamano: Vector2 in [Vector2(1920,1080),Vector2(800,600)]:
			pagina.size=tamano;pagina._dimensionar()
			verificar(pagina._malla_borde!=null and is_equal_approx(pagina.opacidad_borde(),1.0),"redimensionar conserva el estado completo: "+tipo+" "+str(tamano))
	pagina.cargar_pagina("primera")
	verificar(pagina.opacidad_borde()==0 and pagina.mostradas==0,"cambiar de página borra la trama anterior")
	pagina.free();await cuadros(8)
	print("BORDES_VINETAS_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
