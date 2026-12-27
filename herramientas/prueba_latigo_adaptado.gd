extends SceneTree
var controles:=0
var fallos:=0
var impactos:=0
var f: FiguraPortavozMeshy
var arma: ArmaDelGuerrero
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("LATIGO_ADAPTADO: ",texto," = ",ok)
func distancia(p: Vector3,v: Dictionary) -> float:
	var a: Vector3=v.a;var ab: Vector3=v.b-a
	return p.distance_to(a+ab*clampf((p-a).dot(ab)/maxf(.00001,ab.length_squared()),0,1))-float(v.radio)
func correr() -> void:
	var g:=root.get_node("Guardado");g.automatico=false;g.ruta="user://latigo_adaptado.json";Sonido.silencio=true;root.get_node("Interfaz").establecer_en_menu_principal(true)
	var mundo:=Node3D.new();root.add_child(mundo);current_scene=mundo
	var suelo:=StaticBody3D.new();var col:=CollisionShape3D.new();var caja:=BoxShape3D.new();caja.size=Vector3(30,.2,30);col.shape=caja;col.position.y=-.1;suelo.add_child(col);mundo.add_child(suelo)
	f=load("res://jugador/modelos/portavoz_meshy.tscn").instantiate();mundo.add_child(f);f.set_process(false)
	arma=ArmaDelGuerrero.new();arma.instalar(f,"whip");arma.set_process(false);arma.latigo.set_process(false)
	f.activar_guardia_latigo(true);f._process(0);arma.latigo.reiniciar()
	verificar(f._pose_latigo.preparada and f.animador.has_animation("Latigo_corte") and f.animador.has_animation("Latigo_guardia"),"clips derivados propios disponibles")
	verificar(f.animador.get_animation("Latigo_guardia").loop_mode==Animation.LOOP_LINEAR,"guardia continua sin vuelta de cabeza completa")
	var mediciones: Array[Dictionary]=[];var min_piel:=INF;var max_largo:=0.0;var max_agarre:=0.0;var max_giro:=0.0
	for clip: StringName in [&"Latigo_guardia",&"Latigo_corte"]:
		f._clip_forzado=clip;f._reproducir(clip,1,0)
		var a:=f.animador.get_animation(clip)
		for k in 41:
			f.animador.seek(a.length*float(k)/40,true);f._process(0)
			for j in 3:arma.latigo._process(1.0/120)
			var v: Dictionary=f.volumen_torso_para_latigo()
			var arrays: Array=arma.latigo._correa_continua.mesh.surface_get_arrays(0)
			var minimo:=INF
			for p: Vector3 in arrays[Mesh.ARRAY_VERTEX]:minimo=minf(minimo,distancia(arma.latigo.to_global(p),v))
			min_piel=minf(min_piel,minimo)
			var largo:=0.0
			for i in range(1,arma.latigo.puntos.size()):largo+=arma.latigo.puntos[i-1].distance_to(arma.latigo.puntos[i])
			max_largo=maxf(max_largo,absf(largo-arma.latigo.longitud))
			max_agarre=maxf(max_agarre,arma.global_position.distance_to(f.punto_de_agarre("Derecho")))
			var pelvis:=f.esqueleto.get_bone_global_pose(f._huesos.Pelvis).basis.z;pelvis.y=0
			var rest:=f.esqueleto.get_bone_global_rest(f._huesos.Pelvis).basis.z;rest.y=0
			max_giro=maxf(max_giro,rad_to_deg(absf(rest.normalized().signed_angle_to(pelvis.normalized(),Vector3.UP))))
			if minimo<-.002:mediciones.append({"clip":clip,"fase":float(k)/40,"penetracion":minimo,"ancla":distancia(arma.latigo.to_global(arma.latigo.anclaje),v)})
	verificar(min_piel>=-.002,"superficie completa de correa fuera del torso; minimo="+str(min_piel))
	verificar(max_largo<.10,"correa conserva longitud durante cambios de fase; diferencia="+str(max_largo))
	verificar(max_agarre<.003,"mango sigue centro de la palma derecha; error="+str(max_agarre))
	verificar(max_giro<=f.perfil.giro_maximo_latigo+.01,"pelvis no supera el giro limitado; max="+str(max_giro))
	verificar(f._cierres_manos.Derecho>.99 and f._cierres_manos.Izquierdo<.01,"mano derecha cerrada, izquierda libre")
	for lado: String in ["Derecho","Izquierdo"]:
		var proxy:=f.get_node("Inclinacion/Giro/Torso/Brazo"+lado+"/Mano") as Node3D
		verificar(proxy.global_position.distance_to(f.punto_de_agarre(lado))<.003,"contrato de centro de palma, sin sujetar con la izquierda: "+lado)
	var fuente: Animation=f.animador.get_animation("Charged_Slash");verificar(not is_equal_approx(fuente.length,f.animador.get_animation("Latigo_corte").length),"fuente de Guerrero conserva su duración")
	var archivo:=FileAccess.open("C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/LatigoAdaptado/mediciones.json",FileAccess.WRITE);archivo.store_string(JSON.stringify({"penetraciones":mediciones,"minimo_correa":min_piel,"desvio_longitud":max_largo,"agarre":max_agarre,"giro_maximo":max_giro},"\t"));archivo.close()
	f._clip_forzado=&"";f.set_process(true);arma.set_process(true);arma.latigo.set_process(true)
	var blanco:=Node3D.new();blanco.position=Vector3(0,0,-3.3);mundo.add_child(blanco)
	var origen:=f.position
	await f.ejecutar_latigazo(arma,blanco,func() -> void:impactos+=1)
	for i in 8:await process_frame
	verificar(impactos==1 and f.position.distance_to(origen)<.001,"un solo contacto y recuperación de posición")
	verificar(f._clip_forzado.is_empty() and f._clip==&"Latigo_guardia","vuelve a guardia sin bloquear locomoción o reloj")
	f.activar_guardia_latigo(false);f._process(.1)
	verificar(f.volumen_torso_para_latigo().is_empty(),"protección específica se desactiva fuera del látigo de arena")
	mundo.queue_free();for i in 10:await process_frame
	print("LATIGO_ADAPTADO_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
