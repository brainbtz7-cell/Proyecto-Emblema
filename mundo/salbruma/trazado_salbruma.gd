class_name TrazadoSalbruma
extends RefCounted
## Trazado de trabajo del recorte de Salbruma. X crece hacia el este, Z hacia el sur.
## Las coordenadas están en metros y se usan para el relieve, los senderos y el plano.

const LLEGADA := Vector2(-35,33)
const BAJIOS := Vector2(12,25)
const PUERTO := Vector2(74.0, 29.0)
const CALETA := Vector2(147,-2)
const MARISMAS := Vector2(-67,-38)
const PUENTE_MARISMAS_SUR := Vector2(-64,-27)
const PUENTE_MARISMAS_NORTE := Vector2(-70,-49)
const EMBOSCADA := Vector2(20,-3)
const CAMPAMENTO := Vector2(139,-28)
const BASTION := Vector2(116,-55)
const RESCATE := BASTION
const ULTIMA_MAREA := BASTION
## Segundo pueblo costero, río arriba, pegado a la orilla del lado de Salbruma.
const PUERTO_ALBOR := Vector2(0,-142)
const RECINTO_ALBOR := Rect2(-38,-161,72,38)
## Cayo de Salcristal: isla en el río, separada de las orillas, del lado de Salbruma.
const CAYO := Vector2(20,-103)
## Semiejes de la isla ampliada; permanece separada de las dos orillas del río.
const EXTENSION_CAYO := Vector2(14.5,10.0)
const MUELLE_ALBOR := Vector2(26,-134)
const MUELLE_CAYO := Vector2(18,-110)
const RECONOCIMIENTO_JUNCO := Vector2(74, 14)
## Coordenada técnica de un recorte independiente; no es su posición en la geografía canónica.
const RECORTE_RENEGADOS := Vector2(700, 0)
const NOMBRES_ETAPAS_ANTERIORES := ["Caleta · Redes abandonadas","Caleta · Estacas de control","Caleta · Mirador de la caleta","Campamento del Reflujo","Bastión · Umbral inundado","Bastión · Corredor de compuertas","Bastión · Patio de acopio","Bastión · Recinto de cautiverio","Bastión · Núcleo de mando"]
const NOMBRES_ETAPAS := ["Bastión Sumergido"]

static func en_refugio(p: Vector2) -> bool:
	return etapa_en(p)>=0

static func etapa_en(p: Vector2) -> int:
	for i in NOMBRES_ETAPAS.size():
		if p.distance_to(RECORTE_RENEGADOS+Vector2(360*i,0))<65: return i
	return -1
## Entrada de la gruta olvidada, junto al Sendero de los Faros.
const GRUTA := Vector2(-145,-112)
## Sendero de los Faros: a tres cuartos del viaje de Junco a Albor.
const FAROS := Vector2(-110,-108)

