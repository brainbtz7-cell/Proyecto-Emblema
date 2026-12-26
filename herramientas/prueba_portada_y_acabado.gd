extends SceneTree
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
 controles+=1
 if not ok:fallos+=1
 print("ACABADO: ",texto," = ",ok)
func correr() -> void:
 root.get_node("Guardado").automatico=false;Sonido.silencio=true
 var fondo: TextureRect=load("res://interfaz/menu/fondo_cueva.gd").new();fondo.ajustes=fondo.ajustes.duplicate(true);root.add_child(fondo);fondo.set_process(false)
 verificar(fondo.ajustes.ancho_logo==700 and fondo.ajustes.opacidad_logo<.6,"logo reducido y atenuado")
 for t: float in [0.,1.,4.9,7.5,9.9,12.5]:verificar(is_zero_approx(fondo.envolvente_corriente(t)),"agua en descanso a "+str(t))
 for t: float in [6.,11.,16.]:verificar(fondo.envolvente_corriente(t)>.8,"corriente periódica a "+str(t))
 fondo.avanzar_animacion(4.9);verificar(fondo.burbujas.puntos.is_empty(),"sin burbujas antes del primer disparo")
 for i in 3:
  fondo.ajustes.intervalos_burbujas=Vector3(100,100,100);fondo.ajustes.intervalos_burbujas[i]=[5.,7.,8.][i]
  fondo.tiempo=[5.8,7.8,8.8][i];fondo._actualizar_burbujas()
  verificar(fondo.burbujas.puntos.size()==fondo.ajustes.burbujas_por_grupo,"respiradero independiente "+str(i))
  var x: float=fondo.burbujas.puntos[0].x/maxf(1,fondo.size.x)
  verificar(absf(x-fondo.ajustes.focos_burbujas[i].x)<.035,"respiradero en su zona de pantalla "+str(i))
 fondo.queue_free();await process_frame
 var ciudad:=Node3D.new();root.add_child(ciudad)
 var material: ShaderMaterial=load("res://mundo/kharzun/construccion_kharzun.gd").material(Color("815338"))
 var pieza: MeshInstance3D=load("res://mundo/kharzun/construccion_kharzun.gd").bloque(ciudad,"Edificio",Vector3(1,2,3),Vector3(10,6,8),material)
 var fisica: CollisionShape3D=pieza.get_child(0).get_child(0);var tamano: Vector3=fisica.shape.size
 load("res://mundo/kharzun/acabado_visual.gd").aplicar(ciudad,{"arcilla":material})
 verificar(fisica.shape.size==tamano and pieza.position==Vector3(1,2,3),"dimensiones, ubicación y colisión conservadas")
 verificar(pieza.layers==1 and pieza.mesh is ArrayMesh and pieza.mesh.get_aabb().size.is_equal_approx(Vector3(10,6,8)),"bisel ocupa el volumen original")
 verificar(material.get_shader_parameter("detalle_activo") and material.get_shader_parameter("detalle_color")!=null,"material mineral preparado sin importar el mundo")
 ciudad.queue_free();await process_frame
 print("ACABADO_FINAL controles=",controles," fallos=",fallos);quit(fallos)
