extends SceneTree
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,mensaje: String) -> void:
 controles+=1
 if not ok:fallos+=1
 print("NPC_RECIBIDO: ",mensaje," = ",ok)
func cuadros(n: int) -> void:
 for i in n:await process_frame
func indice_hueso(s: Skeleton3D,piel: Skin,enlace: int) -> int:
 var n:=piel.get_bind_bone(enlace)
 return n if n>=0 else s.find_bone(piel.get_bind_name(enlace))
func muestras_pies(modelo: Node3D) -> Array[Dictionary]:
 var resultado: Array[Dictionary]=[]
 var esqueleto: Skeleton3D=modelo.esqueleto
 for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
  if malla.skin==null:continue
  var datos: Array=malla.mesh.surface_get_arrays(0)
  var vertices: PackedVector3Array=datos[Mesh.ARRAY_VERTEX]
  var huesos: PackedInt32Array=datos[Mesh.ARRAY_BONES]
  var pesos: PackedFloat32Array=datos[Mesh.ARRAY_WEIGHTS]
  var cantidad: int=huesos.size()/vertices.size()
  verificar(cantidad==8,"ocho influencias de piel conservadas")
  var elegidos: Array[int]=[]
  var normalizados:=true
  for i in vertices.size():
   var suma:=0.0;var pie:=0.0
   for j in cantidad:
    var w: float=pesos[i*cantidad+j];suma+=w
    if w<.00001:continue
    var n:=indice_hueso(esqueleto,malla.skin,huesos[i*cantidad+j])
    if n<0:normalizados=false;continue
    var nombre:=esqueleto.get_bone_name(n)
    if nombre.begins_with("Pie") or nombre.begins_with("DedosPie") or nombre.begins_with("PuntaPie"):pie+=w
   normalizados=normalizados and absf(suma-1)<.001 and vertices[i].is_finite()
   if pie>.4:elegidos.append(i)
  verificar(normalizados,"pesos normalizados y enlaces válidos sin vértices no finitos")
  var paso:=maxi(1,elegidos.size()/250)
  for k in range(0,elegidos.size(),paso):
   var i: int=elegidos[k];var enlaces: Array[Dictionary]=[]
   for j in cantidad:
    var w: float=pesos[i*cantidad+j]
    if w>.00001:
     var enlace: int=huesos[i*cantidad+j]
     enlaces.append({"hueso":indice_hueso(esqueleto,malla.skin,enlace),"inversa":malla.skin.get_bind_pose(enlace),"peso":w})
   resultado.append({"punto":vertices[i],"enlaces":enlaces})
 return resultado
func apoyo(s: Skeleton3D,muestras: Array[Dictionary]) -> float:
 var minimo:=INF
 for muestra: Dictionary in muestras:
  var p:=Vector3.ZERO
  for enlace: Dictionary in muestra.enlaces:p+=(s.get_bone_global_pose(enlace.hueso)*enlace.inversa*muestra.punto)*float(enlace.peso)
  minimo=minf(minimo,s.to_global(p).y)
 return minimo
func correr() -> void:
 var g:=root.get_node("Guardado");g.automatico=false;g.nombre_protagonista="Prueba";g.primera_vision_completada=true;g.origen_kharzun=true;Sonido.silencio=true;root.get_node("Interfaz").establecer_en_menu_principal(true)
 var sala:=Node3D.new();root.add_child(sala)
 for id: String in ["veterano","forjador"]:
  var npc: Node3D=load("res://personajes/modelos/kharzun_recibidos/"+id+".tscn").instantiate();sala.add_child(npc);npc.set_process(false);npc.ajustar_relieve=false
  var s: Skeleton3D=npc.esqueleto
  verificar(s.get_bone_count()>=50,"esqueleto con dedos recibido "+id)
  var muestras:=muestras_pies(npc)
  var clips: Array[StringName]=[&"Reposo",&"Caminar",&"Correr"]
  if id=="veterano":clips.append(&"Ataque");clips.append(npc.clip_conversacion)
  for nombre: StringName in clips:
   verificar(npc.animador.has_animation(nombre),"clip disponible "+id+"/"+str(nombre))
   var minima:=INF;var maxima:=-INF;var valido:=true
   npc.animador.play(nombre,0)
   for k in 45:
    npc.animador.seek(npc.animador.get_animation(nombre).length*k/44.0,true)
    s.force_update_all_bone_transforms()
    var bajo:=apoyo(s,muestras)
    minima=minf(minima,bajo);maxima=maxf(maxima,bajo)
    for i in s.get_bone_count():valido=valido and s.get_bone_global_pose(i).origin.is_finite()
   verificar(valido,"articulaciones finitas "+id+"/"+str(nombre))
   verificar(minima>-.025 and maxima<.10,"apoyo conservado "+id+"/"+str(nombre)+" rango="+str(Vector2(minima,maxima)))
  if id=="veterano":
   npc.restaurar_pose();npc.animar_conversacion(true);npc._process(0);verificar(npc.clip_actual==npc.clip_conversacion,"gesto recibido de conversación")
  npc.queue_free();await cuadros(8)
 sala.queue_free();await cuadros(12)
 change_scene_to_file("res://mundo/kharzun/kharzun.tscn");await scene_changed
 var ciudad:=current_scene;ciudad.continuacion.automatico=false;ciudad.vida_del_distrito.automatico=false;await cuadros(25)
 verificar(ciudad.duelos[2].figura.get_meta("modelo_recibido")=="VeteranoDeGuerra","el Veterano narrativo y de duelo conserva el mismo puesto")
 verificar(ciudad.forjador.figura.get_meta("modelo_recibido")=="Forjador","forjador recibido dentro de la cámara seca")
 verificar(ciudad.jugador.progreso.nivel==1,"prólogo conserva nivel 1")
 current_scene=null;ciudad.queue_free();await cuadros(20)
 print("NPCS_RECIBIDOS_FINAL controles=",controles," fallos=",fallos);quit(fallos)