## Anclas del esquema aprobado; posiciones regionales, no coordenadas de los recintos aislados.
const BOTE_BASTION := Vector2(111,33.5)
const PRADERAS := Vector2(-80,-166)
const BARDO := Vector2(-78,-163)
const PASO_MONTANA := Vector2(-155,-174)
## Símbolo geográfico; los cuatro sectores utilizan recintos técnicos aislados.
const RISCABRUNA := Vector2(-165,-190)
const COFRE_BAJIOS := Vector2(-14,41)
const COFRE_MARISMAS := Vector2(-59,-56)
const CAMINO: Array[Vector2] = [LLEGADA,Vector2(-24,31),Vector2(-9,29),Vector2(3,27),Vector2(4,25),BAJIOS,Vector2(24,25),Vector2(28,25),Vector2(40,28),Vector2(54,34),PUERTO,Vector2(89,27)]
const RIBERA: Array[Vector2] = [PUERTO,Vector2(89,27),Vector2(100,27),Vector2(111,27),BOTE_BASTION]
## El desvío nace antes del acceso único de Junco, para no atravesar su cierre rocoso.
const HACIA_MARISMAS: Array[Vector2] = [Vector2(44,34),Vector2(40,20),Vector2(20,12),Vector2(0,1),Vector2(-20,-9),Vector2(-40,-19),PUENTE_MARISMAS_SUR,MARISMAS,PUENTE_MARISMAS_NORTE]
const HACIA_ALBOR: Array[Vector2] = [PUENTE_MARISMAS_NORTE,Vector2(-90,-62),Vector2(-110,-80),Vector2(-119,-99),FAROS,Vector2(-88,-120),Vector2(-60,-130),Vector2(-30,-135),Vector2(-14,-140),PUERTO_ALBOR,Vector2(9,-142)]
const DESVIO_GRUTA: Array[Vector2] = [Vector2(-119,-99),Vector2(-133,-103),Vector2(-145,-106),GRUTA,GRUTA+Vector2(0,-11)]
const HACIA_MONTANA: Array[Vector2] = [Vector2(0,-158),Vector2(-20,-168),Vector2(-43,-166),Vector2(-60,-166),PRADERAS,Vector2(-102,-166),Vector2(-130,-172),PASO_MONTANA]
const ARROYO: Array[Vector2] = [Vector2(-111,-78),Vector2(-94,-65),Vector2(-82,-57),MARISMAS,Vector2(-50,-29),Vector2(-33,-23),Vector2(-15,-18),Vector2(13,-12),Vector2(43,-9),Vector2(70,-7),Vector2(123,-12)]
const INVESTIGACION: Array[Vector2] = [Vector2(20,12),Vector2(22,6),EMBOSCADA]
## Centro del cauce: curva amplia en la ribera oriental del recorrido civil.
const CAUCE: Array[Vector2] = [Vector2(-5,-245),Vector2(0,-190),Vector2(28,-155),Vector2(36,-140),Vector2(22,-115),Vector2(35,-95),Vector2(75,-75),Vector2(103,-55),Vector2(120,-25),Vector2(126,0),Vector2(119,29),Vector2(117,70),Vector2(122,220)]

static func x_del_rio(z: float) -> float:
	for i in range(1,CAUCE.size()):
		if z<=CAUCE[i].y: return lerpf(CAUCE[i-1].x,CAUCE[i].x,inverse_lerp(CAUCE[i-1].y,CAUCE[i].y,z))
	return CAUCE[-1].x

static func peso_de_marisma(punto: Vector2) -> float:
	var valle := ((punto-MARISMAS)/Vector2(46,32)).length()
	return 1.0-smoothstep(.38,1.0,valle)

## Arena en costa baja; el humedal conserva su vegetación propia.
static func peso_costero(punto: Vector2, altura: float) -> float:
	return (1.0 - smoothstep(1.3, 3.8, altura)) * (1.0 - peso_de_marisma(punto))


static func distancia_a_camino(punto: Vector2) -> float:
	var caminos_principales := minf(
		distancia_a_tramo(punto, CAMINO),
		minf(distancia_a_tramo(punto, RIBERA), distancia_a_tramo(punto, HACIA_MARISMAS))
	)
	caminos_principales = minf(caminos_principales, distancia_a_tramo(punto, HACIA_ALBOR))
	caminos_principales = minf(caminos_principales, distancia_a_tramo(punto, DESVIO_GRUTA))
	caminos_principales = minf(caminos_principales, distancia_a_tramo(punto, HACIA_MONTANA))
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
	if ((posicion - CAYO) / (EXTENSION_CAYO+Vector2(2,2))).length_squared() < 1.0:
		return "Cayo de Salcristal"
	if posicion.x < -38 and posicion.y < -151:
		return "Paso de los Vientos" if posicion.x < -132 else "Praderas de Piedra"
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
	if posicion.x < -25.0 and posicion.y>15:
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
	return distancia_a_tramo(p,CAUCE)

## Conserva los desplazamientos internos de los diseños ya colocados.
static func albor_desde_anterior(p: Vector2) -> Vector2:
	return p + PUERTO_ALBOR-Vector2(84,-161)

static func cayo_desde_anterior(p: Vector2) -> Vector2:
	var relativo := p-Vector2(112,-186)
	return CAYO+Vector2(relativo.x,-relativo.y)
