extends RefCounted
## Perfiles físicos precalculados; nunca se recorren las caras de las mallas al jugar.
const DATOS := preload("res://mundo/costa/recibidos/superficies.res")
static func altura(id: String,p: Vector2) -> float:
 var datos: Dictionary=DATOS.get_meta(id)
 var caja: AABB=datos.caja;var lado: int=datos.lado
 var uv:=((p-Vector2(caja.position.x,caja.position.z))/Vector2(caja.size.x,caja.size.z)*(lado-1)).clamp(Vector2.ZERO,Vector2.ONE*(lado-1.001))
 var x:=int(uv.x);var z:=int(uv.y);var alturas: PackedFloat32Array=datos.alturas
 return lerpf(lerpf(alturas[z*lado+x],alturas[z*lado+x+1],uv.x-x),lerpf(alturas[(z+1)*lado+x],alturas[(z+1)*lado+x+1],uv.x-x),uv.y-z)
