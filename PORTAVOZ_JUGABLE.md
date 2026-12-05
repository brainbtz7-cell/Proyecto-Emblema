# Portavoz predeterminado · prueba en el juego

24/11/2026. El creador pidió dar más altura al modelo, triangular la cara, prolongar la melena hacia abajo y sustituir el protagonista anterior para probarlo en la aventura.

## Probar

Abrir **Jugar_Proyecto_Emblema.cmd**, en la carpeta Emblema del escritorio, y elegir **Continuar** o **Nueva partida** según corresponda. No hace falta reiniciar el progreso para cargar el modelo nuevo. Si el juego estaba abierto, cerrarlo y volver a abrirlo. El mismo Portavoz se usa al explorar y en las copias de la arena de combate.

Se conservan movimiento/cámara, salto, nado, interacción, inventario, estadísticas, guardado y estilos del Guerrero. Las armas siguen dependiendo del estilo aprendido: lanza/tridente o mandoble/hacha. Las estocadas y los cortes usan las animaciones existentes y sus tiempos; no se cambian reglas de combate ni alcance.

## Forma y animación

- Piernas y torso más altos en el perfil, sin ensanchar el cuerpo. El tamaño de presentación se adapta al mundo desde la escena jugable.
- Mandíbula y mentón convergen hacia abajo con `triangulo_cara`; línea de boca más definida. Se conservan los anchos de cara/hocico ya revisados.
- Melena hasta los lados del cuello, con `melena_angulo`/`melena_caida`; membrana dentada y placas interiores. Las aletas se sitúan dentro del tramo del antebrazo para acompañar su giro.
- Esqueleto inicial de 24 huesos: pelvis/columna/tórax/cuello/cabeza, brazos/manos, piernas/pies y seis tramos de cola. Pesos guardados y editables en Blender. Las aletas y garras siguen su extremidad completa.
- Marcha bípeda, reposo, cola, nado, salto y parpadeo procedurales. La clase nueva conserva el contrato FiguraKlaimyr, incluidos los puntos de empuñadura utilizados por ArmaDelGuerrero.
- Los brazos siguen las manos mediante IK de dos segmentos. `estiramiento_maximo` es un margen visual editable para alcanzar las empuñaduras anteriores; no aumenta el alcance del ataque. Cada copia tiene su propio Skeleton3D.

## Archivos

| Uso | Archivo |
| --- | --- |
| Entrada predeterminada, misma ruta anterior | jugador/modelos/portavoz_klaimyr.tscn |
| Escena con esqueleto y puntos de empuñadura | jugador/modelos/portavoz_jugable.tscn |
| Adaptador de animación, sin lógica de combate | jugador/figura_portavoz.gd |
| Modelo con piel y huesos | personajes/modelos/klaimyr/portavoz_jugable.glb |
| Fuente con rig editable y referencia empaquetada | arte_fuente/estudios_klaimyr/catalogo/portavoz_klaimyr/portavoz_klaimyr.blend |
| Perfil de proporciones y rostro | arte_fuente/estudios_klaimyr/perfiles/portavoz_klaimyr.json |
| Construcción de pesos/esqueleto | herramientas/blender/rig_portavoz.py |
| Antecedente de deslizamiento conservado | jugador/modelos/portavoz_deslizamiento_historico.tscn |

El generador Blender exporta primero el GLB estático del catálogo y luego la versión jugable con piel; guarda el rig en el nativo. La geometría compartida se genera desde el mismo perfil. El generador antiguo de geometría simple ahora escribe únicamente la escena histórica, para no sobrescribir el protagonista nuevo. El importador existente conserva COLOR_0 como albedo en ambas exportaciones.

Los nodos vacíos Torso/Brazos/Mano mantienen las interfaces de empuñadura anteriores; no son modelos adicionales. No se modifica jugador.tscn, project.godot ni las escenas del mundo. La cápsula física sigue teniendo radio 0.3 y altura 1.5. Los otros doce diseños se conservan.

## Verificación y límites

`herramientas/prueba_portavoz_jugable.gd` comprueba el protagonista realmente instalado, esqueleto, empuñaduras de ambas manos, cuatro armas, ejecución y retorno de cortes/estocadas, marcha, nado, copias independientes y ausencia de colisiones nuevas. La entrada de prueba histórica `prueba_portavoz_klaimyr.gd` remite a esta revisión actualizada.

Capturas de poses/ataques en `../PortavozJugable/Capturas`, recorrido en `Regresion` y aventura/arena/descanso en `Ciclo`. Todos los tests usan datos de prueba; el archivo de guardado personal no se cambia. La prueba de ciclo añade diagnóstico de posición porque una primera ejecución detectó una diferencia al regresar; la repetición pasó 38/38 y registró distancia 0 en los tres encuentros, sin cambiar lógica de juego.

