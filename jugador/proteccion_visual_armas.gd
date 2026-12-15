extends RefCounted
## Separa el equipo rígido del cuerpo sin deformar mangos ni desplazar una sola palma.
var _arma: ArmaDelGuerrero
var _volumenes: Dictionary = {}

func separar_corte(figura: FiguraPortavozMeshy,arma: ArmaDelGuerrero) -> void:
	if arma.id not in ["greatsword","war_spear","trident"]:return
	var cajas: Array = _volumenes.get(arma,[])
	if cajas.is_empty():return
	var cuerpo := centros_del_cuerpo(figura)
	var posterior := arma.derecha.get_node("Mano") as Node3D
	var delantero := arma.izquierda.get_node("Mano") as Node3D
	for paso in int(figura.perfil.giro_maximo_recorrido/figura.perfil.paso_giro_recorrido):
		var penetracion := 0.0
		var obstaculo := Vector3.ZERO
		for centro: Vector4 in cuerpo:
			var punto := Vector3(centro.x,centro.y,centro.z)
			for caja: AABB in cajas:
				var correccion := separar(arma.global_transform,caja,punto,centro.w+figura.perfil.margen_cuerpo_equipo)
				if correccion.length()>penetracion:
					penetracion = correccion.length();obstaculo = punto
		if penetracion < .006:return
		var exterior := (arma.global_position-obstaculo).slide(Vector3.UP).normalized()
		var eje := arma.global_basis.y.normalized()
		var perpendicular := eje.cross(exterior)
		if perpendicular.length_squared()<.00001:return
		var angulo := minf(deg_to_rad(figura.perfil.paso_giro_recorrido),eje.angle_to(exterior))
		var giro := Basis(Quaternion(perpendicular.normalized(),angulo))
		var apoyo := delantero.global_position-posterior.global_position
		arma.global_basis = giro*arma.global_basis
		delantero.global_position = posterior.global_position+giro*apoyo
		ajustar(figura,arma)
		figura._aproximar_agarres(arma)

func ajustar(figura: FiguraPortavozMeshy,arma: ArmaDelGuerrero) -> void:
	if _arma != arma:
		_arma = arma
		_volumenes.clear()
	var grupos: Array[Node3D] = [arma]
	if is_instance_valid(arma._escudo):grupos.append(arma._escudo)
	if is_instance_valid(arma._daga):grupos.append(arma._daga)
	var cuerpo := centros_del_cuerpo(figura)
	for grupo in grupos:
		if not _volumenes.has(grupo):_volumenes[grupo] = volumenes(grupo,arma)
		var cajas: Array = _volumenes[grupo]
		if cajas.is_empty():continue
		for paso in 4:
			var traslado := Vector3.ZERO
			var mayor := 0.0
			for centro: Vector4 in cuerpo:
				var punto := Vector3(centro.x,centro.y,centro.z)
				for caja: AABB in cajas:
					var correccion := separar(grupo.global_transform,caja,punto,centro.w+figura.perfil.margen_cuerpo_equipo)
					if correccion.length_squared() > mayor:
						mayor = correccion.length_squared()
						traslado = correccion
			if mayor < .000001:break
			mover(grupo,arma,traslado)
		var minima := INF
		for caja: AABB in cajas:
			for i in 8:minima = minf(minima,(grupo.global_transform*caja.get_endpoint(i)).y)
		mover(grupo,arma,Vector3.UP*maxf(0,figura.global_position.y+figura.perfil.margen_suelo_equipo-minima))

static func mover(grupo: Node3D,arma: ArmaDelGuerrero,traslado: Vector3) -> void:
	if traslado.is_zero_approx():return
	grupo.global_position += traslado
	if grupo == arma:
		# Las piezas independientes no acompañan el ajuste del objeto principal.
		if is_instance_valid(arma._escudo):arma._escudo.global_position -= traslado
		if is_instance_valid(arma._daga):arma._daga.global_position -= traslado
		if arma.id != "bow":(arma.derecha.get_node("Mano") as Node3D).global_position += traslado
		if not arma.con_escudo() and not arma.doble() and arma.id != "whip":
			(arma.izquierda.get_node("Mano") as Node3D).global_position += traslado
	else:(arma.izquierda.get_node("Mano") as Node3D).global_position += traslado
	if arma.id == "bow":
		arma.arco.punto_de_tiro = arma.arco.to_local((arma.derecha.get_node("Mano") as Node3D).global_position)

