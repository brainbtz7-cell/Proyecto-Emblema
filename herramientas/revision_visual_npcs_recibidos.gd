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
 for id: String in ["veterano","forjador"]:
  var npc: Node3D=load("res://personajes/modelos/kharzun_recibidos/"+id+".tscn").instantiate();sala.add_child(npc);npc.ajustar_relieve=false
  rival.hide();lente.position=Vector3(3.2,2.0,-5.3);lente.look_at(Vector3(0,1.2,0));await cuadros(35);await foto(id+"_frente")
  lente.position=Vector3(5,1.5,0);lente.look_at(Vector3(0,1,0));await cuadros(20);await foto(id+"_perfil")
  npc.animar(1.0,Vector3(0,0,-1.5),5.5,true);await cuadros(30);await foto(id+"_caminar");npc.animar(1.0,Vector3.ZERO,5.5,true)
  verificar(npc.animador.has_animation(&"Reposo") and npc.animador.has_animation(&"Caminar") and npc.animador.has_animation(&"Correr"),"clips recibidos "+id)
  if id=="veterano":
   npc.preparar_golpe(.3,.25,.35,1);await create_timer(.35).timeout;await foto(id+"_ataque");await create_timer(1).timeout
   verificar(npc.animador.has_animation(&"Ataque"),"ataque adaptado del Veterano")
  npc.queue_free();await cuadros(15)
 var archivo:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"cuadros":numero},"\t"));archivo.close()
 current_scene=null;sala.queue_free();figura=null;arma=null;rival=null;await cuadros(20);print("NPCS_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
