# Habitantes animados · 29/11/2026

Revisión facial posterior del Bardo, 05/12: nariz integrada en el rostro, pómulos/mandíbula y rasgos finos ajustados desde la lámina aprobada. Modelo normal y copia musical actualizados, cuerpo/restos de huesos conservados por comprobación. Detalles y límites en ENCUENTROS_PREVIOS_BARDO.md; no cambia el animador general de habitantes.

## Ajuste posterior de hombros · 05/12/2026

La devolución del creador pide mejorar la coincidencia de hombros del instructor. Ambos usan ahora `instructor_albatros.tscn`, copia de mostaza con mangas redondeadas y canesú cerrado del chaleco, 21 huesos y pesos de unión. Los mostaza originales y sus otros usos permanecen intactos. Bardo tiene gestos sociales y una copia musical con laúd separado; el animador común no cambia. Fuentes, imágenes y alcance en ENCUENTROS_PREVIOS_BARDO.md.

## Revisión de pueblos · 05/12/2026

Ambos instructores usan ahora la copia articulada del albatros de chaleco mostaza, provisionalmente autorizada por el creador. No se altera esa fuente ni se crea un diseño propio del oficio. Los 24 habitantes de Junco/Albor/Riscabruna tienen figura articulada; el Profeta también está adaptado. El sicario del Cayo conserva su figura genérica y requiere una referencia específica. Utilería corregida, inventario, pruebas y límites en REVISION_VISUAL_PUEBLOS.md. El reparto civil por oficio y las dos taberneras compartidas siguen siendo provisionales.

## Resultado

Se prepararon copias articuladas de las ocho figuras costeras existentes: pescador con sombrero y caña, jefe pesquero, tabernera, líder de Albor, anciano, vestido salvia, civil gris y chaleco mostaza. Se conserva el reparto provisional autorizado por el creador. No son reconstrucciones de los personajes: los originales estáticos permanecen intactos.

Cada copia tiene 21 huesos y pesos editables para cuerpo, cabeza, brazos, manos, piernas, pies, bajos de las prendas y ojos. Se conservaron geometría, materiales y dimensiones en reposo; no se redujo la malla ni se agregó vestuario o equipo. La caña y sus accesorios siguen la mano correspondiente. Los dos lados de faldas/abrigos tienen pesos separados.

La animación procedural compartida añade respiración discreta, pequeñas variaciones de mirada y brazos y parpadeo. El jefe durante rescate/acompañamiento activa pasos articulados al desplazarse. El animador **observa** el movimiento existente: no cambia rutas, velocidades físicas, distancias de seguimiento, colisiones, interacciones o condiciones de misión. Los habitantes que permanecen en sus puestos no salen a pasear.

## Integración y límites

`FiguraHabitante` detecta el desplazamiento real de su instancia, mezcla marcha/carrera y ajusta los pies con IK de dos segmentos. Los apoyos excluyen el cuerpo propio; la tabernera referencia su cuerpo independiente. Los traslados grandes al cargar o reunirse con el protagonista se tratan como reapariciones. La pausa congela las animaciones; ocultar una figura restaura su reposo. La figura tendida del testigo permanece inmóvil.

Se usa un generador aleatorio local para los parpadeos, sin consumir el azar de combates o fauna. Cada instancia tiene su propio esqueleto. El helper IK reutilizable no modifica los animadores anteriores del Portavoz, robusto o fauna.

Se conservaron los servicios, diálogos y guardado existentes. Las dos tabernas siguen usando provisionalmente la misma albatros, como autorizó el creador. El prefab de taberna y los habitantes de Salbruma apuntan a las nuevas escenas; los GLB estáticos siguen disponibles como referencia o alternativa. La escena grande `salbruma.tscn` solo cambia referencias visuales; no cambia posiciones, geometría o dimensiones del mundo. Tampoco cambia `project.godot`, el Documento Maestro ni la partida personal.

Esta es una primera pasada de animación para revisión. Retopología/UV finales, pulido de pesos en hombros/ropa/manos y gestos específicos por oficio siguen pendientes. No se implementaron diálogos nuevos, rutinas de aldeanos, tiendas, precios, recetas o recompensas. Capitán/otras variantes y fauna de hábitats futuros mantienen sus pendientes.