static func centros_del_cuerpo(figura: FiguraPortavozMeshy) -> Array[Vector4]:
	var salida: Array[Vector4] = []
	var huesos := {"Pelvis":figura.perfil.radio_torso_equipo*.85,"Columna":figura.perfil.radio_torso_equipo,"ColumnaAlta":figura.perfil.radio_torso_equipo,"Torax":figura.perfil.radio_torso_equipo,"Cuello":.105,"Cabeza":figura.perfil.radio_cabeza_equipo}
	for nombre: String in huesos:
		var indice := figura.esqueleto.find_bone(nombre)
		if indice < 0:continue
		var punto := figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(indice).origin)
		salida.append(Vector4(punto.x,punto.y,punto.z,float(huesos[nombre])))
	for sufijo: String in ["Derecho","Izquierdo"]:
		var anterior := Vector3.ZERO
		for nombre: String in ["Muslo","Pierna","Pie"]:
			var punto := figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone(nombre+sufijo)).origin)
			if not anterior.is_zero_approx():
				var medio := anterior.lerp(punto,.5)
				salida.append(Vector4(medio.x,medio.y,medio.z,figura.perfil.radio_pierna_equipo))
			anterior = punto
	return salida

static func separar(base: Transform3D,caja: AABB,centro: Vector3,radio: float) -> Vector3:
	var local := base.affine_inverse()*centro
	var cercano := local.clamp(caja.position,caja.end)
	var diferencia := base*cercano-centro
	var distancia := diferencia.length()
	if distancia >= radio:return Vector3.ZERO
	var horizontal := diferencia.slide(Vector3.UP)
	if horizontal.length_squared() < .000001:
		horizontal = (base*caja.get_center()-centro).slide(Vector3.UP)
	if horizontal.length_squared() < .000001:horizontal = -base.basis.z.slide(Vector3.UP)
	return horizontal.normalized()*(radio-distancia+.002)

static func volumenes(grupo: Node3D,arma: ArmaDelGuerrero) -> Array[AABB]:
	var puntos: Array[Vector3] = []
	for malla: MeshInstance3D in grupo.find_children("*","MeshInstance3D",true,false):
		if malla.mesh == null or not malla.is_visible_in_tree():continue
		if grupo == arma and ((is_instance_valid(arma._escudo) and arma._escudo.is_ancestor_of(malla)) or (is_instance_valid(arma._daga) and arma._daga.is_ancestor_of(malla))):continue
		if malla.name.begins_with("Correa") or malla.name.begins_with("Cuerda") or (is_instance_valid(arma.arco) and arma.arco._flecha.is_ancestor_of(malla)):continue
		var local := grupo.global_transform.affine_inverse()*malla.global_transform
		for superficie in malla.mesh.get_surface_count():
			var vertices: PackedVector3Array = malla.mesh.surface_get_arrays(superficie)[Mesh.ARRAY_VERTEX]
			for punto in vertices:puntos.append(local*punto)
	var salida: Array[AABB] = []
	if puntos.is_empty():return salida
	var minimo := INF
	var maximo := -INF
	for punto in puntos:minimo = minf(minimo,punto.y);maximo = maxf(maximo,punto.y)
	# Secciones finas: una caja única incluiría el vacío entre las palas del arco.
	for tramo in 32:
		var caja := AABB()
		var cantidad := 0
		for punto in puntos:
			var seccion := mini(31,int(32*(punto.y-minimo)/maxf(.001,maximo-minimo)))
			if seccion != tramo:continue
			caja = AABB(punto,Vector3.ZERO) if cantidad == 0 else caja.expand(punto)
			cantidad += 1
		if cantidad > 0:salida.append(caja.grow(.004))
	return salida
