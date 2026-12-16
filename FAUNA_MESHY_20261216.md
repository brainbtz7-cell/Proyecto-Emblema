# Uscita, Escarión y manos libres · 16/12/2026

**Lote posterior del mismo día:** Escarión y las variantes especiales de ambas especies ya usan los nuevos GLB y cinco clips preparados. También se incorporaron sus Anómalos, Krabchio, Desgarracarnes y Serrabeak. [Estado vigente, reparaciones, capturas y pruebas](LOTE_FAUNA_MESHY_20261216.md). El Uscita común conserva sus siete clips recibidos. Los apartados inferiores describen la integración anterior.

**Actualización posterior del mismo día:** revisión visual completada con autorización y correcciones de apoyo/rendimiento. [Resultado, video y límites](REVISION_VISUAL_Y_RENDIMIENTO_20261216.md). El apartado de validación inferior describe el estado de la integración inicial.

Los modelos descargados por el creador sustituyen las figuras anteriores en sus escenas habituales. Se aplican en exploración, encuentros y ejemplares especiales de las cacerías, sin cambiar estadísticas, premios, temporizadores de reaparición ni colisiones. No hace falta empezar otra partida: cerrar y volver a ejecutar el juego.

## Archivos recibidos

| Animal | Fuente local en Desktop/Emblema | Adaptación |
| --- | --- | --- |
| Uscita | `Meshy_AI_Uscita_animated_All_animation.zip` | FBX animado, 33 huesos y 55.646 vértices |
| Escarión | `Meshy_AI_Escarion_20261216_animate.glb` | GLB con 62 huesos y 73.863 vértices, sin clips |

Los originales permanecen intactos fuera del repositorio. [Procedencia, hashes y conversión](arte_fuente/fauna_meshy_20261216/procedencia.json). No se generaron modelos ni se consumieron créditos Meshy.

## Animaciones

**Uscita:** usa `deer_idle`, `deer_walk` y `deer_run` para reposo, marcha y carrera. También conserva `deer_idle01`, `fawn_run01`, `fawn_walk02` y `horse_Swim_Forward` en su biblioteca. El nado recibido no habilita una conducta acuática nueva para la fauna. Los clips conservan sus nombres y se importan a 60 muestras por segundo; el FBX venía a 30. El ritmo de marcha se adapta a la velocidad real del actor. La animación no desplaza su controlador.

**Escarión:** el archivo no contiene animaciones. El adaptador conecta sus patas, cabeza y cola al sistema articulado existente: respiración/reposo, marcha con apoyo de patas, preparación, embestida, guardia, impacto y caída. Respeta los ejes reales entre articulaciones del rig recibido, en lugar de asumir que todos los huesos apuntan hacia su eje Y. Son movimientos provisionales, no clips de Meshy ni animaciones nuevas de estudio.

**Combate:** ninguno de los archivos trae ataques, impactos o muerte específicos. Se reutilizan los gestos y tiempos existentes, con preparación, contacto y recuperación; no se añaden cálculos de daño ni turnos desde la figura. Las cornamentas y placas de los ejemplares especiales se anclan ahora al rig correspondiente.

## Ajustes manuales

Las escenas pequeñas [Uscita](fauna/modelos/aprobados/uscita.tscn) y [Escarión](fauna/modelos/aprobados/escarion.tscn) conservan la ruta que usa el juego. Dentro de `Visual` se puede ajustar la escala y orientación del modelo recibido. Valores iniciales: Uscita ×2,4 y Escarión ×0,5, ambos orientados hacia −Z. Los GLB anteriores siguen disponibles como respaldo.

El [adaptador](fauna/figura_fauna_meshy.gd) expone clips, velocidad de referencia, umbral de carrera, equivalencias de huesos, región de plantas y compensación de apoyo. El Escarión también hereda longitud/altura de paso e intensidad de ataque de `FiguraFauna`. El apoyo mide una selección de vértices de las plantas, con margen inicial de 4 mm y ajuste máximo de 18 cm; no modifica las colisiones. La carrera nativa mantiene sus fases aéreas.

Los materiales usan sus mapas PBR originales en versiones de juego de hasta 2048 × 2048. Color, normal y metal/rugosidad quedan junto a cada GLB en `fauna/modelos/meshy`. La conversión reconstruye las conexiones PBR del FBX y acorta los nombres de imágenes para evitar rutas excesivas en Windows. Al abrir Godot, el editor registra estos recursos nuevos normalmente; no se importó el proyecto entero durante esta tarea.

## Manos al correr

Se aplica una curvatura leve del 25 % de las formas de dedos existentes, mezclada en 0,20 s, solamente al correr sin arma en las manos y sobre suelo. Se libera al caminar, detenerse o nadar. No añade giros de muñeca, altera los hombros ni cambia los agarres de combate. Las armas siguen ocultas en exploración y retrato de equipo.

Los valores `dedos_relajados_carrera` y `mezcla_dedos_libres` están en el [perfil del protagonista](jugador/perfil_animaciones_meshy.gd). Se trata de formas de malla reversibles; el protagonista no recibió huesos independientes de falanges ni nuevos clips de descanso.

## Verificación y límites

- 37 controles de fauna aprobados: actores reales, esqueleto, clips, orientación −Z, reposo/marcha, apoyo en plano durante más de un ciclo, conservación del controlador, gestos, caída/restauración, rasgos especiales y duplicación en la arena habitual.
- 24 controles de locomoción aprobados, incluidos dedos de ambas manos parcialmente curvados al correr, muñecas intactas, apertura al caminar, nado, transiciones y reposo contra una pared.
- La regresión de armas ocultas pasó sus 37 controles durante esta tarea.
- Importaciones puntuales de los dos modelos en un proyecto aislado. Pruebas sin ventanas y con perfil temporal. Sin errores de script en los registros finales; persiste el aviso del almacén de certificados de Windows, ajeno a esta adaptación.

No se realizó revisión gráfica ni se abrió el debugger. Falta evaluar visualmente materiales, escala, deslizamiento de patas sobre relieve y calidad artística de los gestos provisionales. Los controles numéricos de apoyo no sustituyen esa revisión. Whiskerwolf, malla del protagonista, reglas de clases, mapa y partida habitual se conservan.
