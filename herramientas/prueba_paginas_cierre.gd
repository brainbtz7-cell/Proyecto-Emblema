extends SceneTree
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("PAGINAS_CIERRE: ",texto," = ",ok)
func correr() -> void:
	root.get_node("Guardado").automatico=false;root.get_node("Guardado").nombre_protagonista="Emilio";Sonido.silencio=true
	var catalogo: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://mundo/kharzun/cierre/paginas.json"))
	verificar(catalogo.denuncia.bordes!=catalogo.huida.bordes,"disposiciones distintas para denuncia y huida")
	for tipo: String in ["denuncia","huida"]:
		var pagina: Control=load("res://interfaz/narrativa/pagina_de_vinetas.gd").new();pagina.tipo=tipo;pagina.archivo_paginas="res://mundo/kharzun/cierre/paginas.json";root.add_child(pagina)
		var suma:=0.0;var poligonos: Array[PackedVector2Array]=[]
		for i in 4:
			var p: Dictionary=pagina.datos.paneles[i];var pol:=PackedVector2Array()
			for v: Array in p.poligono:pol.append(Vector2(v[0],v[1]))
			var caja:=Rect2(p.marco[0],p.marco[1],p.marco[2],p.marco[3]);suma+=caja.get_area();poligonos.append(pol)
			var texto: Array=pagina.datos.dialogos[i].rect;var interior:=Rect2(texto[0],texto[1],texto[2],texto[3]);verificar(caja.encloses(interior),tipo+" texto dentro del panel "+str(i+1))
			verificar(pagina._texturas[i]!=null and pagina._texturas[i].get_width()>1000,tipo+" ilustración original cargada "+str(i+1))
			var uv: Array=p.region_uv;verificar(uv[0]>=0 and uv[1]>=0 and uv[0]+uv[2]<=1 and uv[1]+uv[3]<=1,tipo+" recorte UV válido "+str(i+1))
		verificar(is_equal_approx(suma,1600.0*1400),tipo+" cubre toda la página")
		for i in 4:
			for j in range(i+1,4):verificar(Geometry2D.intersect_polygons(poligonos[i],poligonos[j]).is_empty(),tipo+" paneles no se atraviesan "+str(i)+"/"+str(j))
		for i in 4:pagina.revelar(i);pagina.avanzar_tiempo(1)
		pagina.avanzar_tiempo(1)
		for medida: Vector2 in [Vector2(1280,720),Vector2(1920,1080),Vector2(640,480)]:
			pagina.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT);pagina.size=medida;pagina._dimensionar()
			for n in 5:await process_frame
			for i in 4:
				var caja: Control=pagina._dialogos[i].caja;var columna: VBoxContainer=caja.get_child(0)
				verificar(columna.get_combined_minimum_size().y<=caja.size.y-10,tipo+" texto legible sin recorte "+str(medida)+" panel "+str(i+1))
		pagina.queue_free();await process_frame
	print("PAGINAS_CIERRE_FINAL controles=",controles," fallos=",fallos);quit(fallos)
