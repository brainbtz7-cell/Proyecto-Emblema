# Salvation · menú y apertura · 18/12/2026

**Salvation · composición por tercios · 18/12/2026:** selector ampliado al ancho útil; elecciones en 1/3 y ficha en 2/3, con encabezados alineados arriba. Niebla ajustada y centrada en las palabras, con área de clic conservada. Título con dos espacios entre letras, fuente actual y ajustes reemplazables. **168 controles aprobados y diez capturas revisadas**, perfiles temporales y autorización gráfica vigente para este frente. [Guía, medidas y galería](SALVATION_COMPOSICION_20261218.md). Flujo, clases, fundidos y partida habitual conservados; reiniciar para ver la actualización. Sin créditos ni publicación remota.

[Galería de las diez capturas](arte_fuente/menu_salvation_20261218/galeria.html).

## Presentación y selección

- Nombre visible provisional **Salvation**, tamaño de título 168 → 134 (aproximadamente −20 %). Conserva fuente, tono, oclusión por las rocas y atmósfera aprobados. No se cambia el nombre interno del proyecto ni la ubicación de los guardados.
- Menú de palabras más abajo y a la izquierda. Márgenes izquierdo/inferior iguales: referencia editable de 140 unidades a 1280 × 720, adaptada a la resolución. Los 5 cm son una referencia visual; la medida física depende del monitor y su escala.
- Se solicita clase sin preselección. Al elegirla aparece una ficha a la derecha y se revela el desplegable de subclase. La ficha añade el enfoque de la subclase al elegirla y entonces habilita Empezar aventura. Cambiar clase invalida la subclase anterior. Los accesos explícitos de prueba por argumentos conservan su selección solicitada.
- Cuatro clases y ocho subclases jugables conservadas. Los resúmenes nuevos son textos de presentación derivados del catálogo; no cambian armas, niveles, reglas o habilidades.
- Selector con dos columnas en escritorio y disposición vertical desplazable en ventanas pequeñas. Se conserva acceso con teclado, foco, listas legibles y confirmación para reemplazar una partida.
- Se retira el velo de degradé global del menú. Botones y ficha usan niebla irregular original de textura pequeña, preparada en memoria y compartida por semilla. No se añaden paquetes, fuentes externas ni procesos de animación por botón; el foco y el ratón realzan el fondo.

## Fundido y continuación

Empezar aventura bloquea las elecciones y desvanece todo el menú durante **1,5 s**. Después, la cueva, el título y el ambiente visual se funden a negro durante **1,8 s**. El negro es completo y se mantiene al menos **0,4 s** antes de cambiar de escena. Las duraciones están exportadas en el Inspector.

`pantalla_en_negro` y `fase_de_apertura` permiten enlazar una futura apertura narrativa. En esta revisión no se inventa esa narrativa: tras el negro se continúa hacia la aventura actual de Salbruma, usando la preparación de recursos existente. Si tarda, la pantalla sigue negra hasta que esté lista; si falla, vuelve un menú utilizable. Continuar conserva su flujo de carga. La partida previa requiere la misma confirmación explícita antes de ser reemplazada.

## Archivos

- `interfaz/menu_principal.gd` y su escena pequeña: posición, neblina, navegación y fundidos.
- `interfaz/seleccion_de_clase.gd`: revelado progresivo, ficha y adaptación al ancho.
- `interfaz/menu/ajustes_cueva.gd`: nombre y tamaño del título.
- `interfaz/menu/niebla_de_opcion.gd` y `textos_de_seleccion.gd`: decoración y resúmenes reutilizables.
- `herramientas/prueba_menu_salvation.gd`: selección y transición reales con destino ligero.
- `herramientas/prueba_menu_cueva.gd`: conserva sus 82 controles; utiliza preparación ligera para no iniciar una carga del mundo al cerrar una prueba de portada.
- `herramientas/revision_visual_menu_salvation.gd`: capturas autorizadas de los diez estados.

Los ajustes de título y las duraciones siguen abiertos para revisión. No se modifican la cueva original, el terreno, los modelos, el HUD de la partida ni el combate.

## Verificación y límites

**150 controles sin fallos:** 68 de progresión del selector, ocho estilos, cuatro resoluciones, teclado, confirmación/cancelación, Continuar, tiempo/orden de fundidos y recuperación tras fallo; 82 de recursos, luz, partículas, animación, navegación y liberación de la portada.

Diez capturas finales revisadas con permiso gráfico explícito: nueve a 1280 × 720 y una a 640 × 480, Vulkan/Forward+ en la RX 580. Incluyen desplegable, elección completa, salida de menú, oscurecimiento de entorno y negro. Registros y PNG comprobados. Las pruebas usan un destino mínimo para ejercitar el cambio de escena sin construir la aventura ni ejecutar simulaciones pesadas. No es una prueba de rendimiento del mundo o de los combates.

Trabajo en copia aislada sobre la base jugable `e564d71`, perfiles independientes y sonido del test silenciado. Partida habitual intacta, sin importaciones globales, compras, créditos o publicación remota. La carpeta jugable recibe el conjunto completo tras validar su arranque.

Para probar: cerrar la ejecución anterior, abrir el acceso habitual y pulsar Comenzar aventura. Continuar mantiene la partida existente. Nueva partida permite revisar todas las opciones; Volver o Conservar partida cancela sin reemplazarla.
