# Revisión visual de Albor y los acompañantes · 17/12/2026

> Antecedente histórico: los cruces y juntas pendientes de esta pasada se revisaron después. Ver [corrección final e incorporación](CRUCES_Y_CUBIERTAS_20261217.md).

[Galería de capturas reales y secuencia de movimiento](arte_fuente/revision_visual_albor_compania_20261217/galeria.html).

Trabajo exclusivamente en la copia aislada `C:/Users/Emi/.codex/worktrees/ajustes-companeros/EmblemaGodot-Revision`. La carpeta del acceso habitual conserva el commit `5f19ecd`, sin cambios a sus archivos versionados. No se publicó esta revisión ni se abrió el editor o el debugger online.

## Revisión realizada

Ejecución gráfica expresamente autorizada por el creador, con Godot 4.7.2, Vulkan y Forward+ en la Radeon RX 580, resolución 1280 × 720, ventana fuera del escritorio. Se utiliza la aventura real, su iluminación, sus modelos, sus cámaras y sus controladores. No son renders de Blender ni un escenario artístico independiente.

Perfil propio en `Codex/Revisiones/Visual_Albor_Compania_20261217/PerfilPrueba`; autoguardado desactivado. Los encargos se reconstruyen como datos de ensayo, no con la partida habitual. Sonido del proceso silenciado, sin modificar el volumen del sistema.

La plaza utiliza la cámara jugable; los planos generales y cercanos añaden una cámara de inspección.

Vistas: conjunto de Albor, plaza con cámara jugable, ayuntamiento y rampa, viviendas/taberna, muelle/cobertizo, ramal a Praderas, reposo de Bardo/Whiskerwolf, inspección de Nehemías y apoyos cercanos de los tres personajes. Dos secuencias de marcha y frenado: calle de Albor y Canteras.

## Hallazgos y correcciones en la copia aislada

- **Terreno y estructuras:** en las vistas revisadas no se aprecia relieve atravesando las viviendas, el patio o el cobertizo. Se conservan las cotas físicas, la distribución horizontal, las rampas y el muelle de la revisión anterior.
- **Cubiertas:** la capa de respaldo estaba oscura y unos 25 cm bajo la superficie; se veía como huecos negros. Ahora reutiliza textura/normal de paja del proyecto y se acerca a unos 3 cm de la cubierta. Solo se modifica esa capa visual en `mundo/albor/modelos/catalogo_meshy.gd`, con recursos compartidos en caché; sin cuerpos físicos, modelos externos ni nuevas generaciones.
- **Separación en reposo:** los compañeros podían quedar superpuestos. El controlador humano deja un espacio de 95 cm respecto de otros seguidores visibles, cediendo ante Whiskerwolf. Consulta espacio físico y altura antes de desplazarse; no empuja al jugador. La condición de llegada incluye ese espacio para evitar una oscilación entre acercarse y apartarse.
- **Laúd:** desplazamiento editable de transporte hacia la espalda, sin modificar las curvas originales. Se restablece el montaje original durante las interpretaciones de pie, sentado y al caminar. Los contactos originales de las manos vuelven a comprobarse con el estado de interpretación activo.
- **Nehemías:** el globo ambiental tapaba su rostro en planos cercanos. Durante el seguimiento se oculta si no hay entrega, maniobra o decisión pendiente; E y las conversaciones siguen disponibles. Se conserva el encargo de inspección y la condición de compañero, sin conceder reclutamiento final ni reglas de combate.

## Lo que todavía conviene pulir

La malla generada de las cubiertas conserva juntas y pequeños recortes en algunos bordes. El respaldo reduce el aspecto de hueco negro; no sustituye una limpieza artística de esa malla.

Durante la marcha puede haber cruces breves entre el cuerpo del Whiskerwolf y las piernas de un seguidor humano, especialmente cuando ambos recuperan distancia por la misma huella. La separación de llegada corrige el reposo, pero no es un sistema completo de evasión lateral. La secuencia de movimiento conserva esos casos para revisarlos; no se declaran resueltos.

Canteras mantiene su greybox anterior. No se rediseñó ese escenario para esta revisión. Tampoco se cambiaron los clips de caminar o nadar del Whiskerwolf, ni las misiones, canciones, recompensas o guardado de la campaña.

## Evidencia y reproducción

`herramientas/revision_visual_albor_y_compania.gd` reproduce la revisión gráfica, con autorización previa. Once capturas, secuencia de capturas de movimiento y posiciones/estados en `revision.json`. La galería permite recorrer las fases; no es un MP4 continuo ni una medición de FPS.

`herramientas/prueba_detalles_visuales_albor.gd` comprueba separación/reposo, materiales del respaldo y montaje musical. `herramientas/prueba_montaje_bardo_revision.gd` conserva las comprobaciones de dedos, contacto, muñecas y ciclos, configurando los estados reales de interpretación. El comprobador de Albor conserva su validación de materiales Meshy de 2K y reconoce por separado la textura local del respaldo.

**250 controles aprobados, sin fallos**: 13 de la revisión gráfica/capturas, 10 de los detalles corregidos, 171 de montaje/ciclos del Bardo y 56 de Albor. Registros finales y resumen en la misma carpeta de evidencia. La captura no modifica el render pipeline ni los ajustes del proyecto. No se gastaron créditos, no se instalaron recursos y no se trasladaron cambios a la versión jugable.
