extends Resource
## Bibliotecas por figura: conserva los agarres y los efectos del combate existente.
const FUENTES={"war_spear":["Cautious_Crouch_Walk_Forward",Vector2(.15,.72)],"trident":["Cautious_Crouch_Walk_Forward",Vector2(.12,.80)],"war_axe":["Attack",Vector2(.0,1.0)],"greatsword":["Charged_Slash",Vector2(.08,.86)],"mace_shield":["Charged_Upward_Slash",Vector2(.10,.70)],"scepter_shield":["Axe_Breathe_and_Look_Around",Vector2(.16,.22)],"shortsword_dagger":["Charged_Slash",Vector2(.12,.78)],"dual_daggers":["Double_Blade_Spin",Vector2(.20,.43)],"bow":["Draw_and_Shoot_from_Back",Vector2(.22,.63)]}
var preparada: Dictionary={}
func nombre(id: String,guardia: bool) -> StringName:return StringName("Equipo_"+id+("_guardia" if guardia else "_ataque"))
func preparar(f: Node3D,id: String) -> bool:
 if preparada.has(id):return true
 if not FUENTES.has(id):return false
 var origen: StringName=StringName(FUENTES[id][0])
 if not f.animador.has_animation(origen):return false
 for guardia: bool in [true,false]:
  var base_guardia: Animation=f.animador.get_animation(&"Axe_Breathe_and_Look_Around")
  var fuente: Animation=base_guardia if guardia else f.animador.get_animation(origen)
  var a:=Animation.new();a.length=f.perfil.periodo_guardia_equipo if guardia else 1.0;a.loop_mode=Animation.LOOP_LINEAR if guardia else Animation.LOOP_NONE
  var n:=ceili(a.length*30);var recorte: Vector2=FUENTES[id][1]
  for pista in fuente.get_track_count():
   var tipo:=fuente.track_get_type(pista)
   if not tipo in [Animation.TYPE_POSITION_3D,Animation.TYPE_ROTATION_3D,Animation.TYPE_SCALE_3D]:continue
   var ruta:=fuente.track_get_path(pista);var hueso:=str(ruta.get_subname(0)) if ruta.get_subname_count()>0 else "";var i: int=f.esqueleto.find_bone(hueso)
   var destino:=a.add_track(tipo);a.track_set_path(destino,ruta)
   for k in n+1:
    var t:=a.length*float(k)/n
    var instante: float=1.5+sin(TAU*t/a.length)*.035 if guardia else fuente.length*lerpf(recorte.x,recorte.y,t/a.length)
    var valor: Variant=fuente.position_track_interpolate(pista,instante) if tipo==Animation.TYPE_POSITION_3D else fuente.rotation_track_interpolate(pista,instante) if tipo==Animation.TYPE_ROTATION_3D else fuente.scale_track_interpolate(pista,instante)
    var inferior:=hueso=="Pelvis" or hueso.begins_with("Muslo") or hueso.begins_with("Pierna") or hueso.begins_with("Pie")
    if not guardia and id not in ["war_axe","greatsword","war_spear","trident"] and inferior:
     # Un giro acrobático no debe elevar al asesino: el tren inferior conserva su apoyo.
     for pista_base in base_guardia.get_track_count():
      if base_guardia.track_get_path(pista_base)==ruta and base_guardia.track_get_type(pista_base)==tipo:
       valor=base_guardia.position_track_interpolate(pista_base,1.5) if tipo==Animation.TYPE_POSITION_3D else base_guardia.rotation_track_interpolate(pista_base,1.5) if tipo==Animation.TYPE_ROTATION_3D else base_guardia.scale_track_interpolate(pista_base,1.5)
       break
    if i>=0:
     var reposo: Transform3D=f.esqueleto.get_bone_rest(i)
     if tipo==Animation.TYPE_ROTATION_3D:
      if hueso in ["Cabeza","Cuello"]:valor=reposo.basis.get_rotation_quaternion()
      elif hueso in ["Columna","ColumnaAlta","Torax"]:valor=reposo.basis.get_rotation_quaternion().slerp(valor,f.perfil.peso_torso_equipo).normalized()
      elif hueso=="Pelvis":valor=acotar_giro(f,i,valor)

    a.track_insert_key(destino,t,valor)
  var biblioteca: AnimationLibrary=f.animador.get_animation_library(&"");var clave:=nombre(id,guardia)
  if biblioteca.has_animation(clave):biblioteca.remove_animation(clave)
  biblioteca.add_animation(clave,a)
 preparada[id]=true
 return true

func acotar_giro(f: Node3D,i: int,giro: Quaternion) -> Quaternion:
 var s: Skeleton3D=f.esqueleto;var padre:=s.get_bone_parent(i)
 var conversion:=s.get_bone_global_rest(padre).basis if padre>=0 else Basis.IDENTITY
 var frente: Vector3=(conversion*Basis(giro)).z;frente.y=0
 var esperado:=s.get_bone_global_rest(i).basis.z;esperado.y=0
 if frente.length_squared()<.001 or esperado.length_squared()<.001:return giro
 var angulo:=esperado.normalized().signed_angle_to(frente.normalized(),Vector3.UP)
 var limitado:=clampf(angulo*f.perfil.peso_giro_equipo,-deg_to_rad(f.perfil.giro_maximo_equipo),deg_to_rad(f.perfil.giro_maximo_equipo))
 return (conversion.inverse()*Basis(Vector3.UP,limitado-angulo)*conversion*Basis(giro)).get_rotation_quaternion().normalized()
