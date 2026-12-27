extends SceneTree
## Regresión visual de poses: cercana, remota, manual y reanudada. No toca la lógica del NPC.
var total:=0
var fallos:=0
func _initialize() -> void: correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
 total+=1
 if not ok:fallos+=1
 print("ALCANCE_NPC: ",texto," = ",ok)
func pose(e: Skeleton3D) -> Array[Transform3D]:
 var copia: Array[Transform3D]=[]
 for i in e.get_bone_count():copia.append(e.get_bone_pose(i))
 return copia
func finita(e: Skeleton3D) -> bool:
 for i in e.get_bone_count():
  if not e.get_bone_global_pose(i).is_finite():return false
 return true
func correr() -> void:
 root.get_node("Guardado").automatico=false;root.get_node("Interfaz").establecer_en_menu_principal(true);Sonido.silencio=true
 var estudio:=Node3D.new();root.add_child(estudio);current_scene=estudio
 var camara:=Camera3D.new();estudio.add_child(camara);camara.make_current()
 var rutas: Array[String]=[]
 for id: String in ["pescador","jefe_pesquero","tabernera","lider_albor","anciano","salvia","civil_gris","mostaza"]:rutas.append("res://personajes/modelos/habitantes/animados/"+id+".tscn")
 rutas.append_array(["res://personajes/modelos/profeta_y_bardo/bardo.tscn","res://personajes/modelos/kharzun_recibidos/veterano.tscn"])
 for ruta: String in rutas:
  if not ResourceLoader.exists(ruta):
   verificar(false,"modelo de prueba disponible "+ruta);continue
  var figura: FiguraHabitante=load(ruta).instantiate()
  figura.caminar_al_moverse=false;figura.ajustar_relieve=false
  camara.position=Vector3(0,1.5,4);estudio.add_child(figura);figura.set_process(false)
  figura._process(.2);var reloj:=figura._tiempo
  figura._process(.2);verificar(figura._tiempo>reloj,"cercanía mantiene animación "+ruta)
  verificar(finita(figura.esqueleto),"pose cercana finita")
  var antes:=pose(figura.esqueleto);reloj=figura._tiempo
  camara.position=Vector3(0,1.5,250);figura._process(.3)
  verificar(is_equal_approx(figura._tiempo,reloj),"distancia suspende solamente el cálculo visual")
  var despues:=pose(figura.esqueleto);var intacta:=true
  for i in antes.size():intacta=intacta and antes[i].is_equal_approx(despues[i])
  verificar(intacta,"conserva última pose sin volver a T")
  verificar(figura.is_physics_processing(),"no suspende seguimiento de movimiento en física")
  var pelvis:=figura.esqueleto.find_bone("Pelvis")
  figura.esqueleto.set_bone_pose_position(pelvis,Vector3(100,100,100));figura._process(0.0)
  verificar(figura.esqueleto.get_bone_pose_position(pelvis).length()<10,"posado manual sigue disponible fuera de alcance")
  figura.distancia_maxima_animacion=0;reloj=figura._tiempo;figura._process(.2)
  verificar(figura._tiempo>reloj,"cero permite comparación sin límite")
  figura.distancia_maxima_animacion=120;camara.position=Vector3(0,1.5,4);reloj=figura._tiempo
  figura.animar_movimiento(.1,Vector3(0,0,-1),1.5,true)
  figura._process(.1)
  verificar(figura._tiempo>reloj and finita(figura.esqueleto),"reanuda marcha al acercarse con pose finita")
  figura.queue_free();await process_frame
 print("ANIMACION_DISTANTE_FINAL controles=",total," fallos=",fallos);quit(fallos)
