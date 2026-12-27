extends "res://herramientas/revision_visual_apertura_v3.gd"
func _initialize() -> void:
 for a: String in OS.get_cmdline_user_args():
  if a.begins_with("--salida="):salida=a.trim_prefix("--salida=")
 super._initialize()
func cerrar_textos(hito: String) -> void:
 var inicio:=Time.get_ticks_msec()
 while Time.get_ticks_msec()-inicio<20000 and (not ciudad.estado.origen.hitos.has(hito) or ui.dialogo.abierto):
  if ui.dialogo.abierto:ui.dialogo._seguir_dialogo()
  await cuadros(3)
 verificar(ciudad.estado.origen.hitos.has(hito),"confirma diálogo "+hito)
func correr() -> void:
 DirAccess.make_dir_recursive_absolute(salida);Engine.max_fps=40;root.mode=Window.MODE_WINDOWED;root.size=Vector2i(1280,720);root.position=Vector2i(30,30);root.content_scale_size=Vector2i.ZERO;root.title="Emblema · Veterano y Forjador en Kharzun"
 Sonido.silencio=true;ui=root.get_node("Interfaz");var g:=root.get_node("Guardado");g.automatico=false;g.clase_inicial="Guerrero";g.subclase_inicial="barbaro";g.nombre_protagonista="Portavoz";g.primera_vision_completada=true;g.origen_kharzun=true
 change_scene_to_file("res://mundo/kharzun/kharzun.tscn");await scene_changed;ciudad=current_scene;jugador=ciudad.jugador;ciudad.continuacion.automatico=false;ciudad.vida_del_distrito.automatico=false;ui.establecer_en_menu_principal(false);await cuadros(60)
 var camara:=Camera3D.new();camara.fov=44;ciudad.add_child(camara);camara.environment=ciudad.ambiente_exterior
 var veterano: Node3D=ciudad.duelos[2]
 camara.global_position=veterano.global_position+Vector3(3.3,2.0,3.3);camara.look_at(veterano.global_position+Vector3.UP*1.15);camara.make_current()
 ciudad.continuacion.comenzar();await cuadros(20);await foto("01_veterano_intro")
 verificar(veterano.figura.clip_actual==veterano.figura.clip_conversacion,"el Veterano usa su conversación recibida")
 await cerrar_textos("veterano_intro")
 verificar(await esperar(func() -> bool:return not ciudad.continuacion.ocupado and not ui.ocupada(),10),"termina la despedida antes de visitar la forja")
 jugador.teletransportar(Vector3(0,-99.9,1.3));await cuadros(20)
 camara.global_position=Vector3(4.5,-98.3,1.0);camara.look_at(ciudad.forjador.global_position+Vector3.UP);camara.environment=ciudad.ambiente_interior
 ciudad._hablar_forjador(jugador);await cuadros(18);await foto("02_forjador_en_forja");await cerrar_textos("encargo_forja")
 for accion: String in ["ayuda_taller","equipo_preparado"]:
  if not ciudad.estado.origen.hitos.has(accion):verificar(ciudad.confirmar_accion(accion),"preparación de duelo "+accion)
 jugador.teletransportar(Vector3(-4,.05,17));await cuadros(20)
 verificar(ciudad.abrir_duelo(0),"abre combate normal del coliseo")
 var c: Control=ui.combate
 if c.motor==null:push_error("No se abrió el combate de revisión");quit(1);return
 c.motor.tirar=func(caras: int) -> int:return 20 if caras==20 else caras
 verificar(await esperar(func() -> bool:return c.visible and not c._ocupado and c.motor.fase==MotorDeCombate.Fase.JUGADOR,20),"turno disponible")
 await cuadros(20);await foto("03_guardia_hacha_hud")
 var f: FiguraPortavozMeshy=c.arena.modelo_propio
 var margen:=true
 for lado: String in ["Derecho","Izquierdo"]:
  var pie:=f.esqueleto.to_global(f.esqueleto.get_bone_global_pose(f._huesos["Pie"+lado]).origin);margen=margen and c.arena.camara.unproject_position(pie).y<root.size.y*.70
 verificar(margen,"pies de guardia por encima de la franja del HUD")
 verificar(f._guardia_equipo,"copia real activa la guardia de equipo")
 c._accion("atacar");await create_timer(.65).timeout;await foto("04_ataque_hacha_hud")
 var hasta:=Time.get_ticks_msec()+45000
 while c.visible and Time.get_ticks_msec()<hasta:
  if not c._ocupado and c.motor.fase==MotorDeCombate.Fase.JUGADOR:c._accion("atacar")
  await process_frame
 verificar(not c.visible and ciudad.estado.origen.hitos.has("duelo_0"),"victoria conserva avance y vuelve a explorar")
 var escena:=current_scene;current_scene=null;ciudad=null;jugador=null;escena.queue_free();await cuadros(25)
 var archivo:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas},"\t"));archivo.close();print("KHARZUN_NPCS_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
