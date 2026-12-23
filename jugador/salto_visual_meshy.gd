extends RefCounted
## Sigue la velocidad física; no mueve el CharacterBody ni suma el desplazamiento del FBX.
var fase:=0.0
var activo:=false
var llegada:=0.0
var impulso:=1.0
var referencia_caida:=1.0
func iniciar(velocidad_inicial: float,caida: float,perfil: Resource) -> void:
	activo=true;llegada=0;impulso=maxf(.1,velocidad_inicial);referencia_caida=maxf(.1,caida);fase=perfil.fases_salto.x
func aterrizar(perfil: Resource) -> void:
	if activo:llegada=perfil.recuperacion_salto;fase=perfil.fases_salto.z
func cancelar() -> void:activo=false;llegada=0
func actualizar(delta: float,velocidad_vertical: float,en_suelo: bool,nadando: bool,perfil: Resource) -> bool:
	if nadando:cancelar();return false
	if en_suelo:
		if llegada<=0:cancelar();return false
		llegada=maxf(0,llegada-delta)
		fase=lerpf(perfil.fases_salto.z,1,1-llegada/maxf(.001,perfil.recuperacion_salto))
		return true
	if not activo:iniciar(maxf(1,velocidad_vertical),perfil.velocidades_salto_sin_controlador.y,perfil);fase=perfil.fases_salto.y
	var destino: float=lerpf(perfil.fases_salto.x,perfil.fases_salto.y,1-clampf(velocidad_vertical/impulso,0,1)) if velocidad_vertical>=0 else lerpf(perfil.fases_salto.y,perfil.fases_salto.z,clampf(-velocidad_vertical/referencia_caida,0,1))
	fase=move_toward(fase,destino,maxf(0,delta)*perfil.respuesta_fase_salto)
	return true
func quitar_altura_del_clip(clip: Animation,esqueleto: Skeleton3D) -> void:
	var pelvis:=esqueleto.find_bone("Pelvis")
	var padre:=esqueleto.get_bone_parent(pelvis)
	var conversion:=esqueleto.get_bone_global_rest(padre) if padre>=0 else Transform3D.IDENTITY
	var altura:=esqueleto.get_bone_global_rest(pelvis).origin.y
	for pista in clip.get_track_count():
		var ruta:=clip.track_get_path(pista)
		if clip.track_get_type(pista)!=Animation.TYPE_POSITION_3D or ruta.get_subname_count()==0 or ruta.get_subname(0)!="Pelvis":continue
		for llave in clip.track_get_key_count(pista):
			var valor: Vector3=conversion*clip.track_get_key_value(pista,llave)
			# Retiene la flexión de rodillas al apoyar; solo elimina la elevación de vuelo.
			valor.y=minf(valor.y,altura)
			clip.track_set_key_value(pista,llave,conversion.affine_inverse()*valor)
