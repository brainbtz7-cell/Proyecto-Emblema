extends RefCounted
## Gradas continuas: una malla y una colisión; pasillo oeste despejado.
## El volumen envolvente abarca el hueco de arena, pero la malla no tapa a los luchadores.
static func construir(padre: Node3D,material: Material,niveles:=6) -> MeshInstance3D:
	var superficie:=SurfaceTool.new();superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	for nivel in niveles:
		var dentro:=12.3+nivel*.8;var fuera:=dentro+1.0;var alto:=.3+nivel*.45
		for i in 64:
			var a:=TAU*i/64;var b:=TAU*(i+1)/64
			if absf(wrapf((a+b)*.5-PI,-PI,PI))<.30:continue
			var puntos: Array[Vector3]=[]
			for y in [0.0,alto]:
				for par: Vector2 in [Vector2(dentro,a),Vector2(fuera,a),Vector2(fuera,b),Vector2(dentro,b)]:puntos.append(Vector3(cos(par.y)*par.x,y,sin(par.y)*par.x))
			for cara: Array in [[4,5,6,7],[0,1,5,4],[1,2,6,5],[2,3,7,6],[3,0,4,7]]:
				for indice in [0,1,2,0,2,3]:superficie.add_vertex(puntos[cara[indice]])
	superficie.generate_normals()
	var malla:=MeshInstance3D.new();malla.name="GradasAmpliadas";malla.set_meta("conservar_en_combate",true);malla.mesh=superficie.commit();malla.material_override=material;padre.add_child(malla);malla.create_trimesh_collision()
	return malla
static func espectadores(padre: Node3D) -> void:
	var modelo:=load("res://personajes/modelos/klaimyr/bandido_robusto_jugable.tscn") as PackedScene
	var grupo:=Node3D.new();grupo.name="Espectadores";padre.add_child(grupo)
	var angulos: Array[float]=[.4,1.1,1.9,4.2,5.0,5.8]
	for i in angulos.size():
		var actor:=modelo.instantiate() as Node3D;actor.name="Espectador%02d"%i;grupo.add_child(actor);actor.set_process(false)
		actor.position=Vector3(cos(angulos[i])*16.8,2.55,sin(angulos[i])*16.8)
		actor.scale=Vector3.ONE*(.86+.045*(i%3));actor.look_at(padre.to_global(Vector3(0,2.55,0)))