## Probar y editar

Abrir el acceso habitual **Jugar_Proyecto_Emblema.cmd → Continuar**. Los habitantes presentes respiran y parpadean; los pasos del jefe aparecen durante el rescate o su acompañamiento en la investigación de Albor. No hace falta reiniciar ni alterar misiones para aplicar estos visuales. Las muestras separadas permiten revisar la marcha sin adelantar la partida.

| Archivo | Uso |
| --- | --- |
| `personajes/modelos/habitantes/animados/<figura>.tscn` | Visual reusable y ajustes de animación. |
| `personajes/modelos/habitantes/animados/<figura>.glb` | Copia importada con piel y esqueleto. |
| `arte_fuente/habitantes_animados/<figura>.blend` | Fuente editable del rig y pesos. |
| `arte_fuente/habitantes_animados/procedencia.json` | Fuente estática, SHA-256, vértices y validación de pesos por figura. |
| `herramientas/blender/preparar_habitantes_animados.py` | Generador de las copias; no sobrescribe originales estáticos. |
| `personajes/figura_habitante.gd` | Animador común, detección de movimiento y protección de figuras ocultas/tendidas. |
| `nucleo/ik_de_dos_huesos.gd` | Resolución visual de la cadena de apoyo. |
| `herramientas/prueba_habitantes_animados.gd` | Comparación de geometría, ciclo de pasos e integración. |

Desde el Inspector se ajustan respiración, mirada, balanceo de brazos, intervalo/duración del parpadeo, largo/altura de paso, ajuste de suelo, ritmo máximo y umbral de traslado. `animaciones_activas` permite comparar con la pose original. No se incluyen clips horneados: los gestos se calculan en Godot.

Antes de regenerar una copia editada a mano, guardarla aparte: el generador conserva los originales estáticos, pero reemplaza sus propias copias animadas.

## Verificación

- **63/63** comprobaciones nuevas con render: volumen exacto en reposo frente a cada original, 21 huesos/poses finitas, ausencia de colisiones extra, flexión de rodillas durante un ciclo completo, deformaciones acotadas, parpadeo, pausa, ocultación y testigo tendido.
- Se comprueban las once apariciones de habitantes y dos taberneras del mundo, activación por desplazamiento real y reunión/carga sin pasos instantáneos. Las ocho fuentes originales mantienen su SHA-256 y no hay vértices sin peso.
- **53/53** de ambas tabernas: entrada/salida física, E, curación, colisiones y restauración de cámara, guardado aislado y continuación.
- Investigación completa de Albor por interacciones reales: testimonios, cuerpo/nota, acompañamiento, profeta, cierre y misión siguiente; sin fallos.
- Movimiento/cámara/agua y encargo del pescador con ocho combates, avance y entrega, en GPU; sin errores. Importación y lanzador comprobados sin errores de compilación.
- La herramienta de muestras anima las dos tandas y pasó **48/48** verificaciones de galería. Capturas y GIF en `../HabitantesAnimados/`. Son muestras sobre el lugar, no rutinas de paseo añadidas al juego.

La medición de forma compara los vértices transformados reales: la caja aproximada de algunas piezas estáticas rotadas exageraba sus límites. Para la marcha se revisa un ciclo completo; una sola captura puede coincidir con la rodilla extendida. No se confunde tener huesos con validación visual: también se inspeccionaron las poses renderizadas y la secuencia de pasos.

La prueba antigua de investigación conserva la advertencia heredada de cuatro ObjectDB al cerrar. Las pruebas nuevas de habitantes y tabernas no presentan errores de scripts o materiales. Trabajo local, sin assets externos, instalaciones o publicación remota.

## Continuación: oficios específicos

Se agregan mercader de Albor y herrero de Junco con fuentes propias, vestuario por sus láminas y rig/animador compartido. Son presencia ambiental; los servicios de economía siguen abiertos. El catálogo de copias articuladas pasa de ocho a diez entradas, conservando las ocho anteriores. Ver `OFICIOS_COSTEROS.md` para ubicación, alcance y pruebas.
