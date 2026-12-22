# Título aprobado EMBLEMA · 18/12/2026

**Actualización vigente:** la primera visión aprobada ya reutiliza la cueva y la resonancia con nombre persistente; el logo del menú queda en 900 px de ancho base. Kharzun continúa pendiente. [Integración, límites y galería](PRIMERA_VISION_LA_VOZ_20261218.md).

Sustituye el título tipográfico Salvation por el PNG metálico aportado por el creador. El original se conserva íntegro, con transparencia real y sin retoques. Se recortan únicamente sus márgenes transparentes mediante AtlasTexture, no modificando los píxeles del archivo.

Se conserva el oro, atenuado al 65 % antes de la profundidad/oclusión existente, sin aclarar el fondo, sumar halos o cambiar el pulso de la cueva. El contorno de la roca continúa ocultando parcialmente las letras. Escalado proporcional y encuadre probado en 1280×720, 1920×1080, 960×540 y 640×480. En el selector apilado de ventanas menores de 740 px se oculta el logo de fondo para que no cruce las opciones; permanece en portada y opciones principales.

Ajustes editables en `interfaz/menu/ajustes_cueva.gd`/`.tres`: imagen, región visible, ancho base (1100 px sobre la ilustración), opacidad, centro y límites de encuadre. Los antiguos controles de tipografía del título permanecen como antecedentes; no alteran el PNG. La tipografía del resto del menú permanece intacta.

Archivos de ejecución: `interfaz/menu/arte/emblema_metalico_aprobado.png` y `.import`, `ajustes_cueva.gd`, `titulo_de_cueva.gd`, `titulo_tras_rocas.gdshader`, `fondo_cueva.gd` y `interfaz/menu_principal.gd`. Adaptados los comprobadores de flujo/composición; nueva entrada gráfica ligera `herramientas/revision_visual_emblema.gd`.

**180 controles aprobados sin ventanas y diez capturas revisadas** con el permiso gráfico vigente para el menú. Los fundidos mantienen menú 1,5 s → entorno 1,8 s → negro mínimo 0,4 s. La salida final queda completamente negra. Revisión en copia aislada, perfiles temporales, sin cargar aventura ni alterar guardados. [Galería y registros](arte_fuente/menu_emblema_20261218/galeria.html).

La narrativa inicial solo se investigó y propuso: [Primer llamado](PROPUESTA_APERTURA_LA_VOZ_20261218.md). Se usa Maestro v66 como rector, que reemplaza explícitamente el orden antiguo de la cueva. No se implementaron diálogos, nombre o prólogo; Nueva partida sigue cargando la aventura existente después del negro. Sin cambios a `project.godot`, nombre interno, sistemas, mundo, clases, HUD, misiones o modelos; sin compras, créditos ni publicación remota.
