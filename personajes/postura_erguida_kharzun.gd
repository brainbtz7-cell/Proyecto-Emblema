extends RefCounted
## Extiende las rodillas de la pose de reposo conservando el apoyo de ambos pies.
const LADOS := ["Derecho", "Izquierdo"]

static func aplicar(esqueleto: Skeleton3D, huesos: Dictionary,
		reposos: Dictionary[int,Transform3D], frente: Vector3, peso: float) -> void:
	if not huesos.has("Pelvis") or peso <= .001:
		return
	var pelvis: int = huesos["Pelvis"]
	var elevaciones: Array[float] = []
	var caderas: Array[Vector3] = []
	var apoyos: Array[Vector3] = []
	for lado: String in LADOS:
		var muslo: int = huesos["Muslo"+lado]
		var pierna: int = huesos["Pierna"+lado]
		var pie: int = huesos["Pie"+lado]
		var cadera := esqueleto.to_global(esqueleto.get_bone_global_pose(muslo).origin)
		var apoyo := esqueleto.to_global(esqueleto.get_bone_global_pose(pie).origin)
		apoyos.append(apoyo)
		caderas.append(cadera)
		var reposo_muslo := esqueleto.to_global(reposos[muslo].origin)
		var reposo_pierna := esqueleto.to_global(reposos[pierna].origin)
		var reposo_pie := esqueleto.to_global(reposos[pie].origin)
		var largo := reposo_muslo.distance_to(reposo_pierna)+reposo_pierna.distance_to(reposo_pie)-.003
		var separacion := (cadera-apoyo).slide(Vector3.UP).length_squared()
		elevaciones.append(sqrt(maxf(0,largo*largo-separacion))-(cadera.y-apoyo.y))
	var padre := esqueleto.get_bone_parent(pelvis)
	var base := esqueleto.global_basis
	if padre >= 0:
		base *= esqueleto.get_bone_global_pose(padre).basis
	var linea := (caderas[0]-caderas[1]).slide(Vector3.UP)
	if linea.length_squared() > .002:
		# Reparte la diferencia de apoyo entre ambas caderas, sin arrastrar un pie.
		var inclinacion := clampf((elevaciones[0]-elevaciones[1])/linea.length(),-.13,.13)
		var eje := base.inverse()*linea.normalized().cross(Vector3.UP)
		var pose := esqueleto.get_bone_pose_rotation(pelvis)
		esqueleto.set_bone_pose_rotation(pelvis,Quaternion(eje.normalized(),inclinacion*peso)*pose)
	var ajuste := (elevaciones[0]+elevaciones[1])*.5
	var origen := esqueleto.get_bone_pose_position(pelvis)
	origen += base.inverse()*(Vector3.UP*clampf(ajuste,-.18,.23)*peso)
	esqueleto.set_bone_pose_position(pelvis,origen)
	for i in LADOS.size():
		var lado: String = LADOS[i]
		var muslo: int = huesos["Muslo"+lado]
		var pierna: int = huesos["Pierna"+lado]
		var pie: int = huesos["Pie"+lado]
		var rotaciones := [esqueleto.get_bone_pose_rotation(muslo),
			esqueleto.get_bone_pose_rotation(pierna), esqueleto.get_bone_pose_rotation(pie)]
		IKDeDosHuesos.resolver(esqueleto,reposos,muslo,pierna,pie,apoyos[i],frente,true)
		for j in 3:
			var hueso: int = [muslo,pierna,pie][j]
			var anterior: Quaternion = rotaciones[j]
			esqueleto.set_bone_pose_rotation(hueso,anterior.slerp(esqueleto.get_bone_pose_rotation(hueso),peso))