Es una integración para prueba con rig y pesos iniciales. Siguen pendientes retopología/UV finales y pulido de deformaciones/agarre de dedos. El estudio de mayor definición queda disponible en Blender y el visor. No se agregaron paquetes, assets externos ni publicaciones remotas.

Resultado de verificación: **50/50** del protagonista/armas, **38/38** del ciclo de combate/descanso y **109/109** del catálogo. Movimiento y encargo Uscita completados; importación sin ERROR/WARNING y acceso habitual con `/comprobar` salida 0. Se revisaron capturas de las cuatro armas, nado, exploración y arena. Logs finales y capturas en `../PortavozJugable`.


## Pulido de marcha · 24/11/2026

El pedido posterior reemplaza el balanceo simple de muslo/tibia por una fase de apoyo y otra de recuperación con IK de dos segmentos. La planta conserva su orientación y la altura se ajusta al relieve con un límite visual. `largo_paso`, `altura_paso`, `ritmo_pasos` y `ajuste_suelo` son exportados en FiguraPortavoz. Se comparte el resolvedor geométrico con los brazos; no se modifican el rig Blender, las velocidades del personaje ni las reglas de combate. Salto y natación conservan sus movimientos separados. Se verifican apoyos después del aterrizaje y las cuatro armas en la prueba de revisión y en la regresión de 50 comprobaciones.

## Hocico acortado · 30/11/2026

Pedido nuevo del creador para todos los Klaimyr, incluido el protagonista. Se actualizan el rostro del nativo del Portavoz, su GLB estático y el articulado. Se conserva rig de 24 huesos, pesos, detalle/color facial, melena, manos/armas y animaciones. No se altera el ancho de la cara aprobado. Configuración y comprobaciones en **HOCICOS_KLAIMYR.md**.

## Acabado por referencia · 04/12/2026

Revisados color facial, escamas, cejas/labio, hombros/rodillas, hebilla y lino desde la lámina frontal aprobada. Se mantienen silueta, altura, ancho, hocico corto, 24 huesos y pesos. Acabado localizado y repetible en `refinar_portavoz_actual.py`, parámetros en `arte_fuente/estudios_klaimyr/acabado_portavoz.json`, integrado también al generador de base. GLB jugable y estático actualizados. 50 comprobaciones funcionales y comparación exacta de matrices con el respaldo, sin ventana. Imágenes de estudio Blender, alcance y pendientes en **REFINADO_FAUNA_Y_PORTAVOZ.md**.

## Rostro más angular · 05/12/2026

La devolución posterior pide reducir la redondez. Se ajusta la geometría de frente/hocico/mandíbula y mentón mediante planos y contorno por altura, conservando hocico corto, ojos, melena y rig. Escamas reapoyadas y parámetros localizados editables; ambas exportaciones actualizadas. La galería muestra antes/después. 50 comprobaciones, matrices y pesos conservados, sin abrir editor ni depurador. Detalle en la corrección del 05/12 de **REFINADO_FAUNA_Y_PORTAVOZ.md**.

## Mirada seria · 05/12/2026

La nueva devolución pide una expresión más seria y definida. Revisión 4 con ojos almendrados pequeños, pupila vertical, órbitas adaptadas en la propia piel y arco de ceja afilado; mentón compacto y boca más corta con comisuras limitadas al hocico. Se reconstruyen las seis piezas oculares manteniendo nombres y anclaje Cabeza para el parpadeo. Cuerpo/indumentaria conservan pesos y los 24 huesos mantienen su reposo. Parámetros `expresion_seria` y módulo `mirada_portavoz.py`, con ambas exportaciones habituales actualizadas. 53 comprobaciones funcionales sin fallos, incluyendo cierre/reapertura ocular; pruebas sin ventana. Comparativa y limitaciones en **REFINADO_FAUNA_Y_PORTAVOZ.md**.

## Equipo visible separado · 05/12/2026

El primer conjunto ya se monta como mallas independientes sobre este mismo Skeleton3D. Nativo y GLB del cuerpo/rostro quedan intactos; FiguraPortavoz conserva un estado visual copiable para la arena y el retrato, reconstruido desde EquipoJugador en la aventura. Rig de referencia, fuente y cuatro GLB de prendas separados; al cambiar proporciones o reposo del personaje hay que regenerar/ajustar esas piezas desde su fuente. Guía, parámetros y verificación en **EQUIPO_VISIBLE_PORTAVOZ.md**. Los diseños de las prendas y el parecido del rostro continúan provisionales.
