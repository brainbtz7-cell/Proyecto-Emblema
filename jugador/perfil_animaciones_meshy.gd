class_name PerfilAnimacionesMeshy
extends Resource
## Selección y ritmo visual del paquete del creador; no modifica estadísticas ni turnos.
@export var reposo: StringName = &"Reposo_neutro"
## Reposo generado desde el rig: pies apoyados, clavículas relajadas y respiración leve.
@export var periodo_respiracion := 3.6
@export var amplitud_respiracion := .008
## Balanceo del torso sobre la base de apoyo en reposo, en radianes.
@export_range(0.0,.08,.002) var balanceo_reposo := .032
## Descenso de clavículas en el reposo generado, en grados; no cambia la pose de enlace del modelo.
@export_range(0,20,.5) var descenso_hombros_reposo := 10.0
## Dirección del húmero en reposo: casi vertical, con espacio para el torso; X se refleja.
@export var direccion_brazo_reposo := Vector3(.16,-.98,.04)
## Flexión leve del antebrazo, con la palma al costado de la cadera.
@export var direccion_antebrazo_reposo := Vector3(.06,-.96,-.25)
## Mantiene el portado bajo también al detenerse, salvo guardias y acciones de combate.
@export var portar_equipo_bajo_en_reposo := true
## Reduce el alzado del clip de marcha conservando su balanceo; no afecta piernas ni ataques.
@export_range(0,1,.05) var relajacion_brazos_marcha := .70
## Mano principal baja del Bárbaro, relativa al montaje Torso; la guardia conserva su pose propia.
@export var mano_pesada_reposo := Vector3(.20,-.17,-.24)
## Dirección del mango al sostener el arma pesada baja delante del cuerpo.
@export var eje_pesada_reposo := Vector3(-.78,.43,-.45)
## Ambas manos quedan dentro del mango del mandoble y por debajo de su guarda.
@export var separacion_reposo_mandoble := .18
## El asta del hacha admite un apoyo algo más separado.
@export var separacion_reposo_hacha := .26
## Codos más bajos y próximos al cuerpo en reposo; X se refleja según el brazo.
@export var polo_pesada_reposo := Vector3(.18,-.90,.10)
## Centro del mango en la mano cerrada; X se refleja entre mano derecha e izquierda.
@export var centro_mano_cerrada := Vector3(.05,.13,-.02)
## Tiempo de apertura/cierre de dedos al tomar o liberar equipo.
@export_range(.05,.5,.01) var mezcla_dedos := .14
## Curvatura leve del cierre existente al correr sin arma, sin llegar a formar un puño.
@export_range(0,.5,.01) var dedos_relajados_carrera := .25
## Tiempo para curvar o volver a abrir los dedos en locomoción libre.
@export_range(.05,.5,.01) var mezcla_dedos_libres := .20
## La pronación excesiva se reparte hacia el antebrazo sin perder el centro del mango.
@export_range(25,70,1) var limite_torsion_muneca := 55.0
@export var caminar: StringName = &"Walking"
@export var correr: StringName = &"Running"
@export var muerte: StringName = &"Dead"
## Acción recibida por separado: nunca sustituye el modelo ni los clips de locomoción.
@export var biblioteca_salto: AnimationLibrary=preload("res://jugador/modelos/salto_recibido.res")
@export var salto: StringName=&"Salto_meshy"
## Fracciones medidas del clip: despegue, ápice y primer apoyo de aterrizaje.
@export var fases_salto:=Vector3(.275,.44,.60)
## Recuperación visual sobre el suelo, sin frenar los controles del personaje.
@export_range(.08,.5,.01) var recuperacion_salto:=.22
## Referencia visual cuando la figura se revisa sin controlador físico.
@export var velocidades_salto_sin_controlador:=Vector2(8.33,10.0)
## Velocidad máxima del cambio de pose; amortigua el recorte al soltar Saltar.
@export_range(.5,6,.1) var respuesta_fase_salto:=2.5
## Velocidades medidas del apoyo de pies a 1x, en m/s; no son la velocidad del controlador.
@export var velocidad_de_marcha := 1.67
@export var velocidad_de_carrera := 5.1
## Velocidad mínima para abandonar el reposo y duración de la mezcla entre clips.
@export var umbral_de_marcha := .12
@export var mezcla := .16
## Manos libres: umbrales distintos evitan alternar clips por oscilaciones mínimas.
@export_range(.01,.5,.01) var inicio_marcha_libre := .18
@export_range(.0,.3,.01) var fin_marcha_libre := .06
## Fracción del impulso de carrera: entrada y salida separadas, sin cambiar la velocidad física.
@export_range(.1,.8,.01) var inicio_carrera_libre := .30
@export_range(.0,.5,.01) var fin_carrera_libre := .12
## Duraciones visuales en segundos reales, independientes de la velocidad del clip.
@export_range(.05,.5,.01) var mezcla_marcha_libre := .20
@export_range(.05,.5,.01) var mezcla_freno_libre := .28
## Tiempo de respuesta del ritmo de pasos; no suaviza los controles del jugador.
@export_range(.01,.4,.01) var respuesta_ritmo_libre := .10
## Ajuste de fase del clip Running respecto a Walking, en fracción de ciclo.
@export_range(-.5,.5,.01) var desfase_carrera_libre := .0
## Al caminar, el equipo acompaña los brazos del clip; al detenerse vuelve a su postura.
@export var portar_equipo_relajado := true
## Tiempo para bajar o recuperar las manos, sin cambiar velocidad ni reglas de combate.
@export_range(.1,1,.01) var mezcla_de_portado := .28
## Inclinación de las armas de dos manos al llevarlas bajas, cerca del cuerpo.
@export var eje_de_portado_largo := Vector3(-.78,.43,-.45)
## Lanza/tridente cruzados bajos frente a la cintura: ninguna mano sube al hombro.
@export var eje_de_portado_asta := Vector3(-.92,.30,-.24)
## Orientación estable al llevar maza, vara o mango de látigo con el brazo bajo.
@export var eje_de_portado_corto := Vector3(.10,.97,-.20)
## Hojas de una mano hacia abajo al caminar, separadas del cuerpo.
@export var eje_de_portado_hoja := Vector3(.10,-.97,-.20)
## Límite anatómico visual: aproxima el equipo antes de resolver las muñecas.
@export_range(1.0,1.3,.01) var extension_de_agarres := 1.08
## Levanta ligeramente el mango pesado respecto de la mano libre del clip de marcha.
@export var elevacion_portado_largo := .20
## El Bárbaro lleva el mango a la altura de la mano de marcha, sin subirlo hasta el pecho.
@export var elevacion_portado_pesada := .02
## Mantiene el mango de las armas de dos manos delante de la armadura, sin atravesar la cintura.
@export var avance_portado_largo := .28
## Separación entre manos en marcha para asta y para mango de arma pesada.
@export var separacion_portado_asta := .48
@export var separacion_portado_pesada := .18
## Clips de corte; la lanza y el tridente conservan su estocada procedural.
@export var corte_hacha: StringName = &"Attack"
@export var corte_mandoble: StringName = &"Charged_Slash"
## Duración total de presentación y fracción del clip donde se presenta el impacto.
@export var duracion_corte := 1.25
@export_range(.1,.9,.01) var contacto_hacha := .43
@export_range(.1,.9,.01) var contacto_mandoble := .38
## Acota sólo el corte del hacha: su geometría no desciende bajo el plano de apoyo del personaje.
@export var proteger_recorrido_hacha := true
## Extiende la misma protección al mandoble sin sustituir el clip del creador.
@export var proteger_recorrido_mandoble := true
## Separa objetos rígidos del volumen central del cuerpo y del plano de apoyo.
@export var proteger_cuerpo_equipo := true
@export_range(.0,.08,.005) var margen_cuerpo_equipo := .015
@export_range(.01,.15,.01) var margen_suelo_equipo := .04
## Envolventes visuales conservadoras, independientes de las colisiones jugables.
@export_range(.12,.3,.01) var radio_torso_equipo := .18
@export_range(.10,.25,.01) var radio_cabeza_equipo := .15
@export_range(.06,.16,.005) var radio_pierna_equipo := .09
## Si el alcance de los brazos impide apartar el mango, abre el arco hacia fuera del cuerpo.
@export_range(1,10,1) var paso_giro_recorrido := 4.0
@export_range(10,90,2) var giro_maximo_recorrido := 64.0
## Separación visual mínima del filo, pomo y asta respecto del suelo, en metros.
@export_range(.01,.2,.01) var margen_suelo_hacha := .06
## Velocidad máxima de orientación horizontal del remate, en grados por segundo.
@export_range(90,900,30) var velocidad_rumbo_hacha := 540.0
## Cerca de la vertical se mantiene el rumbo anterior: la proyección horizontal deja de ser estable.
@export_range(.05,.6,.01) var umbral_vertical_hacha := .35
## Distancia entre las palmas sobre el mango al acompañar un corte del paquete.
@export var separacion_manos_corte := .22
## Recuperación del cuerpo al volver de un ataque, independiente del daño.
@export var regreso := .28
## Movimiento discreto de la cadena añadida a la cola del modelo.
@export var amplitud_cola := .035

