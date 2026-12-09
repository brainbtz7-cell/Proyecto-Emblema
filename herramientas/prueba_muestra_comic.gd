extends SceneTree
var total:=0
var fallos:=0
func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool,texto: String) -> void:
	total+=1
	if not valor:fallos+=1
	print("COMIC: ",texto," = ",valor)
func correr() -> void:
	var guardado:=root.get_node("Guardado")
	var ruta: String=guardado.ruta
	var automatico: bool=guardado.automatico
	var encargos: Dictionary=root.get_node("Encargos").a_diccionario().duplicate(true)
	var muestra: Node3D=load("res://herramientas/muestra_comic/muestra_comic.tscn").instantiate()
	root.add_child(muestra)
	await process_frame
	await process_frame
	verificar(not guardado.automatico and root.find_children("Jugador","",true,false).is_empty(),"muestra sin jugador de aventura ni guardado automático")
	verificar(muestra.portavoz.esqueleto!=null and muestra.pescador.esqueleto!=null,"modelos existentes conservan sus esqueletos")
	verificar(muestra.acabado.originales.size()>20 and muestra.acabado.materiales.size()>20,"personajes y entorno reciben acabado propio")
	var texturas:=0
	var pinturas:=0
	var contornos:=0
	for material: ShaderMaterial in muestra.acabado.materiales:
		if material.get_shader_parameter("usa_textura"):texturas+=1
		if material.get_shader_parameter("usa_vertices"):pinturas+=1
		if material.next_pass!=null:contornos+=1
	verificar(texturas>0 and pinturas>0,"conserva texturas y pintura por vértices")
	verificar(contornos>0,"tinta fina aplicada a superficies sólidas")
	var en_comic: Material=muestra.acabado.originales[0].pieza.get_active_material(0)
	muestra.cambiar_acabado(false)
	var restaurados:=true
	for registro: Dictionary in muestra.acabado.originales:
		restaurados=restaurados and registro.pieza.material_override==registro.override
		for i in registro.superficies.size():restaurados=restaurados and registro.pieza.get_surface_override_material(i)==registro.superficies[i]
	verificar(restaurados and not muestra.comic,"A/B restaura los materiales exactos sin modificar fuentes")
	muestra.cambiar_acabado(true)
	verificar(muestra.acabado.originales[0].pieza.get_active_material(0)==en_comic,"volver a cómic reutiliza la copia local")
	var anterior: Transform3D=muestra.camara.transform
	muestra.cambiar_vista(2)
	verificar(muestra.camara.transform!=anterior and muestra.vista==2,"vista de rostro y cámara de comparación configurables")
	verificar(root.get_node("Encargos").a_diccionario()==encargos,"abrir y comparar no altera misiones")
	muestra.queue_free()
	await process_frame
	verificar(guardado.ruta==ruta and guardado.automatico==automatico,"salida restaura configuración previa de guardado")
	print("COMIC_FINAL: ",total," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
