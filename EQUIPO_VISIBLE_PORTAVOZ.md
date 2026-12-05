# Primer conjunto visible del Portavoz · 05/12/2026

El creador autorizó continuar con equipo visible, comenzando por brazales y cola y completando torso/casco. Son piezas originales **provisionales**, no diseños finales de armadura. El rostro actual se conserva como aproximación pendiente de pulido.

## Resultado y prueba

Abrir `Jugar_Proyecto_Emblema.cmd` en la carpeta Emblema y elegir **Continuar**. Pulsar **I → Equipo**, seleccionar una pieza que se posea y elegir **Equipar** o **Quitar**. El cambio se refleja en exploración y en el retrato sin cerrar el inventario. La siguiente pelea copia ese mismo conjunto sobre un esqueleto propio. El equipo no puede cambiarse desde el inventario durante una pelea, como antes.

Al continuar una partida anterior se reconstruye la apariencia desde sus ranuras guardadas. No hace falta reiniciar, no se equipa lo que está sólo en la bolsa y no se regalan piezas para mostrar los modelos. La protección de torso que ya llevaba el personaje es visible desde el inicio.

| Pieza existente | Apariencia provisional | Obtención conservada |
| --- | --- | --- |
| Protección sencilla | Peto y espalda de cuero, tirante/hebilla ajustados y dos hombreras articuladas. | Torso inicial. |
| Brazales sencillos | Guardas delanteras de metal mate con cuero y remaches, libres de codos/manos/aletas. | Cofre de Marismas con la llave de Levanta las defensas. |
| Protector de cola | Placas laterales separadas en tres tramos; deja libres la aleta, espinas y patas. | Entrega de Equipo para sobrevivir. |
| Arnés protector sencillo | Cuero con guardas acolchadas en sienes, sujeción baja y protección en la base posterior de la cabeza. | Entrega de Pesca bajo asedio. |

Cada pieza sigue aportando +1 Defensa por su ficha, +4 al completar el conjunto, sin bono añadido. Propiedad, clase, niveles, armas, economía, recetas y recompensas conservan sus reglas anteriores.

[Ver imágenes de revisión](arte_fuente/equipo_portavoz/revision/index.html). Son renders Blender de la fuente del conjunto completo, no capturas nuevas del juego. La integración, poses, copias y guardados se verifican con Godot sin ventana. No se abre editor ni depurador.

## Sistema reutilizable

`PiezaArmadura.visual_portavoz` es una escena opcional editable en el Inspector. La lógica continúa en EquipoJugador; una pieza sin apariencia conserva sus estadísticas. No se crea otro inventario ni un nuevo campo de guardado obligatorio.

`EquipoVisiblePortavoz` toma las mallas/pieles de la escena, adapta sus enlaces por nombre y las monta sobre el Skeleton3D que ya anima al personaje. Se liberan el rig temporal y las piezas retiradas. Sólo reconstruye montajes cuando cambian ID o escena visual; no hay un segundo esqueleto animándose por cada prenda ni trabajo de montaje por fotograma.

FiguraPortavoz conserva un listado visual copiable de recursos equipados. Retrato y arena reconstruyen sus montajes sobre sus propios huesos; no se conectan a señales ni modifican el equipo del jugador original. El retrato actualiza su montaje al pulsar Equipar/Quitar y vuelve a encuadrar la copia. Los materiales/mallas importados se reutilizan sin mutarlos; las pieles de cada montaje son independientes.

No se añaden cuerpos físicos, bloqueos, velocidades, reglas de daño ni acciones de combate. Las cuatro armas y sus empuñaduras conservan el sistema existente. `partes_reemplazadas_portavoz` permite declarar qué ropa original sustituye una pieza: el peto oculta el tirante/hebilla originales y los brazales ocultan las vendas de muñeca. Retirarlos restituye su visibilidad original en cada copia, sin modificar el modelo base.

## Fuentes y edición

- Fuentes: `arte_fuente/equipo_portavoz/primer_conjunto.blend`, con el personaje vigente como guía y las cuatro piezas separadas por ID. Nativo y GLB del personaje aprobado permanecen intactos, incluyendo piel, colores, rostro y reposo de los 24 huesos.
- Construcción: `herramientas/blender/construir_equipo_portavoz.py`, ejecutado con Blender en segundo plano. Abre el Portavoz actual, ajusta las piezas y exporta exclusivamente las armaduras con su rig de referencia.
- Paleta, separación de piel, remaches y tramos de cola: `arte_fuente/equipo_portavoz/primer_conjunto.json`. La procedencia registra el SHA-256 de la fuente base y cantidades.
- Archivos de juego: cuatro GLB de `objetos/modelos/armaduras/portavoz/`, asignados desde las cuatro fichas existentes de `objetos/armaduras/`.

El cuerpo del peto sigue Columna; cada hombrera combina Torax y su Brazo con un factor uniforme editable (35 % de brazo), evitando pliegues locales. Los brazales siguen su Antebrazo y terminan antes de codo/muñeca. La cola interpola pesos de la piel próxima. El arnés sigue Cabeza, salvo la protección baja de nuca que sigue Cuello. El rig de referencia tiene los mismos 24 huesos. Las cuatro piezas suman **11698 vértices de fuente**, agrupadas en una malla por objeto de equipo; el importador puede duplicar vértices para sus normales/materiales.

## Arnés para cabeza no humanoide · revisión vigente

El creador aprobó sustituir el casco por un arnés abierto de cuero con guardas en sienes y nuca. Es el criterio para futuras cabezas no humanoides; esta variante concreta está construida para el Portavoz, no se aplica automáticamente a otros modelos. No define el diseño final de cada raza.

