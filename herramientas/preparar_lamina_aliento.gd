extends SceneTree
func _initialize() -> void:
	var imagen:=Image.load_from_file("res://arte_diseno/kharzun/marcas_v2/alternativas_umbral_vinculo_aliento.png")
	if imagen==null:quit(1);return
	var textura:=ImageTexture.create_from_image(imagen)
	var error:=ResourceSaver.save(textura,"res://efectos/marcas/lamina_aprobada.res")
	if error!=OK:quit(1);return
	print("LAMINA_ALIENTO_PREPARADA");quit()
