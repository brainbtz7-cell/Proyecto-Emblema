extends Resource
## Semilla de las partículas; no modifica el azar de la luz ni el de la aventura.
@export var semilla := 13122026
## Frecuencia máxima de actualización de la animación. La imagen conserva su resolución.
@export_range(10,60,1) var cuadros_por_segundo := 30
## Acercamiento centrado del fondo; luz y contorno usan el mismo encuadre.
@export_range(1,1.5,.01) var acercamiento := 1.24
## Título ambiental independiente de las opciones; la roca lo oculta mediante su contorno.
@export var titulo_habilitado := true
@export var texto_titulo := "EMBLEMA"
## Imagen aprobada original y región con tinta: descarta únicamente los márgenes transparentes.
@export var imagen_titulo: Texture2D=preload("res://interfaz/menu/arte/emblema_metalico_aprobado.png")
@export var region_logo := Rect2(244,224,1730,290)
## Ancho sobre la ilustración original; se reduce automáticamente en pantallas estrechas.
@export_range(400,1500,10) var ancho_logo := 700.0
## Conserva el oro del original, atenuado para el entorno submarino.
@export_range(.1,1,.01) var opacidad_logo := .52
## Espacios visuales entre letras; el nombre original se conserva sin separadores.
@export_range(0,4,1) var espacios_entre_letras := 2
@export var fuente_titulo: Font=preload("res://interfaz/fuentes/cormorant_garamond.ttf")
## Centro del texto en la ilustración original, antes de acercamiento y recorte.
@export var centro_titulo := Vector2(.51,.215)
@export_range(80,240,1) var tamano_titulo := 134
## Fracción del ancho visible que puede ocupar el texto en pantallas estrechas.
@export_range(.6,.95,.01) var ancho_maximo_titulo := .88
## Limita la altura en formatos panorámicos para conservar el nombre dentro del encuadre.
@export_range(.15,.4,.01) var alto_maximo_titulo := .28
@export_range(0,.1,.005) var margen_superior_titulo := .025
@export var color_titulo := Color("b6b8a6")
@export_range(.05,.5,.01) var opacidad_titulo := .38
## Refuerzo leve de los trazos finos; conserva la familia y el color apagado del título.
@export_range(0,.6,.05) var refuerzo_titulo := .15
## Luminosidad de los contornos de roca, sin alterar la imagen original.
@export_range(.05,1,.01) var luz_ambiente := .44
## Luz del agua y espacio exterior, independiente de la silueta de la cueva.
@export_range(0,.3,.001) var luz_fondo := .14
## Versión del mismo encuadre que conserva detalle fuera de la cueva.
@export var textura_alrededores: Texture2D=preload("res://interfaz/menu/arte/alrededores_cueva_v2.png")
## Recuperación de sombras solo en los alrededores; no añade un velo gris al negro puro.
@export_range(.4,1,.01) var gamma_alrededores := .72
## El suelo de esta capa exterior queda oculto antes de entrar en el primer plano.
@export var ocultar_suelo_alrededores := Vector2(.56,.64)
## Contorno irregular trazado sobre la roca de la ilustración; reemplazable al cambiar el fondo.
@export var mascara_cueva: Texture2D=preload("res://interfaz/menu/arte/mascara_contorno_cueva.svg")
## Canales de datos R/G/B: túnel profundo, pared intermedia y boca, trazados sobre la roca.
@export var planos_roca: Texture2D=preload("res://interfaz/menu/arte/planos_roca_cueva.svg")
## Luz ambiental relativa por plano; el fondo pierde detalle y la entrada conserva su silueta.
@export var ambiente_planos := Vector3(.32,.65,1.0)
## Detalle de la versión anterior recuperado únicamente al iluminar las paredes, no el vacío.
@export_range(0,1,.05) var recuperacion_relieve := .55
## Detalles de roca que permanecen apenas legibles, sin aclarar el vacío exterior.
@export var umbral_silueta := Vector2(.003,.012)
## Oscurecimiento adicional en los bordes.
@export_range(0,.7,.01) var vineta := .40
## Franja de imagen que se pierde en oscuridad, también durante los destellos.
@export var ocultar_primer_plano := Vector2(.64,.84)
## Colores y resonancia compartidos, preparados para reconocer la presencia en otras escenas.
@export var identidad: Resource=preload("res://efectos/voz/identidad_de_la_voz.tres")
## Demora con que la luz revela la pared intermedia y la boca, en segundos.
@export var retardo_medio := .45
@export var retardo_boca := .95
## Fuerza de los reflejos en cada plano, relativa a la fuente profunda.
@export_range(0,1,.05) var fuerza_medio := .65
@export_range(0,1,.05) var fuerza_boca := .30
## Sonido discreto ligado solo a algunos grupos; no es un ambiente continuo.
@export var resonancia_habilitada := true
## Probabilidad de que un grupo tenga resonancia, respetando la pausa mínima.
@export_range(0,1,.05) var probabilidad_resonancia := .40
## Silencio mínimo entre resonancias, en segundos.
@export_range(5,60,1) var silencio_resonancia := 14.0
## Luz localizada durante la descarga, sin destello blanco de pantalla completa.
@export_range(0,.8,.01) var luz_destello := .60
## Posición normalizada del brillo ya presente en la imagen aprobada.
@export var centro_luz := Vector2(.510,.578)
## Alcance elíptico de la luz en coordenadas de imagen.
@export var radio_luz := Vector2(.17,.20)
## Fracción del brillo pintado que se apaga entre pulsos; solo afecta el foco interior.
@export_range(0,1,.01) var apagado_luz := .90
## Espera breve para que el primer encendido se perciba al abrir el menú.
@export_range(0,5,.1) var espera_inicial := .8
## Pesos relativos para grupos de uno, dos o tres destellos.
@export var pesos_destellos := Vector3(.40,.50,.10)
## Pausa oscura desde el final de un grupo hasta el comienzo del próximo, en segundos.
@export var pausa_grupos := Vector2(2.0,7.0)
## Duración variable de cada destello, en segundos.
@export var duracion_destellos := Vector2(2.8,4.6)
## Oscuridad entre destellos de un mismo grupo, en segundos.
@export var separacion_destellos := Vector2(.7,1.5)
## Intensidad relativa variable, sin superar la luz máxima configurada.
@export var intensidad_destellos := Vector2(.65,1.0)
## Cero da una secuencia distinta al abrir; otro valor permite reproducirla al revisar.
@export var semilla_luz := 0
## Refuerzo de la luz sobre el relieve de las paredes, sin filamento visible.
@export_range(0,6,.1) var intensidad_reflejos := 4.6
## Desplazamiento máximo relativo del agua sobre la imagen, sin movimiento de cámara.
@export_range(0,.002,.0001) var distorsion := .0007
## Velocidad baja de las corrientes ópticas; no representa una superficie de agua.
@export_range(.01,.3,.01) var velocidad_agua := .12
## Algas originales que se pueden desactivar o recolocar sin modificar la ilustración.
@export var algas_habilitadas := true
@export var textura_algas: Texture2D=preload("res://interfaz/menu/arte/algas_cueva_v1.png")
## X/Y de la raíz, altura relativa a la imagen y reflejo horizontal (0 o 1).
@export var grupos_algas: Array[Vector4]=[Vector4(.32,.59,.075,0),Vector4(.39,.47,.055,1),Vector4(.70,.59,.11,1)]
## Amplitud del balanceo en coordenadas de textura; la raíz permanece fija.
@export_range(0,.04,.001) var vaiven_algas := .018
## Visibilidad tenue de las algas entre destellos.
@export_range(0,.15,.005) var luz_algas := .045
## Cantidad acotada de motas lentas; sin simulación de física.
@export_range(0,48,1) var particulas := 24
## Distancia relativa recorrida por segundo por el sedimento.
@export_range(0,.01,.0001) var velocidad_sedimento := .002
## Opacidad de las motas, deliberadamente baja.
@export_range(0,.2,.01) var opacidad_sedimento := .08
## Radio de las burbujas en píxeles para una ventana de 720 de alto.
@export var radio_burbujas := Vector2(2.5,5.5)
## Opacidad del contorno transparente, sin brillo aditivo.
@export_range(0,.7,.01) var opacidad_burbujas := .24
## Permite dejar fija la imagen sin modificar la navegación del menú.
@export var animado := true

@export_group("Corrientes intermitentes")
## Inicio de una corriente cada cinco segundos; el agua descansa entre pasadas.
@export_range(2,20,.5) var intervalo_corriente := 5.0
@export_range(.5,4,.1) var duracion_corriente := 2.4
## Tres respiraderos visuales, independientes del contorno de la cueva.
@export var intervalos_burbujas := Vector3(5,7,8)
## X/Y en pantalla: zonas separadas del texto central.
@export var focos_burbujas := PackedVector2Array([Vector2(.16,.82),Vector2(.78,.70),Vector2(.89,.95)])
@export_range(2,10,1) var burbujas_por_grupo := 5
@export_range(1,6,.1) var duracion_grupo_burbujas := 3.6