@export_group("Latigo")
## Fuentes recibidas: las copias derivadas no alteran los cortes del Guerrero.
@export var corte_base_latigo: StringName=&"Charged_Slash"
@export var guardia_base_latigo: StringName=&"Axe_Breathe_and_Look_Around"
## Fracciones del corte lateral original y momento estable de respiración, en segundos.
@export var recorte_latigazo:=Vector2(.12,.78)
@export var instante_guardia_latigo:=1.5
@export var periodo_guardia_latigo:=3.2
@export_range(10,45,1) var giro_maximo_latigo:=25.0
@export_range(.1,1,.05) var peso_torso_latigo:=.40
@export_range(.6,1.8,.05) var duracion_latigazo:=1.05
@export_range(.4,.8,.01) var contacto_latigazo:=.60
## Envolvente del torso real para apartar la correa, sin colisiones jugables.
@export_range(.25,.5,.01) var radio_torso_latigo:=.38

@export_group("Guardias y ataques de equipo")
## Respiración estable de guardia, en segundos. Los agarres siguen la geometría del arma.
@export_range(2,5,.1) var periodo_guardia_equipo:=3.2
## Peso del torso recibido; reduce torsiones sin cambiar el ataque ni el daño.
@export_range(.1,1,.05) var peso_torso_equipo:=.45

## Separación visual de los torsos en el golpe; no modifica el alcance de las reglas.
@export_range(.9,1.6,.05) var separacion_cuerpos_combate:=1.25

## Giro del cuerpo separado del ajuste del látigo.
@export_range(10,45,1) var giro_maximo_equipo:=25.0
@export_range(.1,.6,.02) var peso_giro_equipo:=.22
