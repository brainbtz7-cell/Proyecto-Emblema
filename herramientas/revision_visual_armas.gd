extends "res://herramientas/revision_visual_apertura_v3.gd"
var figura: FiguraPortavozMeshy
var arma: ArmaDelGuerrero
var lente: Camera3D
var rival: Node3D
var atacando:=false
var numero:=0
var id_actual:=""
var gesto: GestosDeCombate
func _initialize() -> void:
 for a: String in OS.get_cmdline_user_args():
  if a.begins_with("--salida="):salida=a.trim_prefix("--salida=")
 super._initialize()
func atacar(sala: Node3D) -> void:
 atacando=true
 if id_actual in ["war_spear","trident"]:await gesto.estocada(arma,figura,rival,1,false,false,func() -> void:gesto.impacto_del_arma(figura,rival,1))
 elif id_actual in ["war_axe","greatsword","mace_shield"]:await gesto.corte(arma,figura,rival,false,false,func() -> void:gesto.impacto_del_arma(figura,rival,1))
 elif id_actual in ["shortsword_dagger","dual_daggers"]:
  var g:=GestosDuelista.new();sala.add_child(g);await g.atacar(arma,figura,rival,1,gesto);g.queue_free()
 elif id_actual=="bow":
  var g:=preload("res://efectos/gestos_cazador.gd").new();sala.add_child(g);await g.disparar(arma,figura,rival,1,gesto);g.queue_free()
 elif id_actual=="scepter_shield":
  var g:=GestosAsedio.new();sala.add_child(g);await g.lanzar(sala,figura,rival,{"tipo":"magico","dano":1},gesto,arma);g.queue_free()
 atacando=false
func correr() -> void:
 DirAccess.make_dir_recursive_absolute(salida);DirAccess.make_dir_recursive_absolute(salida.path_join("frames"));Engine.max_fps=40
 root.mode=Window.MODE_WINDOWED;root.size=Vector2i(1280,720);root.position=Vector2i(30,30);root.content_scale_size=Vector2i.ZERO;root.title="Emblema · revisión de guardias y armas";root.show();root.grab_focus()
 Sonido.silencio=true;ui=root.get_node("Interfaz");ui.establecer_en_menu_principal(true);root.get_node("Guardado").automatico=false;root.get_node("Pixelado").alto_interno=720;root.msaa_3d=Viewport.MSAA_4X
 var sala:=Node3D.new();root.add_child(sala);current_scene=sala
 var env:=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color("182328");env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.environment.ambient_light_energy=.65;env.environment.ambient_light_color=Color("d7ccb8");sala.add_child(env)
 var sol:=DirectionalLight3D.new();sol.rotation_degrees=Vector3(-45,-145,0);sol.light_energy=1.4;sol.shadow_enabled=true;sala.add_child(sol)
 var luz:=OmniLight3D.new();luz.position=Vector3(1,2,-3);luz.omni_range=12;luz.light_energy=1;sala.add_child(luz)
 var suelo:=StaticBody3D.new();var col:=CollisionShape3D.new();var caja:=BoxShape3D.new();caja.size=Vector3(24,.2,24);col.shape=caja;col.position.y=-.1;suelo.add_child(col);sala.add_child(suelo)
 var piso:=MeshInstance3D.new();var plano:=PlaneMesh.new();plano.size=Vector2(24,24);piso.mesh=plano;var mat:=StandardMaterial3D.new();mat.albedo_color=Color("736c59");piso.material_override=mat;sala.add_child(piso)

 lente=Camera3D.new();lente.fov=42;sala.add_child(lente);lente.make_current()
 rival=load("res://personajes/modelos/kharzun_recibidos/antico.tscn").instantiate();rival.position=Vector3(0,0,-2.7);sala.add_child(rival);rival.ajustar_relieve=false;rival.rotation.y=PI
 gesto=GestosDeCombate.new();sala.add_child(gesto)
 for id: String in ["war_spear","trident","greatsword","war_axe","mace_shield","scepter_shield","shortsword_dagger","dual_daggers","bow"]:
  id_actual=id
  figura=load("res://jugador/modelos/portavoz_meshy.tscn").instantiate();sala.add_child(figura);figura.mostrar_equipo(EquipoJugador.new());arma=ArmaDelGuerrero.new();arma.instalar(figura,id);figura.activar_guardia_equipo(id)
  lente.position=Vector3(4.4,2.5,-6.8);lente.look_at(Vector3(0,1.1,-.4));await cuadros(25);await foto(id+"_guardia")
  for lado in 2:
   if lado==1:lente.position=Vector3(5.5,1.8,.3);lente.look_at(Vector3(0,1.0,-.4));await cuadros(8)
   atacar(sala)
   var inicio:=Time.get_ticks_msec();var capturadas:=0
   while atacando and Time.get_ticks_msec()-inicio<7000:
    await RenderingServer.frame_post_draw
    if capturadas<3 and Time.get_ticks_msec()-inicio>[120,380,760][capturadas]:
     root.get_texture().get_image().save_png(salida.path_join(id+"_"+str(lado)+"_"+str(capturadas)+".png"));capturadas+=1
    if numero%3==0:root.get_texture().get_image().save_jpg(salida.path_join("frames/%05d.jpg"%numero),.86)
    numero+=1
   verificar(not atacando,"termina ataque "+id+" lado "+str(lado));await cuadros(20)
  verificar(figura._clip_forzado.is_empty(),"recupera cuerpo "+id)
  figura.queue_free();await cuadros(10)
 var archivo:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"cuadros":numero},"\t"));archivo.close()
 current_scene=null;sala.queue_free();figura=null;arma=null;rival=null;await cuadros(20);print("ARMAS_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
