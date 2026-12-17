extends SceneTree
## Prueba pequeña del HUD y del transporte: no carga Salbruma ni la partida habitual.
class Ficha extends Node:
	var unido:=true
	var acompanando:=false
	var nombre:="Nehemías"
var total:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	total+=1
	if not valor:fallos+=1
	print("HUD_COMPACTO ",texto," = ",valor)
func cuadros(n:=4) -> void:
	for i in n:await process_frame
func correr() -> void:
	if "captura" in OS.get_cmdline_user_args():
		root.mode=Window.MODE_WINDOWED;root.position=Vector2i(-20000,-20000);root.size=Vector2i(1280,720)
	Sonido.silencio=true
	root.get_node("Guardado").automatico=false
	var mundo:=Node3D.new();root.add_child(mundo);current_scene=mundo
	var jugador: CharacterBody3D=load("res://jugador/jugador.tscn").instantiate()
	mundo.add_child(jugador);jugador.set_physics_process(false)
	var hud:=root.get_node("Interfaz")
	hud.establecer_en_menu_principal(false)
	var bardo:=Ficha.new();mundo.add_child(bardo);bardo.add_to_group("acompanantes")
	var obra:=Ficha.new();mundo.add_child(obra);obra.add_to_group("companeros_narrativos")
	root.get_node("Encargos").desde_diccionario({"encargos":[{"id":"puerto_junco_pescador_lomos","estado":1,"avance":2},{"id":"la_voz_misterios_de_la_montana","estado":1,"avance":0}]})
	jugador.pv_actuales=12;jugador.progreso.porcentaje=42.4
	await cuadros(12)
	verificar(hud._seguimiento.scale.is_equal_approx(Vector2.ONE*.75),"seguimiento reducido exactamente un 25 %")
	verificar(hud._seguimiento._adicionales.get_child_count()>0,"los otros encargos activos siguen visibles")
	print("HUD_MEDIDAS experiencia=",hud._panel_experiencia.size," fuente=",hud._texto_experiencia.get_theme_font_size("font_size"))
	verificar(hud._panel_experiencia.size.x<=282 and hud._texto_experiencia.get_theme_font_size("font_size")==16,"experiencia compacta y legible")
	verificar(is_equal_approx(hud._barra_experiencia.value,42.4) and hud._texto_experiencia.text.contains("42.4"),"experiencia conserva el dato real")
	verificar(hud._texto_vida.text=="12 / %d"%jugador.salud_maxima() and hud._barra_vida.value==12,"vida actual y máxima acompañan la barra")
	verificar(hud._retrato_vida.modelo!=null and hud._retrato_vida.material is ShaderMaterial,"retrato de la figura real con máscara circular")
	verificar(is_equal_approx(hud._panel_vida.position.y,hud._companeros_hud.position.y),"vida y acompañantes comparten altura en lados opuestos")
	var nombres:=PackedStringArray()
	for fila: Label in hud._lista_companeros.get_children():nombres.append(fila.text)
	verificar(nombres==PackedStringArray(["Acompañantes","Bardo","Nehemías"]),"una cabecera y nombres, sin fichas de bonus ni Tab")
	verificar(not hud._narrativos_hud.visible,"sin paneles narrativos duplicados")
	print("HUD_RETRATO cabeza=",hud._retrato_vida.modelo.esqueleto.find_bone("Cabeza")," camara=",hud._retrato_vida.camara.size," posicion=",hud._retrato_vida.camara.position)
	verificar(hud._retrato_vida.camara.size<.8,"el retrato encuadra solo la cabeza")
	if "captura" in OS.get_cmdline_user_args():
		await cuadros(40)
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute("res://arte_fuente/hud_laud_pasos_20261217")
		root.get_texture().get_image().save_png("res://arte_fuente/hud_laud_pasos_20261217/00_prueba_retrato.png")
	var retrato: Node=hud._retrato_vida.modelo
	await cuadros(10)
	verificar(hud._retrato_vida.modelo==retrato and retrato.process_mode==Node.PROCESS_MODE_DISABLED,"el retrato no se duplica ni anima cada cuadro")
	hud.mapa_abierto=true;await cuadros()
	verificar(not hud._panel_vida.visible and not hud._companeros_hud.visible,"HUD oculto al abrir el mapa")
	hud.mapa_abierto=false
	obra.unido=false;obra.acompanando=true;await cuadros()
	verificar(hud._companeros_hud.visible and hud._firma_companeros.contains("Nehemías"),"acompañamiento temporal también figura en la lista")
	var figura: Node3D=load("res://personajes/modelos/profeta_y_bardo/bardo.tscn").instantiate()
	mundo.add_child(figura);await cuadros()
	figura.set_process(false);figura.set_physics_process(false)
	var rig: Skeleton3D=figura.esqueleto
	var torax:=rig.find_bone("Torax")
	var montaje: Transform3D=figura._montaje_de_espalda
	for clip: StringName in [&"Reposo",&"Caminar",&"Correr",&"Saludo"]:
		figura._rapidez=1.5 if clip==&"Caminar" else 5.0 if clip==&"Correr" else 0.0
		figura._rapidez_objetivo=figura._rapidez
		figura.gesto_social=2 if clip==&"Saludo" else 0
		var correcto:=true
		for t: float in [0,.25,.5,.75]:
			figura._process(0)
			figura.animador.seek(figura.animador.get_animation(clip).length*t,true)
			await cuadros(2)
			var modelo:=figura.enlace_instrumento.get_child(0) as Node3D
			var esperado:=rig.global_transform*rig.get_bone_global_pose(torax)*montaje
			correcto=correcto and modelo.global_transform.origin.distance_to(esperado.origin)<.004
		verificar(correcto and figura.enlace_instrumento.bone_name=="Torax","laúd fijo al torso durante "+str(clip))
		print("HUD_LAUD ",clip," origen=",figura.to_local(figura.enlace_instrumento.get_child(0).global_position))
	figura.interpretacion_musical=true;figura._process(0);await cuadros()
	verificar(figura.enlace_instrumento.bone_name=="ApoyoLaud" and (figura.enlace_instrumento.get_child(0) as Node3D).position.is_zero_approx(),"tocar recupera el montaje musical original")
	for superficie: StringName in [&"paso_pasto",&"paso_arena",&"paso_roca",&"paso_agua"]:
		for variante in range(1,4):
			var ruta:="res://sonido/pasos_suaves/%s_%d.tres"%[superficie,variante]
			var pista:=load(ruta) as AudioStreamWAV
			verificar(pista!=null and pista.mix_rate==22050 and pista.get_length()>.1,"paso nuevo y suave: "+str(superficie)+" / "+str(variante))
	verificar(Sonido.volumen_pasos<=-14,"pasos con ocho decibeles menos de ganancia")
	mundo.queue_free();await cuadros()
	print("HUD_COMPACTO_FINAL controles=",total," fallos=",fallos)
	quit(fallos)
