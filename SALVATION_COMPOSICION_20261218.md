# Salvation · composición por tercios · 18/12/2026

> Corrección posterior: [panel estable desde la primera subclase](SELECTOR_PANEL_ESTABLE.md), con altura reservada y desplazamiento interno. El reparto por tercios y su estética se conservan.

[Diez capturas de la revisión](arte_fuente/menu_composicion_20261218/galeria.html).

- El selector utiliza todo el ancho disponible entre los márgenes, en lugar del máximo anterior de 880 unidades.
- En escritorio, elecciones en un tercio del ancho útil y ficha en los otros dos, separados por 32 unidades. `proporcion_elecciones` es editable. Los márgenes exteriores y el espacio entre columnas conservan aire alrededor del contenido.
- Encabezado de elección y título de ficha comienzan a la misma altura, con la misma medida tipográfica. La ficha no se estira verticalmente más allá de su texto.
- Botones inferiores permanecen bajo la primera sección. Se apilan cuando el espacio no permite una fila. Las ventanas pequeñas conservan la disposición vertical y el desplazamiento con teclado.
- La niebla de botones y desplegables mide las palabras con la fuente real y se centra según la alineación del texto. El área de clic conserva todo su ancho. Se actualiza al elegir clase/subclase y al cambiar de tamaño; las llamadas pendientes se descartan si el control ya se cerró.
- Título visible **S  a  l  v  a  t  i  o  n**: exactamente dos espacios entre letras. El nombre interno del texto sigue siendo Salvation. Fuente actual conservada hasta recibir un diseño propio; `espacios_entre_letras` y `fuente_titulo` siguen abiertos en los ajustes de la cueva.

No cambian progresión de la selección, clases, habilidades, fundidos, aventura, guardado ni nombre interno del proyecto.

## Comprobación

**168 controles aprobados**: 18 medidas nuevas de reparto, alineación y niebla más los 68 del flujo existente; 82 de la portada, su animación y cierre. Medidas de escritorio en 1280 × 720, 1920 × 1080 y 960 × 540; comportamiento compacto conservado en 640 × 480. Diez capturas revisadas con la autorización gráfica vigente para este frente, sin construir el mundo 3D. Destino mínimo para comprobar los fundidos y la carga.

`herramientas/prueba_composicion_menu.gd` reutiliza la prueba del menú; `revision_visual_composicion_menu.gd` reutiliza la revisión visual anterior y guarda la evidencia en otra carpeta. Perfiles temporales, sonido del proceso silenciado y partida habitual intacta. Sin assets externos, cambios de proyecto globales, créditos ni publicación en GitHub.

Preparado y comprobado en la copia aislada sobre la base jugable `10e7f15`, antes de trasladar el conjunto. Para verlo, cerrar la ejecución anterior, abrir el acceso habitual y entrar en Nueva partida. Volver conserva la partida existente; solo la confirmación explícita permite reemplazarla.
