extends SceneTree
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
 controles+=1
 if not ok:fallos+=1
 print("EQUIPO_DERIVADO: ",texto," = ",ok)
func correr() -> void:
 root.get_node("Guardado").automatico=false;root.get_node("Interfaz").establecer_en_menu_principal(true);Sonido.silencio=true
 var sala:=Node3D.new();root.add_child(sala)
 for id: String in ["war_spear","trident","greatsword","war_axe","mace_shield","scepter_shield","shortsword_dagger","dual_daggers","bow"]:
  var f: FiguraPortavozMeshy=load("res://jugador/modelos/portavoz_meshy.tscn").instantiate();sala.add_child(f);f.set_process(false)
  var arma:=ArmaDelGuerrero.new();arma.instalar(f,id);f.activar_guardia_equipo(id)
  verificar(f._guardia_equipo,"guardia preparada "+id)
  var posiciones: Array[Vector3]=[]
  for guardia: bool in [true,false]:
   var nombre: StringName=f._poses_equipo.nombre(id,guardia)
   verificar(f.animador.has_animation(nombre),"clip derivado "+str(nombre))
   f._clip_forzado=nombre;f._reproducir(nombre,0,0)
   var elevacion:=0.0;var error_agarre:=0.0
   for k in 31:
    f.animador.seek(f.animador.get_animation(nombre).length*float(k)/30.0,true);f._process(0)
    var bajo:=INF
    for lado: String in ["Derecho","Izquierdo"]:
     var pie:=f.esqueleto.get_bone_global_pose(f._huesos["Pie"+lado]).origin;bajo=minf(bajo,f.esqueleto.to_global(pie).y)
     var palma:=f.esqueleto.to_global(f.esqueleto.get_bone_global_pose(f._huesos["Mano"+lado])*f.centro_de_agarre(lado))
     error_agarre=maxf(error_agarre,palma.distance_to(f.punto_de_agarre(lado)))
    elevacion=maxf(elevacion,bajo)
   verificar(elevacion<.22,"apoyo sin salto "+id+" "+str(guardia)+" = "+str(elevacion))
   verificar(error_agarre<.035,"palmas coinciden "+id+" "+str(guardia)+" = "+str(error_agarre))
  f._clip_forzado=&"";arma.en_manos=false;f._process(0)
  verificar(f._arma_actual()==null,"exploración conserva equipo oculto "+id)
  f.queue_free();await process_frame
 sala.queue_free()
 for i in 20:await process_frame
 print("EQUIPO_DERIVADO_FINAL controles=",controles," fallos=",fallos);quit(fallos)
