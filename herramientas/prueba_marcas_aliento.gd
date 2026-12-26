extends SceneTree
var total:=0
var fallos:=0
func _initialize() -> void:call_deferred("correr")
func verificar(ok:bool,texto:String) -> void:
	total+=1
	if not ok:fallos+=1
	print("ALIENTO ",texto," = ",ok)
func deformar(m:MeshInstance3D,a:Array,i:int,s:Skeleton3D) -> Vector3:
	var v:Vector3=a[Mesh.ARRAY_VERTEX][i];var resultado:=Vector3.ZERO
	var cantidad:int=a[Mesh.ARRAY_BONES].size()/a[Mesh.ARRAY_VERTEX].size()
	for j in cantidad:
		var k:int=i*cantidad+j;var w:float=a[Mesh.ARRAY_WEIGHTS][k]
		if w<=0:continue
		var enlace:int=a[Mesh.ARRAY_BONES][k]
		var nombre:StringName=m.skin.get_bind_name(enlace)
		var hueso:int=s.find_bone(nombre) if not nombre.is_empty() else m.skin.get_bind_bone(enlace)
		resultado+=(s.get_bone_global_pose(hueso)*m.skin.get_bind_pose(enlace)*v)*w
	return resultado
func correr() -> void:
	Sonido.silencio=true;root.get_node("Guardado").automatico=false
	var figura:Node3D=load("res://jugador/modelos/portavoz_meshy.tscn").instantiate();root.add_child(figura);figura.set_process(false)
	var cuerpo:MeshInstance3D=figura.find_child("KlaimyrMeshy",true,false)
	var marca:MeshInstance3D=figura.find_child("MarcaAliento",true,false)
	verificar(marca!=null,"marca en la figura real")
	if marca==null:quit(1);return
	var original:Array=cuerpo.mesh.surface_get_arrays(0)
	var estampado:Array=marca.mesh.surface_get_arrays(0)
	var fuentes:PackedInt32Array=marca.get_meta("vertices_fuente")
	verificar(fuentes.size()>10 and fuentes.size()<600,"superficie acotada al cuello y clavículas")
	verificar(marca.skin==cuerpo.skin and marca.get_node(marca.skeleton)==figura.esqueleto,"misma piel y rig original")
	var pesos_iguales:=true;var distancia_maxima:=0.0
	for i in fuentes.size():
		var indice:int=fuentes[i]
		for j in 4:
			if estampado[Mesh.ARRAY_BONES][i*4+j]!=original[Mesh.ARRAY_BONES][indice*4+j] or estampado[Mesh.ARRAY_WEIGHTS][i*4+j]!=original[Mesh.ARRAY_WEIGHTS][indice*4+j]:pesos_iguales=false
	verificar(pesos_iguales,"pesos de cada vértice idénticos a su piel, sin unión rígida")
	for clip:StringName in figura.animador.get_animation_list():
		var animacion:Animation=figura.animador.get_animation(clip)
		var maximo:=0.0
		for fraccion:float in [0.0,0.35,0.70,0.99]:
			figura.animador.play(clip);figura.animador.seek(animacion.length*fraccion,true)
			figura.esqueleto.force_update_all_bone_transforms()
			for i in fuentes.size():
				maximo=maxf(maximo,deformar(marca,estampado,i,figura.esqueleto).distance_to(deformar(cuerpo,original,fuentes[i],figura.esqueleto)))
		distancia_maxima=maxf(distancia_maxima,maximo)
		verificar(maximo<0.0015,"sin desprenderse de piel en "+String(clip))
	var copia:Node3D=figura.duplicate();root.add_child(copia);copia.set_process(false)
	verificar(copia.find_children("MarcaAliento","MeshInstance3D",true,false).size()==1,"arena/inventario reconstruyen una sola marca")
	var marca_copia:MeshInstance3D=copia.find_child("MarcaAliento",true,false)
	verificar(marca_copia.get_node(marca_copia.skeleton)==copia.esqueleto and copia.esqueleto!=figura.esqueleto,"copia vinculada a su propio esqueleto")
	var tecnica:Script=load("res://efectos/marcas/marca_aliento.gd")
	tecnica.establecer_resplandor(figura,1.6)
	verificar(is_equal_approx(float(marca.material_override.get_shader_parameter("resplandor")),1.6) and is_zero_approx(float(marca_copia.material_override.get_shader_parameter("resplandor"))),"luz local no contamina retrato o arena")
	tecnica.establecer_resplandor(figura,0.0)
	var rival:Node3D=load("res://mundo/kharzun/cueva/figura_provisional.gd").new();root.add_child(rival)
	var invertida:MeshInstance3D=rival.find_child("MarcaAliento",true,false)
	verificar(invertida!=null and bool(invertida.material_override.get_shader_parameter("invertida")),"Marcado usa inversión de 180 grados del mismo glifo")
	verificar(invertida.material_override.get_shader_parameter("lamina")==marca.material_override.get_shader_parameter("lamina"),"una única fuente aprobada para ambas marcas")
	var copia_rival:Node3D=rival.duplicate();root.add_child(copia_rival)
	verificar(copia_rival.find_children("MarcaAliento","MeshInstance3D",true,false).size()==1,"rival de arena conserva una sola piel y marca")
	var imagen:Image=load("res://efectos/marcas/aliento.tres").lamina.get_image()
	var fuente:Image=Image.load_from_file("res://arte_diseno/kharzun/marcas_v2/alternativas_umbral_vinculo_aliento.png")
	verificar(imagen.get_data()==fuente.get_data(),"conversión nativa conserva todos los píxeles aprobados")
	var llenos:=0;var vacios:=0
	for y in range(207,380):
		for x in range(1160,1435):
			var c:Color=imagen.get_pixel(x,y)
			if c.r>.54 and c.r-c.b>.16:llenos+=1
			if c.r<.38:vacios+=1
	verificar(llenos>4000 and vacios>20000,"máscara separa los tres trazos del fondo sin rectángulo")
	# El cuello visible está entre el peto y la barba; la tinta está en su plano frontal.
	var centro:Vector3=invertida.get_parent().position+invertida.position
	verificar(centro.y-0.0375>1.69 and centro.y+0.0375<1.78 and centro.z<-.15,"marca invertida libre de barba y peto")
	print("ALIENTO_MEDIDAS vertices=",fuentes.size()," distancia_maxima=",distancia_maxima," pixeles_glifo=",llenos)
	figura.queue_free();copia.queue_free();rival.queue_free();copia_rival.queue_free();await process_frame
	print("ALIENTO_FINAL controles=",total," fallos=",fallos);quit(1 if fallos>0 else 0)
