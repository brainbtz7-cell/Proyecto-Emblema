class_name TrazadoSalbruma
extends RefCounted
## Trazado de trabajo del recorte de Salbruma. X crece hacia el este, Z hacia el sur.
## Las coordenadas están en metros y se usan para el relieve, los senderos y el plano.

const LLEGADA := Vector2(-137.0, 25.0)
const BAJIOS := Vector2(-29.0, 24.65)
const PUERTO := Vector2(74.0, 29.0)
const CALETA := Vector2(95.0, -57.0)
const MARISMAS := Vector2(-58.0, -88.0)
const PUENTE_MARISMAS_SUR := Vector2(-55.0, -77.0)
const PUENTE_MARISMAS_NORTE := Vector2(-61.0, -99.0)
const EMBOSCADA := Vector2(0.0, -48.0)
const CAMPAMENTO := Vector2(100,-82)
const BASTION := Vector2(65,-98)
const RESCATE := BASTION
const ULTIMA_MAREA := BASTION
## Segundo pueblo costero, río arriba, pegado a la orilla del lado de Salbruma.
const PUERTO_ALBOR := Vector2(0.0, -161.0)
const RECINTO_ALBOR := Rect2(-38,-180,72,38)
## Cayo de Salcristal: isla en el río, separada de las orillas, del lado de Salbruma.
const CAYO := Vector2(34.0, -120.0)
const MUELLE_ALBOR := Vector2(26.0, -153.0)
const MUELLE_CAYO := Vector2(30.0, -125.5)
const RECONOCIMIENTO_JUNCO := Vector2(74, 14)
## Coordenada técnica de un recorte independiente; no es su posición en la geografía canónica.
const RECORTE_RENEGADOS := Vector2(700, 0)
const NOMBRES_ETAPAS := ["Caleta · Redes abandonadas","Caleta · Estacas de control","Caleta · Mirador de la caleta","Campamento del Reflujo","Bastión · Umbral inundado","Bastión · Corredor de compuertas","Bastión · Patio de acopio","Bastión · Recinto de cautiverio","Bastión · Núcleo de mando"]

static func en_refugio(p: Vector2) -> bool:
	return etapa_en(p)>=0

static func etapa_en(p: Vector2) -> int:
	for i in NOMBRES_ETAPAS.size():
		if p.distance_to(RECORTE_RENEGADOS+Vector2(360*i,0))<65: return i
	return -1
## Entrada de la gruta olvidada, junto al Sendero de los Faros.
const GRUTA := Vector2(-54.0, -163.0)
## Sendero de los Faros: a tres cuartos del viaje de Junco a Albor.
const FAROS := Vector2(-32.0, -150.0)

const CAMINO: Array[Vector2] = [
	Vector2(-147, 27), LLEGADA, Vector2(-123, 24), Vector2(-108, 26),
	Vector2(-89, 34), Vector2(-70, 37), Vector2(-54, 34), Vector2(-41, 30),
	BAJIOS, Vector2(-16, 20), Vector2(0, 20), Vector2(16, 24),
	Vector2(34, 31), Vector2(54, 34), PUERTO, Vector2(89, 27),
]

const RIBERA: Array[Vector2] = [
	PUERTO, Vector2(76, 16), Vector2(78, 4), Vector2(83, -8),
	Vector2(89, -20), Vector2(94, -33), Vector2(92, -46), CALETA,
	Vector2(100, -64),
]

const HACIA_MARISMAS: Array[Vector2] = [
	Vector2(54, 34), Vector2(46, 26), Vector2(41, 13), Vector2(34, 4),
	Vector2(23, -3), Vector2(15, -13), Vector2(3, -27),
	Vector2(-14, -38), Vector2(-30, -50), Vector2(-40, -62), Vector2(-49, -71),
	PUENTE_MARISMAS_SUR, MARISMAS, PUENTE_MARISMAS_NORTE,
	Vector2(-55, -107), Vector2(-45, -114), Vector2(-33, -123),
]

## Rodea la loma por el oeste y entra por el sur de Albor, en la ribera occidental.
const HACIA_ALBOR: Array[Vector2] = [
	Vector2(-33, -123), Vector2(-48, -126), Vector2(-62, -137),
	Vector2(-63, -149), Vector2(-54, -154), Vector2(-44, -153),
	FAROS, Vector2(-20, -154), Vector2(-10, -160), PUERTO_ALBOR, Vector2(9,-161),
]
const DESVIO_GRUTA: Array[Vector2] = [Vector2(-54,-154),GRUTA,GRUTA+Vector2(0,-11)]

const ARROYO: Array[Vector2] = [
	Vector2(-77, -31), Vector2(-62, -19), Vector2(-51, -4), Vector2(-43, 11),
	Vector2(-36, 21), Vector2(-29, 23), Vector2(-19, 18), Vector2(-8, 10),
	Vector2(9, 8), Vector2(25, 4), Vector2(43, -7), Vector2(62, -15),
	Vector2(83, -24), Vector2(110, -23), Vector2(127, -23),
]

const INVESTIGACION: Array[Vector2] = [
	Vector2(3, -27), Vector2(5, -36), Vector2(3, -44), EMBOSCADA,
]



