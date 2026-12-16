extends SceneTree
## Compara las calles y colisiones preparadas contra sus fuentes, sin construir la aventura.
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles+=1
	if not valor:fallos+=1
	print("GEOMETRIA_PREPARADA ",texto," = ",valor)
func correr() -> void:
	root.get_node("Guardado").automatico=false
	var catalogo: Resource=load("res://mundo/preparados/colisiones_riscabruna.res")
	var datos: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://mundo/riscabruna_ciudad/distribucion.json"))
	var caras:=0
	for id: String in ["A","B"]:
		var distrito: Node3D=load("res://mundo/riscabruna_ciudad/distrito_urbano.gd").new()
		distrito.identificador=id
		distrito.datos=datos
		distrito.recinto=Rect2(6,-54,130,115) if id=="A" else Rect2(-136,-64,130,108)
		distrito._generar_calzada()
		verificar(distrito.puntos_calzada.to_byte_array()==catalogo.calzada_para(id,datos).to_byte_array(),"calzada "+id+" idéntica al generador")
		distrito.free()
		var ruta:="res://mundo/riscabruna_ciudad/solares/"+("carga_y_oficios" if id=="A" else "canteros_y_anclajes")+".tscn"
		var solar: Node3D=load(ruta).instantiate()
		for edificio: Node3D in solar.get_children():
			var modelo: Node3D=load(edificio.ficha.modelo).instantiate()
			for visual: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
				if not str(visual.name).begins_with("OficioYPatio") and not str(visual.name).begins_with("Galeria"):continue
				var forma: ConcavePolygonShape3D=catalogo.para_edificio(edificio.ficha.modelo,str(edificio.ficha.id)+"/"+str(visual.name))
				verificar(forma!=null and forma.get_faces().to_byte_array()==visual.mesh.get_faces().to_byte_array(),"colisión idéntica: "+str(edificio.ficha.id)+"/"+str(visual.name))
				caras+=1
			modelo.free()
		solar.free()
	verificar(caras==37,"37 mallas de colisión comprobadas")
	verificar(catalogo.calzada_para("A",{}).is_empty(),"datos distintos rechazan la calzada preparada")
	var fuente: String=catalogo.fuentes.keys()[0]
	catalogo._validaciones.clear()
	catalogo.fuentes[fuente]="cambio_de_modelo_de_prueba"
	verificar(catalogo.para_edificio(fuente,catalogo.formas.keys()[0])==null,"modelo cambiado vuelve al cálculo original")
	print("GEOMETRIA_PREPARADA_FINAL ",fallos==0," controles=",controles)
	quit(fallos)
