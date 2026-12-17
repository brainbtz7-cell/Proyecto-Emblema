@tool
class_name TerrenoSalbruma
extends Terreno
## Recorte de Salbruma con el cauce, el poblado y los humedales.

const TRAZADO := preload("res://mundo/salbruma/trazado_salbruma.gd")

var _mascara := PackedByteArray()


func generar() -> void:
	var listo:=_obtener_preparado()
	if listo!=null and listo.extras.get("camino",PackedByteArray()).size()==(celdas+1)*(celdas+1):_mascara=listo.extras.camino
	else:_mascara.resize((celdas + 1) * (celdas + 1))
	super.generar()
	var imagen := Image.create_from_data(celdas + 1, celdas + 1, false, Image.FORMAT_R8, _mascara)
	if material is ShaderMaterial:
		material.set_shader_parameter(&"mascara_camino", ImageTexture.create_from_image(imagen))
		var costa: Image
		if preparado_en_uso and listo.extras.get("costa",PackedByteArray()).size()==(celdas+1)*(celdas+1):
			costa=Image.create_from_data(celdas+1,celdas+1,false,Image.FORMAT_R8,listo.extras.costa)
		else:
			costa=Image.create(celdas + 1, celdas + 1, false, Image.FORMAT_R8)
			for j in celdas + 1:
				for i in celdas + 1:
					var p := Vector2(i, j) / float(celdas) * tamano - Vector2.ONE * tamano * .5
					var altura := altura_en(p.x + global_position.x, p.y + global_position.z)
					costa.set_pixel(i, j, Color(TRAZADO.peso_costero(p, altura), 0, 0))
		material.set_shader_parameter(&"mascara_costa", ImageTexture.create_from_image(costa))
		material.set_shader_parameter(&"dibujar_costa", true)


func admite_vegetacion(lugar: Vector2) -> bool:
	var punto := lugar - Vector2(global_position.x, global_position.z)
	return TRAZADO.distancia_a_camino(punto) > 4.7


## La misma cobertura que usa el suelo para pintar los senderos.
func cobertura_de_camino(lugar: Vector2) -> float:
	var punto := lugar - Vector2(global_position.x, global_position.z)
	var celda := ((punto / tamano + Vector2.ONE * 0.5) * float(celdas)).clamp(Vector2.ZERO, Vector2.ONE * (float(celdas) - 0.001))
	var i := int(celda.x)
	var j := int(celda.y)
	var fila := j * (celdas + 1) + i
	var siguiente := fila + celdas + 1
	var cerca := lerpf(_mascara[fila], _mascara[fila + 1], celda.x - i)
	var lejos := lerpf(_mascara[siguiente], _mascara[siguiente + 1], celda.x - i)
	return lerpf(cerca, lejos, celda.y - j) / 255.0