static func x_del_rio(z: float) -> float:
	# El cauce se acerca al centro de Salbruma al norte, se abre junto a
	# la caleta y vuelve hacia la ribera occidental al llegar al puerto.
	var anterior := 119.0 + 11.0 * sin((z + 66.0) * 0.038) - 9.0 * sin((z + 18.0) * 0.076)
	return anterior - 84.0 * smoothstep(70,120,-z)


static func peso_de_marisma(punto: Vector2) -> float:
	var valle := ((punto - MARISMAS) / Vector2(65.0, 56.0)).length()
	var entrada := ((punto - Vector2(-48, -69)) / Vector2(21.0, 24.0)).length()
	return maxf(1.0 - smoothstep(0.37, 1.0, valle), 0.87 * (1.0 - smoothstep(0.24, 1.0, entrada)))

## Arena en las tierras bajas costeras; preserva los juncales del humedal interior.
static func peso_costero(punto: Vector2, altura: float) -> float:
	return (1.0 - smoothstep(1.3, 3.8, altura)) * (1.0 - peso_de_marisma(punto))


static func distancia_a_camino(punto: Vector2) -> float:
	var caminos_principales := minf(
		distancia_a_tramo(punto, CAMINO),
		minf(distancia_a_tramo(punto, RIBERA), distancia_a_tramo(punto, HACIA_MARISMAS))
	)
	caminos_principales = minf(caminos_principales, distancia_a_tramo(punto, HACIA_ALBOR))
	caminos_principales = minf(caminos_principales, distancia_a_tramo(punto, DESVIO_GRUTA))
	return minf(caminos_principales, distancia_a_tramo(punto, INVESTIGACION))


static func distancia_a_tramo(punto: Vector2, tramo: Array[Vector2]) -> float:
	var distancia := INF
	for indice in range(1, tramo.size()):
		var cerca := Geometry2D.get_closest_point_to_segment(punto, tramo[indice - 1], tramo[indice])
		distancia = minf(distancia, cerca.distance_squared_to(punto))
	return sqrt(distancia)

## Comparte la ubicación mostrada por el mapa y las arenas.
static func nombre_en(posicion: Vector2, radio_albor := 28.0, margen_faros := 24.0) -> String:
	if en_refugio(posicion): return NOMBRES_ETAPAS[etapa_en(posicion)]
	if ((posicion - CAYO) / Vector2(15.0, 11.0)).length_squared() < 1.0:
		return "Cayo de Salcristal"
	if RECINTO_ALBOR.has_point(posicion) or posicion.distance_squared_to(PUERTO_ALBOR) < radio_albor * radio_albor:
		return "Puerto Albor"
	if posicion.distance_squared_to(PUERTO) < 32.0 * 32.0:
		return "Puerto Junco"
	if posicion.distance_squared_to(CALETA) < 23.0 * 23.0:
		return "Caleta de las Redes Rotas"
	if posicion.distance_squared_to(MARISMAS) < 29.0 * 29.0:
		return "Marismas del Caparazón"
	if distancia_a_tramo(posicion, HACIA_ALBOR) < margen_faros:
		return "Sendero de los Faros"
	if posicion.distance_squared_to(BAJIOS) < 34.0 * 34.0:
		return "Bajíos de Salbruma"
	if posicion.x < -103.0:
		return "Llegada a Salbruma"
	return "Tierras de Salbruma"

## Distancia al tramo (x) y metros recorridos sobre él hasta el punto más cercano (y).
static func distancia_y_avance(punto: Vector2, tramo: Array[Vector2]) -> Vector2:
	var mejor := INF
	var avance := 0.0
	var recorrido := 0.0
	for indice in range(1, tramo.size()):
		var a := tramo[indice - 1]
		var b := tramo[indice]
		var cerca := Geometry2D.get_closest_point_to_segment(punto, a, b)
		var distancia := cerca.distance_squared_to(punto)
		if distancia < mejor:
			mejor = distancia
			avance = recorrido + a.distance_to(cerca)
		recorrido += a.distance_to(b)
	return Vector2(sqrt(mejor), avance)

## Distancia real a la curva: mantiene ancho navegable incluso en el codo del río.
static func distancia_al_rio(p: Vector2) -> float:
	var horizontal := absf(p.x-x_del_rio(p.y))
	if p.y >= -65: return horizontal
	var distancia := INF
	var anterior := Vector2(x_del_rio(-240),-240)
	for z in range(-235,-44,5):
		var siguiente := Vector2(x_del_rio(z),z)
		var cerca := Geometry2D.get_closest_point_to_segment(p,anterior,siguiente)
		distancia = minf(distancia,p.distance_squared_to(cerca))
		anterior = siguiente
	return lerpf(horizontal,sqrt(distancia),smoothstep(65,85,-p.y))

## Conserva los desplazamientos internos de los diseños ya colocados.
static func albor_desde_anterior(p: Vector2) -> Vector2:
	return p + PUERTO_ALBOR-Vector2(84,-161)

static func cayo_desde_anterior(p: Vector2) -> Vector2:
	var relativo := p-Vector2(112,-186)
	return CAYO+Vector2(relativo.x,-relativo.y)