Se retiran la banda metálica/frontal y las placas del casco anterior. Las guardas acolchadas quedan detrás de los ojos y se sujetan mediante una correa curva continua bajo la mandíbula; el protector de nuca se adapta a la base posterior de la cabeza. Frente, ojos, hocico y melena conservan su lectura. Los paneles toman la envolvente exterior de su zona y la correa sigue el contorno de la piel. Color, grosor, distancias y zonas se editan en `arnes_cabeza` del JSON.

Inventario y recompensa muestran **Arnés protector sencillo** y el icono de correas/guardas. Se conserva `casco_sencillo` como ID interno y como nombre de los archivos `.tres`/`.glb`: las partidas existentes mantienen propiedad, ranura y equipamiento sin migración ni premio duplicado. Sigue en Cabeza, +1 Defensa, entregado por Pesca bajo asedio. El resto del conjunto y el cuerpo aprobado no cambian.

Para reconstruir sólo su archivo de juego: Blender en segundo plano con `construir_equipo_portavoz.py -- --pieza=casco_sencillo`. La fuente del conjunto se guarda completa; los GLB de las otras piezas no se reexportan.

## Pecho, hombros y manos · revisión posterior

El creador localizó nuevos cruces en brazos/manos y pidió cubrir también los hombros con el torso. Se añaden dos hombreras abiertas en la axila, sin una nueva ranura ni premio. El peto se separa de los pesos de brazos/manos. Los paneles reciben diagonales de triangulación coherentes en ambas caras de su espesor: evita que un quad no plano se corte a sí mismo. Tirante y hebilla se apoyan sobre el volumen del peto; brazales más cortos y articulaciones libres.

Los paneles del pecho y el tirante ya no reciben influencia de brazos/manos al transferir pesos por proximidad. Cada hombrera usa la misma mezcla uniforme de Torax/Brazo en todos sus vértices para conservar su forma. Los brazales se vinculan al antebrazo y se recortan para dejar libres codo y muñeca. La corrección incorporada se limita al equipo y a las poses visuales: la piel del cuerpo aprobado conserva sus pesos originales.

En Godot, el polo del codo pasa por delante del torso. Ambas empuñaduras y el arma reciben juntas una separación visual; al alzar los brazos se añade un margen gradual. Son parámetros editables (`apertura_codo`, `avance_codo`, `separacion_arma_del_torso`, `desplazamiento_visual`, `margen_en_alto`). Otros modelos conservan el ajuste cero; alcance/daño/tiradas y gestos de cada arma se conservan.

## Corrección de superficies · 05/12/2026

Se conserva la orientación. Los ribetes pasan a ser caras de la misma superficie que las placas, evitando mallas coplanares duplicadas. Peto, casco y brazales tienen ajuste a la anatomía exterior y remaches separados. El tirante/hebilla del peto sustituyen sus versiones originales para no atravesarse. Las placas de cola usan huellas separadas sobre la piel, suavizadas, con espesor interior controlado: se eliminan los picos del engrosado en esquinas agudas.

Separación de piel/capas, espesor, ajustes de casco/tirante/hebilla y nombres de ropa sustituida están en el JSON de construcción. La lista de sustitución utilizada por el juego también está en las fichas `.tres`. Son cambios visuales; no cambian ranuras, Defensa, obtención ni formato de guardado.

## Verificación y límites

- **60 comprobaciones** de equipo visible: propiedad, equipar/quitar, restauración, datos inválidos, cuatro ranuras, enlaces, deformación y escala, retrato vivo, independencia de pieles/copias, arena real, movimiento de cabeza/brazo/cola, las cuatro poses de cada una de las cuatro armas, nado, retiro, restitución de prendas originales y ausencia de colisiones nuevas.
- **53** del Portavoz: cuatro armas/agarres, ataques, marcha, nado, parpadeo y copias.
- En el pase de arnés se repiten las **113** anteriores más **58** de obtención/interfaz/guardados del primer conjunto: **171 sin fallos**. Las 43 de vida/equipo/natación corresponden a la validación anterior; no se modifican sus reglas.
- `herramientas/blender/verificar_superficies_equipo.py`: **356 pares de superficies en reposo sin cruces** y **4 verificaciones anatómicas** (pecho estable, brazales sin manos, hombreras articuladas y arnés vinculado sólo a Cabeza/Cuello). Los bordes compartidos legítimos se excluyen del conteo.
- Las pruebas de poses Godot comprueban agarres, enlaces y deformaciones finitas, no ausencia de toda intersección animada. El horneado propio de Godot no está disponible con el servidor gráfico desactivado; el análisis temporal manual no se usa como certificación visual. No se abre el juego gráfico por la restricción vigente y no se afirma una revisión nueva bajo su cámara/luz.
- Importación final sin ERROR/WARNING. Movimiento/cámara/agua y encargo Uscita completos sin ventana; persiste QA-03 heredado de cuatro ObjectDB de audio al cerrar esas herramientas históricas.

Pruebas con APPDATA y guardados temporales separados; partida personal intacta. Registros originales en `../EquipoVisible20261205/`, primera corrección en `../EquipoSuperficies20261205/`, hombros/poses en `../EquipoPoses20261205/` y arnés en `../Arnes20261205/`. Imágenes del arnés desde frente oblicuo, rostro y espalda; la presentación bajo la cámara/luz real queda para revisión jugando del creador. No se afirma un presupuesto final de rendimiento. El ajuste artístico fino y los contactos de poses extremas siguen sujetos a revisión.

No se agregan assets externos ni se publica en GitHub. La herrería/primera receta queda para el siguiente frente, con materiales y coste por acordar; no se implementa una economía por inferencia.
