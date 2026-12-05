# Primer conjunto visible del Portavoz · 05/12/2026

El creador autorizó continuar con equipo visible, comenzando por brazales y cola y completando torso/casco. Son piezas originales **provisionales**, no diseños finales de armadura. El rostro actual se conserva como aproximación pendiente de pulido.

## Resultado y prueba

Abrir `Jugar_Proyecto_Emblema.cmd` en la carpeta Emblema y elegir **Continuar**. Pulsar **I → Equipo**, seleccionar una pieza que se posea y elegir **Equipar** o **Quitar**. El cambio se refleja en exploración y en el retrato sin cerrar el inventario. La siguiente pelea copia ese mismo conjunto sobre un esqueleto propio. El equipo no puede cambiarse desde el inventario durante una pelea, como antes.

Al continuar una partida anterior se reconstruye la apariencia desde sus ranuras guardadas. No hace falta reiniciar, no se equipa lo que está sólo en la bolsa y no se regalan piezas para mostrar los modelos. La protección de torso que ya llevaba el personaje es visible desde el inicio.

| Pieza existente | Apariencia provisional | Obtención conservada |
| --- | --- | --- |
| Protección sencilla | Peto y espalda de cuero con tirante y hebilla ajustados por encima. | Torso inicial. |
| Brazales sencillos | Guardas delanteras de metal mate con cuero y remaches, libres de codos/manos/aletas. | Cofre de Marismas con la llave de Levanta las defensas. |
| Protector de cola | Placas laterales separadas en tres tramos; deja libres la aleta, espinas y patas. | Entrega de Equipo para sobrevivir. |
| Casco sencillo | Frente y guardas temporales abiertas; ojos, rostro y melena visibles. | Entrega de Pesca bajo asedio. |

Cada pieza sigue aportando +1 Defensa por su ficha, +4 al completar el conjunto, sin bono añadido. Propiedad, clase, niveles, armas, economía, recetas y recompensas conservan sus reglas anteriores.

[Ver imágenes de revisión](arte_fuente/equipo_portavoz/revision/index.html). Son renders Blender de la fuente del conjunto completo, no capturas nuevas del juego. La integración, poses, copias y guardados se verifican con Godot sin ventana. No se abre editor ni depurador.

## Sistema reutilizable

`PiezaArmadura.visual_portavoz` es una escena opcional editable en el Inspector. La lógica continúa en EquipoJugador; una pieza sin apariencia conserva sus estadísticas. No se crea otro inventario ni un nuevo campo de guardado obligatorio.

`EquipoVisiblePortavoz` toma las mallas/pieles de la escena, adapta sus enlaces por nombre y las monta sobre el Skeleton3D que ya anima al personaje. Se liberan el rig temporal y las piezas retiradas. Sólo reconstruye montajes cuando cambian ID o escena visual; no hay un segundo esqueleto animándose por cada prenda ni trabajo de montaje por fotograma.

FiguraPortavoz conserva un listado visual copiable de recursos equipados. Retrato y arena reconstruyen sus montajes sobre sus propios huesos; no se conectan a señales ni modifican el equipo del jugador original. El retrato actualiza su montaje al pulsar Equipar/Quitar y vuelve a encuadrar la copia. Los materiales/mallas importados se reutilizan sin mutarlos; las pieles de cada montaje son independientes.

No se añaden cuerpos físicos, bloqueos, velocidades, reglas de daño ni acciones de combate. Las cuatro armas y sus empuñaduras conservan el sistema existente. `partes_reemplazadas_portavoz` permite declarar qué ropa original sustituye una pieza: el peto oculta el tirante/hebilla originales y los brazales ocultan las vendas de muñeca. Retirarlos restituye su visibilidad original en cada copia, sin modificar el modelo base.

## Fuentes y edición

- Fuentes: `arte_fuente/equipo_portavoz/primer_conjunto.blend`, con el personaje vigente como guía y las cuatro piezas separadas por ID. La copia de trabajo no modifica el nativo o GLB del personaje base.
- Construcción: `herramientas/blender/construir_equipo_portavoz.py`, ejecutado con Blender en segundo plano. Abre el Portavoz actual, proyecta las piezas y exporta exclusivamente cada armadura y su rig de referencia.
- Paleta, separación de piel, remaches y tramos de cola: `arte_fuente/equipo_portavoz/primer_conjunto.json`. La procedencia registra el SHA-256 de la fuente base y cantidades.
- Archivos de juego: cuatro GLB de `objetos/modelos/armaduras/portavoz/`, asignados desde las cuatro fichas existentes de `objetos/armaduras/`.

Torso, brazales y cola interpolan los pesos de la piel próxima; el casco sigue Cabeza. El rig de referencia tiene los mismos 24 huesos. Las cuatro piezas suman **12054 vértices de fuente**, agrupadas en una malla por objeto de equipo; el importador puede duplicar vértices para sus normales/materiales.

## Corrección de superficies · 05/12/2026

Se conserva la orientación. Los ribetes pasan a ser caras de la misma superficie que las placas, evitando mallas coplanares duplicadas. Peto, casco y brazales tienen ajuste a la anatomía exterior y remaches separados. El tirante/hebilla del peto sustituyen sus versiones originales para no atravesarse. Las placas de cola usan huellas separadas sobre la piel, suavizadas, con espesor interior controlado: se eliminan los picos del engrosado en esquinas agudas.

Separación de piel/capas, espesor, ajustes de casco/tirante/hebilla y nombres de ropa sustituida están en el JSON de construcción. La lista de sustitución utilizada por el juego también está en las fichas `.tres`. Son cambios visuales; no cambian ranuras, Defensa, obtención ni formato de guardado.

## Verificación y límites

- **60 comprobaciones** de equipo visible: propiedad, equipar/quitar, restauración, datos inválidos, cuatro ranuras, enlaces, deformación y escala, retrato vivo, independencia de pieles/copias, arena real, movimiento de cabeza/brazo/cola, las cuatro poses de cada una de las cuatro armas, nado, retiro, restitución de prendas originales y ausencia de colisiones nuevas.
- **53** del Portavoz: cuatro armas/agarres, ataques, marcha, nado, parpadeo y copias.
- **58** del primer conjunto: obtención por entregas/cofre, interfaz, Defensa, guardar/continuar y premios históricos sin duplicados.
- **43** de vida/equipo/natación: descanso, equipo, combate, guardado y cruce de agua.
- Total: **214 comprobaciones sin fallos**. Además, `herramientas/blender/verificar_superficies_equipo.py` comprueba **361 pares de superficies en reposo, sin cruces** entre cada pieza y el modelo visible o entre sus materiales. Los bordes compartidos legítimos se excluyen del conteo. No es una garantía de separación en cada fotograma de todas las animaciones.
- Importación final sin ERROR/WARNING. Movimiento/cámara/agua y encargo Uscita completos sin ventana; persiste QA-03 heredado de cuatro ObjectDB de audio al cerrar esas herramientas históricas.

Pruebas con APPDATA y guardados temporales separados; partida personal intacta. Registros originales en `../EquipoVisible20261205/` y de la corrección en `../EquipoSuperficies20261205/`. Imágenes actualizadas e inspeccionadas desde frente oblicuo y espalda; la presentación bajo la cámara/luz real queda para revisión jugando del creador. No se afirma una inspección gráfica nueva de Godot ni un presupuesto final de rendimiento. El ajuste artístico fino y posibles contactos en poses extremas siguen sujetos a revisión.

No se agregan assets externos ni se publica en GitHub. La herrería/primera receta queda para el siguiente frente, con materiales y coste por acordar; no se implementa una economía por inferencia.