func _calcular_altura(ruido: FastNoiseLite,x: float,z: float) -> float:
	var p := Vector2(x,z)
	var detalle := ruido.get_noise_2d(x,z)
	var traza := 1.0-smoothstep(1.25,3.1,TRAZADO.distancia_a_camino(p))
	_guardar_traza(p,traza)
	var h := 2.2+detalle*.7
	h += 16*_loma(p,Vector2(-150,-25),Vector2(30,40))
	h += 22*_loma(p,Vector2(-168,-127),Vector2(25,44))
	h += 13*_loma(p,Vector2(-70,80),Vector2(70,22))
	h += 12*_loma(p,Vector2(177,-15),Vector2(23,70))
	h = lerpf(h,1.2+detalle*.2,TRAZADO.peso_de_marisma(p))
	var local := p-TRAZADO.MARISMAS
	for centro: Vector2 in [Vector2(-14,0),Vector2(14,-4),Vector2(-4,-15)]:
		h = lerpf(h,-.72+detalle*.1,_zona(local,centro,Vector2(16,10)))
	# Los cauces finos conectan el humedal sin cortar el primer camino en una gran V.
	var arroyo := TRAZADO.distancia_a_tramo(p,TRAZADO.ARROYO)
	h = lerpf(-.55,h,smoothstep(1.0,4.0,arroyo))
	h = _nivelar(p,h,TRAZADO.CAMINO,1.65,3,7)
	h = lerpf(h,-.35,_zona(p,Vector2(16,25),Vector2(11,4)))
	h = _nivelar(p,h,TRAZADO.HACIA_MARISMAS,1.5,2,5)
	# La pasarela atraviesa agua visible entre ambas entradas del humedal.
	if absf(local.x)<8 and absf(local.y)<8: h = lerpf(h,-.55,1-smoothstep(5,8,absf(local.x)))
	h = _paso_hacia_albor(p,h,detalle)
	h = _nivelar(p,h,TRAZADO.DESVIO_GRUTA,4,3,8)
	var ciudad := ((p-TRAZADO.PUERTO_ALBOR-Vector2(-6,0)).abs()-Vector2(32,19)).max(Vector2.ZERO).length()
	var albor := 1.0-smoothstep(0,16,ciudad)
	h = lerpf(h,2.0+detalle*.08,albor)
	var junco := _zona(p,TRAZADO.PUERTO,Vector2(29,20))
	h = lerpf(h,1.66+detalle*.08,junco)
	var gruta := ((p-TRAZADO.GRUTA-Vector2(0,-4)).abs()-Vector2(3.5,8)).max(Vector2.ZERO).length()
	h = lerpf(h,4.0,1-smoothstep(0,4,gruta))
	# Cresta visible entre costa y montaña: la conexión transitable entra desde Albor.
	var cresta := (1-smoothstep(2,7,absf(z+150)))*(1-smoothstep(-44,-38,x))
	if cresta>0: h = maxf(h,cresta*13)
	var medida := TRAZADO.distancia_y_avance(p,TRAZADO.HACIA_MONTANA)
	var nivel_montana := 2.0+minf(medida.y*.045,7.0)
	h = lerpf(h,nivel_montana,1-smoothstep(3,9,medida.x))
	var isla := _cayo(p,detalle)
	if isla>-10: return isla
	var distancia := TRAZADO.distancia_al_rio(p)-14.0
	var ensanche := (((p-TRAZADO.CAYO)/Vector2(31,23)).length()-1)*20
	distancia = minf(distancia,ensanche)+detalle*.7
	if distancia<0:h=lerpf(-5.6,0,smoothstep(-12,0,distancia))
	else:h *= smoothstep(0,lerpf(12,4,maxf(albor,junco)),distancia)
	return preload("res://mundo/albor/geografia_compartida.gd").altura(p,h)

func _nivelar(p: Vector2,h: float,camino: Array[Vector2],nivel: float,interior: float,exterior: float) -> float:
	return lerpf(h,nivel,1-smoothstep(interior,exterior,TRAZADO.distancia_a_tramo(p,camino)))

func _paso_hacia_albor(p: Vector2,h: float,detalle: float) -> float:
	var medida := TRAZADO.distancia_y_avance(p,TRAZADO.HACIA_ALBOR)
	var largo := 0.0
	for i in range(1,TRAZADO.HACIA_ALBOR.size()): largo += TRAZADO.HACIA_ALBOR[i-1].distance_to(TRAZADO.HACIA_ALBOR[i])
	var subida := 1.5+medida.y*.055
	var bajada := 2.0+maxf(0,largo-45-medida.y)*.055
	return lerpf(h,minf(subida,bajada)+detalle*.04,1-smoothstep(3,10,medida.x))

func _cayo(punto: Vector2, detalle: float) -> float:
	var forma := ((punto - TRAZADO.CAYO) / TRAZADO.EXTENSION_CAYO).length() + detalle * 0.08
	if forma > 1.25:
		return -10.0
	var tierra := 1.0 - smoothstep(0.55, 1.0, forma)
	var lomo := 1.4 * (1.0 - smoothstep(0.0, 0.6, forma))
	return lerpf(-5.6, 0.0, smoothstep(1.25, 1.0, forma)) + tierra * (0.7 + lomo + detalle * 0.2)


func _loma(punto: Vector2, centro: Vector2, extension: Vector2) -> float:
	return exp(-((punto - centro) / extension).length_squared() * 1.65)


func _zona(punto: Vector2, centro: Vector2, extension: Vector2) -> float:
	return 1.0 - smoothstep(0.40, 1.0, ((punto - centro) / extension).length())


func _guardar_traza(punto: Vector2, peso: float) -> void:
	var celda := ((punto / tamano + Vector2.ONE * 0.5) * float(celdas)).round()
	var indice := int(celda.y) * (celdas + 1) + int(celda.x)
	_mascara[indice] = int(peso * 255.0)

func _obtener_preparado() -> Resource:
	var datos:=super._obtener_preparado()
	var ruta:="res://mundo/albor/geografia_compartida.gd"
	if datos==null or datos.fuentes.get(ruta,"")!=preload("res://mundo/geometria_terreno_preparada.gd").huella_fuente(ruta):return null
	return datos
