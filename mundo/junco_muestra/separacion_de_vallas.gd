extends RefCounted
## Contrasta el tramo completo con cuerpo, galería, escalera y anexo, incluyendo giro y escala.
static func libre(casa: Node3D,a: Vector3,b: Vector3,margen := .65) -> bool:
	var planta: Vector2 = casa.get("planta") if casa.get("planta")!=null else Vector2(6.3,4.5)
	var p := casa.to_local(a)
	var q := casa.to_local(b)
	var tramo := Rect2(Vector2(minf(p.x,q.x),minf(p.z,q.z)),Vector2(absf(p.x-q.x),absf(p.z-q.z))).grow(margen)
	var huellas: Array[Rect2] = [Rect2(-planta.x/2-.45,-planta.y/2-.2,planta.x+.9,planta.y+2.95),Rect2(-1.65,planta.y/2+2.2,3.3,1.8)]
	if casa.has_meta("anexo") or casa.name=="CasaPrincipal":huellas.append(Rect2(planta.x/2,-planta.y/2-.2,3.6,planta.y+.4))
	for huella in huellas:
		if tramo.intersects(huella,true):return false
	return true
