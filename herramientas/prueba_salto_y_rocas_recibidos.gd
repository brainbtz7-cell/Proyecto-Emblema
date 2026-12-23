extends SceneTree
## Controlador real sobre suelo plano y escenas recibidas, sin construir Salbruma.
var controles:=0
var fallos:=0
var jugador: CharacterBody3D
var mundo: Node3D
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles+=1
	if not valor:fallos+=1
	print("SALTO_ROCAS: ",texto," = ",valor)
func cuadros(n:=6) -> void:
	for i in n:await physics_frame
func suelo() -> StaticBody3D:
	var piso:=StaticBody3D.new();piso.name="TerrenoDePrueba"
	var colision:=CollisionShape3D.new();var caja:=BoxShape3D.new();caja.size=Vector3(80,.2,80);colision.shape=caja;colision.position.y=-.1;piso.add_child(colision)
	return piso
func correr() -> void:
	Sonido.silencio=true;root.get_node("Guardado").automatico=false;root.get_node("Interfaz").establecer_en_menu_principal(false)
	mundo=Node3D.new();root.add_child(mundo);current_scene=mundo;mundo.add_child(suelo())
	jugador=load("res://jugador/jugador.tscn").instantiate();mundo.add_child(jugador);jugador.camara.set_process(false);jugador.teletransportar(Vector3(0,.1,0))
	await cuadros(40)
	var figura: Node3D=jugador.modelo
	verificar(jugador.is_on_floor(),"controlador real apoyado antes del salto")
	verificar(figura.animador.has_animation(figura.perfil.salto),"biblioteca adicional presente en el protagonista")
	verificar(figura.esqueleto.get_bone_count()==35 and figura._formas_manos.size()==2,"esqueleto, cola y ajustes de manos conservados")
	var clip: Animation=figura.animador.get_animation(figura.perfil.salto)
	verificar(clip.get_track_count()==105 and clip.length>1.8 and clip.length<2.0,"duración preservada y canales constantes completos")
	var indice: int=figura.esqueleto.find_bone("Pelvis");var padre: int=figura.esqueleto.get_bone_parent(indice)
	var conversion: Transform3D=figura.esqueleto.get_bone_global_rest(padre)
	var alto: float=figura.esqueleto.get_bone_global_rest(indice).origin.y
	var maximo:=-INF
	for pista in clip.get_track_count():
		if clip.track_get_type(pista)==Animation.TYPE_POSITION_3D and str(clip.track_get_path(pista)).ends_with(":Pelvis"):
			for llave in clip.track_get_key_count(pista):maximo=maxf(maximo,(conversion*(clip.track_get_key_value(pista,llave) as Vector3)).y)
	verificar(maximo<=alto+.001,"la raíz visual no suma otra parábola a la física")
	var curva_inicial: Animation=figura.perfil.biblioteca_salto.get_animation(figura.perfil.salto)
	verificar(curva_inicial!=clip,"cada figura usa su propia copia de la acción")
	var pierna: int=figura.esqueleto.find_bone("PiernaDerecho")
	var brazo: int=figura.esqueleto.find_bone("BrazoDerecho")
	var pierna_inicial: Quaternion=figura.esqueleto.get_bone_pose_rotation(pierna)
	var brazo_inicial: Quaternion=figura.esqueleto.get_bone_pose_rotation(brazo)
	var flexion_maxima:=0.0;var movimiento_brazo:=0.0
	Input.action_press("saltar")
	var cima:=0.0;var subiendo:=false;var cayendo:=false;var apoyo:=INF;var poses_finitas:=true
	for i in 110:
		await physics_frame
		cima=maxf(cima,jugador.global_position.y)
		if not jugador.is_on_floor():
			subiendo=subiendo or (jugador.velocity.y>1 and figura._salto_del_clip)
			cayendo=cayendo or (jugador.velocity.y< -1 and figura._salto_del_clip)
			flexion_maxima=maxf(flexion_maxima,pierna_inicial.angle_to(figura.esqueleto.get_bone_pose_rotation(pierna)))
			movimiento_brazo=maxf(movimiento_brazo,brazo_inicial.angle_to(figura.esqueleto.get_bone_pose_rotation(brazo)))
		else:
			for pie: String in ["PuntaPieDerecho","PuntaPieIzquierdo"]:
				apoyo=minf(apoyo,(figura.esqueleto.global_transform*figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone(pie)).origin).y)
		for hueso in figura.esqueleto.get_bone_count():poses_finitas=poses_finitas and figura.esqueleto.get_bone_pose_rotation(hueso).is_finite()
	Input.action_release("saltar")
	verificar(flexion_maxima>.35,"rodillas cambian su pose real durante el salto: "+str(flexion_maxima))
	verificar(movimiento_brazo>.15,"brazos participan del clip, sin quedar congelados: "+str(movimiento_brazo))
	verificar(subiendo and cayendo,"el clip acompaña subida y caída reales")
	verificar(cima>1.3 and cima<1.7,"altura física habitual sin duplicación: "+str(cima))
	verificar(apoyo>-.09 and apoyo<.12,"pies próximos al apoyo durante aterrizaje: "+str(apoyo))
	verificar(poses_finitas,"todas las articulaciones mantienen rotaciones válidas")
	verificar(jugador.is_on_floor() and not figura._salto_del_clip,"recuperación vuelve al reposo sin bloquear movimiento")
	verificar(not jugador.mostrar_arma_en_exploracion and figura._arma_actual()==null,"armas permanecen ocultas durante y después del salto")
	Input.action_press("mover_derecha");await cuadros(45);Input.action_release("mover_derecha");await cuadros(35)
	verificar(jugador.position.x>2 and figura._clip==figura.perfil.reposo,"caminar y detenerse siguen funcionando tras aterrizar")
	jugador.doble_salto=true;Input.action_press("saltar");await cuadros(20);Input.action_release("saltar");await cuadros(1);Input.action_press("saltar");await cuadros(5)
	verificar(not jugador.is_on_floor() and figura._salto_visual.activo,"doble salto reinicia la presentación conservando el controlador")
	Input.action_release("saltar");await cuadros(100)
	figura.nadando=true;figura.animar(.016,Vector3.ZERO,5.5,false,Vector3.ZERO);figura._process(.016)
	verificar(not figura._salto_del_clip and figura._clip==figura.perfil.caminar,"el nado conserva su presentación previa")
	figura.nadando=false
	var perfil: Resource=load("res://mundo/costa/rocas_recibidas.tres")
	for i in [0,1]:
		var roca: Node3D=load("res://mundo/costa/modelos/roca_costera_%d.tscn"%(i+1)).instantiate();roca.position=Vector3(12+i*5,0,0);mundo.add_child(roca)
		var geometria:=0;var texturas_ok:=true;var normales:=true
		for malla: MeshInstance3D in roca.find_children("*","MeshInstance3D",true,false):
			for superficie in malla.mesh.get_surface_count():
				geometria+=malla.mesh.surface_get_array_index_len(superficie)/3
				var mat:=malla.get_active_material(superficie) as StandardMaterial3D
				normales=normales and mat!=null and mat.normal_enabled and mat.normal_texture!=null
				for t in [mat.albedo_texture,mat.normal_texture,mat.roughness_texture,mat.metallic_texture]:
					if t!=null:texturas_ok=texturas_ok and max(t.get_width(),t.get_height())<=2048
		verificar(geometria<=15000 and geometria>10000,"presupuesto de triángulos de roca "+str(i+1)+": "+str(geometria))
		verificar(texturas_ok and normales,"materiales PBR y normales a 2K: "+str(i+1))
		var forma:=roca.get_node("CuerpoDeLaRoca").get_child(0).shape as ConvexPolygonShape3D
		verificar(forma.points.size()<=26,"colisión simple preparada: "+str(i+1))
		await cuadros(3)
		var consulta:=PhysicsRayQueryParameters3D.create(roca.position+Vector3.UP*5,roca.position+Vector3.UP*.1,1)
		verificar(not root.get_world_3d().direct_space_state.intersect_ray(consulta).is_empty(),"roca apoya físicamente y no es una decoración atravesable: "+str(i+1))
	jugador.queue_free();mundo.queue_free();current_scene=null;await cuadros(2)
	print("SALTO_ROCAS_FINAL controles=",controles," fallos=",fallos);quit(fallos)
