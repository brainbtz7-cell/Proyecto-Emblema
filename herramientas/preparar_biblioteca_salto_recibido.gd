extends SceneTree
## Extrae solo la acción recibida; la malla y los materiales del protagonista permanecen intactos.
func _initialize() -> void:preparar.call_deferred()
func preparar() -> void:
	var argumentos:=OS.get_cmdline_user_args()
	var documento:=GLTFDocument.new();var estado:=GLTFState.new()
	var error:=documento.append_from_file(argumentos[0] if not argumentos.is_empty() else "res://arte_fuente/recepcion_costera_20261219/preparados/salto_fuente.glb",estado)
	if error!=OK:push_error("No se pudo leer el salto recibido");quit(1);return
	var fuente:=documento.generate_scene(estado)
	var objetivo:=load("res://personajes/modelos/klaimyr/meshy/guardian.glb").instantiate() as Node3D
	var animador: AnimationPlayer=fuente.find_children("*","AnimationPlayer",true,false)[0]
	var animador_actual: AnimationPlayer=objetivo.find_children("*","AnimationPlayer",true,false)[0]
	var esqueleto: Skeleton3D=fuente.find_children("*","Skeleton3D",true,false)[0]
	var actual: Skeleton3D=objetivo.find_children("*","Skeleton3D",true,false)[0]
	var copia:=animador.get_animation(&"Salto_meshy").duplicate(true) as Animation
	var muestra:=animador_actual.get_animation(&"Walking")
	var prefijo: String=""
	for pista in muestra.get_track_count():
		if muestra.track_get_path(pista).get_subname_count()>0:
			prefijo=String(muestra.track_get_path(pista)).get_slice(":",0);break
	var error_posicion:=0.0;var error_giro:=0.0
	for i in esqueleto.get_bone_count():
		var nombre:=esqueleto.get_bone_name(i);var destino:=actual.find_bone(nombre)
		if destino<0:push_error("Hueso recibido sin destino: "+nombre);quit(1);return
		var a:=esqueleto.get_bone_rest(i);var b:=actual.get_bone_rest(destino)
		error_posicion=maxf(error_posicion,a.origin.distance_to(b.origin))
		error_giro=maxf(error_giro,a.basis.get_rotation_quaternion().angle_to(b.basis.get_rotation_quaternion()))
	if error_posicion>.001 or error_giro>.002:push_error("La pose de referencia no coincide; no se incorpora la acción");quit(1);return
	for pista in range(copia.get_track_count()-1,-1,-1):
		var ruta:=copia.track_get_path(pista)
		if ruta.get_subname_count()==0 or actual.find_bone(ruta.get_subname(0))<0:
			copia.remove_track(pista);continue
		copia.track_set_path(pista,NodePath(prefijo+":"+str(ruta.get_subname(0))))
	# Los canales constantes también se fijan: no arrastrar la última pose de Walking.
	for i in actual.get_bone_count():
		var ruta:=NodePath(prefijo+":"+str(actual.get_bone_name(i)))
		var reposo:=actual.get_bone_rest(i)
		for tipo: int in [Animation.TYPE_POSITION_3D,Animation.TYPE_ROTATION_3D,Animation.TYPE_SCALE_3D]:
			if copia.find_track(ruta,tipo)>=0:continue
			var pista:=copia.add_track(tipo);copia.track_set_path(pista,ruta)
			var valor: Variant=reposo.origin if tipo==Animation.TYPE_POSITION_3D else reposo.basis.get_rotation_quaternion() if tipo==Animation.TYPE_ROTATION_3D else reposo.basis.get_scale()
			copia.track_insert_key(pista,0,valor);copia.track_insert_key(pista,copia.length,valor)
	copia.loop_mode=Animation.LOOP_NONE
	var biblioteca:=AnimationLibrary.new();biblioteca.add_animation(&"Salto_meshy",copia)
	error=ResourceSaver.save(biblioteca,"res://jugador/modelos/salto_recibido.res",ResourceSaver.FLAG_COMPRESS)
	print("SALTO_BIBLIOTECA_FINAL error=",error," pistas=",copia.get_track_count()," segundos=",copia.length," error_posicion=",error_posicion," error_giro=",error_giro)
	fuente.free();objetivo.free();quit(error)
