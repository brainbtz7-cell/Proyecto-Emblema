extends SceneTree
## Recursos reales: piel, clips, apoyos y copia de combate, sin construir la capital.
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("PERSONAJES_KHARZUN: ",texto," = ",ok)
func cuadros(n:=3) -> void:
	for i in n:await process_frame
func indice_hueso(s: Skeleton3D,piel: Skin,enlace: int) -> int:
	var n:=piel.get_bind_bone(enlace)
	return n if n>=0 else s.find_bone(piel.get_bind_name(enlace))
func muestras_pies(modelo: Node3D) -> Array[Dictionary]:
	var resultado: Array[Dictionary]=[]
	var esqueleto: Skeleton3D=modelo.esqueleto
	for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if malla.skin==null:continue
		var datos: Array=malla.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array=datos[Mesh.ARRAY_VERTEX]
		var huesos: PackedInt32Array=datos[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array=datos[Mesh.ARRAY_WEIGHTS]
		var cantidad: int=huesos.size()/vertices.size()
		verificar(cantidad==8,"ocho influencias de piel conservadas")
		var elegidos: Array[int]=[]
		var normalizados:=true
		for i in vertices.size():
			var suma:=0.0;var pie:=0.0
			for j in cantidad:
				var w: float=pesos[i*cantidad+j];suma+=w
				if w<.00001:continue
				var n:=indice_hueso(esqueleto,malla.skin,huesos[i*cantidad+j])
				if n<0:normalizados=false;continue
				var nombre:=esqueleto.get_bone_name(n)
				if nombre.begins_with("Pie") or nombre.begins_with("DedosPie") or nombre.begins_with("PuntaPie"):pie+=w
			normalizados=normalizados and absf(suma-1)<.001 and vertices[i].is_finite()
			if pie>.4:elegidos.append(i)
		verificar(normalizados,"pesos normalizados y enlaces válidos sin vértices no finitos")
		var paso:=maxi(1,elegidos.size()/250)
		for k in range(0,elegidos.size(),paso):
			var i: int=elegidos[k];var enlaces: Array[Dictionary]=[]
			for j in cantidad:
				var w: float=pesos[i*cantidad+j]
				if w>.00001:
					var enlace: int=huesos[i*cantidad+j]
					enlaces.append({"hueso":indice_hueso(esqueleto,malla.skin,enlace),"inversa":malla.skin.get_bind_pose(enlace),"peso":w})
			resultado.append({"punto":vertices[i],"enlaces":enlaces})
	return resultado
func apoyo(s: Skeleton3D,muestras: Array[Dictionary]) -> float:
	var minimo:=INF
	for muestra: Dictionary in muestras:
		var p:=Vector3.ZERO
		for enlace: Dictionary in muestra.enlaces:p+=(s.get_bone_global_pose(enlace.hueso)*enlace.inversa*muestra.punto)*float(enlace.peso)
		minimo=minf(minimo,s.to_global(p).y)
	return minimo
func correr() -> void:
	Engine.max_fps=60;Sonido.silencio=true;root.get_node("Guardado").automatico=false
	var resultados: Array=[]
	for id: String in ["antico","marcado"]:
		var recurso:=load("res://personajes/modelos/kharzun_recibidos/"+id+".tscn") as PackedScene
		verificar(recurso!=null,"modelo disponible sin importación global: "+id)
		if recurso==null:continue
		var modelo: Node3D=recurso.instantiate();modelo.ajustar_relieve=false;root.add_child(modelo);modelo.set_process(false);modelo.set_physics_process(false)
		var s: Skeleton3D=modelo.esqueleto;var a: AnimationPlayer=modelo.animador
		verificar(s!=null and s.get_bone_count()==56,"esqueleto recibido conservado: "+id)
		verificar(a.has_animation("Reposo") and a.has_animation("Caminar") and a.has_animation("Correr"),"tres clips base: "+id)
		if id=="marcado":verificar(a.has_animation("Ataque") and a.has_animation("Conjurar"),"ataque y gesto mágico recibidos disponibles")
		var muestras:=muestras_pies(modelo);verificar(muestras.size()>100,"muestras de piel de ambos pies: "+id)
		for clip: StringName in a.get_animation_list():
			a.play(clip,0);a.advance(0)
			var bajos: Array[float]=[];var pelvis: Array[Vector2]=[];var finitos:=true
			for fraccion: float in [0.0,.2,.4,.6,.8,.98]:
				a.seek(a.get_animation(clip).length*fraccion,true);s.force_update_all_bone_transforms()
				bajos.append(apoyo(s,muestras));var p:=s.get_bone_global_pose(s.find_bone("Pelvis")).origin;pelvis.append(Vector2(p.x,p.z))
				for i in s.get_bone_count():
					var transformacion:=s.get_bone_global_pose(i)
					finitos=finitos and transformacion.origin.is_finite() and transformacion.basis.is_finite()
			var deriva:=0.0
			for p: Vector2 in pelvis:deriva=maxf(deriva,p.distance_to(pelvis[0]))
			verificar(bajos.min()>-.02 and bajos.max()<.35,"apoyo de pies sin atravesar el piso: "+id+"/"+str(clip))
			verificar(deriva<.005,"clip en sitio sin arrastrar el actor: "+id+"/"+str(clip))
			verificar(finitos,"articulaciones finitas durante todo el clip: "+id+"/"+str(clip))
			resultados.append({"modelo":id,"clip":clip,"apoyo_minimo":bajos.min(),"apoyo_maximo":bajos.max(),"deriva":deriva})
		modelo.restaurar_pose();modelo.set_process(false);modelo._process(0);s.force_update_all_bone_transforms()
		var hombro:=s.get_bone_global_pose(s.find_bone("ClaviculaDerecho")).origin
		var mano:=s.get_bone_global_pose(s.find_bone("ManoDerecho")).origin
		verificar(mano.y<hombro.y-.08,"reposo recibido con hombros y brazos bajos: "+id)
		var copia:=modelo.duplicate() as Node3D;root.add_child(copia);copia.set_process(false);copia.set_physics_process(false)
		verificar(copia.animador!=a and copia.esqueleto!=s and copia.animador.has_animation("Reposo"),"copia de arena independiente con animación: "+id)
		copia.free();modelo.free();await cuadros()
	var ruta:="res://arte_fuente/antico_marcado_recibidos/validacion_modelos.json"
	var archivo:=FileAccess.open(ruta,FileAccess.WRITE);archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"muestras":resultados},"\t"));archivo.close()
	await cuadros(8);print("PERSONAJES_KHARZUN_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
