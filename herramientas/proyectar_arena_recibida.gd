extends SceneTree
const PROYECCION := "shader_type spatial; render_mode unshaded, fog_disabled; uniform sampler2D color_original : source_color; uniform sampler2D normal_original : hint_normal; uniform bool normales=false; varying vec3 n; varying vec3 t; varying vec3 b; void vertex(){n=normalize(MODEL_NORMAL_MATRIX*NORMAL);t=normalize(MODEL_NORMAL_MATRIX*TANGENT);b=normalize(MODEL_NORMAL_MATRIX*BINORMAL);} void fragment(){ if(normales){vec3 d=texture(normal_original,UV).xyz*2.0-1.0;vec3 v=normalize(t*d.x+b*d.y+n*d.z);ALBEDO=vec3(v.x,v.z,v.y)*.5+.5;}else{ALBEDO=texture(color_original,UV).rgb;} }"
func _initialize() -> void: correr.call_deferred()
func correr() -> void:
 root.get_node("Guardado").automatico=false;root.get_node("Interfaz").visible=false
 root.size=Vector2i(1024,1024);root.get_node("Pixelado").alto_interno=8640
 var mundo:=Node3D.new();root.add_child(mundo)
 var figura: Node3D=load("res://mundo/costa/recibidos/arena_1.scn").instantiate();mundo.add_child(figura)
 var material:=ShaderMaterial.new();material.shader=Shader.new();material.shader.code=PROYECCION
 for m: MeshInstance3D in figura.find_children("*","MeshInstance3D",true,false):
  var original:=m.mesh.surface_get_material(0) as StandardMaterial3D
  material.set_shader_parameter("color_original",original.albedo_texture)
  material.set_shader_parameter("normal_original",original.normal_texture)
  m.material_override=material
 var camara:=Camera3D.new();camara.projection=Camera3D.PROJECTION_ORTHOGONAL;camara.size=1.32;camara.position=Vector3(0,3,0);mundo.add_child(camara);camara.look_at(Vector3.ZERO,Vector3.FORWARD);camara.make_current()
 for canal: String in ["color","normal"]:
  material.set_shader_parameter("normales",canal=="normal")
  for i in 12:await process_frame
  await RenderingServer.frame_post_draw
  var imagen:=root.get_texture().get_image()
  if canal=="normal":imagen.srgb_to_linear()
  imagen.generate_mipmaps()
  var tipo:=Image.COMPRESS_SOURCE_SRGB if canal=="color" else Image.COMPRESS_SOURCE_NORMAL
  imagen.compress(Image.COMPRESS_S3TC,tipo)
  var recurso:=ImageTexture.create_from_image(imagen)
  ResourceSaver.save(recurso,"res://mundo/costa/recibidos/arena_"+canal+".res",ResourceSaver.FLAG_COMPRESS)
 print("ARENA_PROYECTADA_FINAL");quit()
