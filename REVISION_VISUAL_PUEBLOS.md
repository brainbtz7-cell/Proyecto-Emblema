# Revisión visual de los pueblos · 05/12/2026

El creador pidió buscar habitantes y elementos que hubieran conservado el diseño anterior. Autorizó usar provisionalmente un albatros aprobado para el instructor. Se revisaron las instancias reales de Junco, Albor y Riscabruna, incluyendo personajes que aparecen por misiones. No se rehizo la distribución ni las mecánicas.

## Corregido en este pase

- **Instructores de Junco y Albor:** sustituidos los cuerpos de cilindro/esfera por el albatros articulado de chaleco mostaza, ya existente y aprobado. Su asignación al oficio es provisional; no representa un diseño nuevo específico de instructor. `modelo_visual` queda editable. Se conservan colisiones, posición, interacción E, técnicas, préstamo de armas y clase Guerrero fija.
- **Soportes de práctica:** bastidores originales de madera con cuatro siluetas decorativas de armas de práctica. No son objetos recogibles ni conceden equipo. Mantienen la posición del soporte anterior.
- **Dos tablones de encargos:** madera texturada, avisos y pequeño techo de paja, compartiendo materiales con las casas costeras. Mismas misiones, colisión, alcance E y globo de encargo.
- **Tres empalizadas de Junco:** acabado de madera texturada y lona mate en lugar del shader toon histórico. Geometría, posiciones, montaje, contadores y activación de sus colisiones intactos.

La utilería es geometría original sobre la biblioteca local de Junco. No se descargaron assets ni se modificaron las fuentes de los personajes aprobados.

## Inventario y pendientes

| Lugar | Habitantes revisados | Estado |
| --- | --- | --- |
| Junco | 6: pescador, guardia, jefe pesquero, instructor, tabernera y herrero | Todos con figura articulada importada. Tablón revisado por separado. |
| Albor | 11: vecino, barquero, pescadora, vecino desconfiado, líder, tres vecinos de la entrada, instructor, tabernera y mercader | Todos con figura articulada importada. Tablón y Profeta de misión revisados por separado. |
| Riscabruna | 7: minero, tabernera, herrero, mercader, jefe, vecina y artesano | Los siete ya usan sus modelos caprinos articulados. |

Los **24 habitantes** del inventario inicial no conservan cuerpos de primitivas. El Profeta usa su encapuchado rojo articulado. Las apariciones del jefe durante rescate/acompañamiento y del testigo usan los habitantes modernos. La Nota es un objeto, no un personaje pendiente de rediseño.

Todavía queda trabajo visual:

1. **Arquitectura de Riscabruna:** sus casas, acantilados, caminos y utilería de carga siguen siendo la versión provisional. Requiere una muestra propia antes de extender el estilo; la revisión gráfica previa se había limitado a Junco, Albor y la costa.
2. **Sicario del Cayo:** sigue usando el aldeano genérico de primitivas. Aparece al investigar el cuerpo durante «El testigo silenciado», fuera del pueblo. No se encontró una lámina específica aprobada; se deja pendiente, sin asignarle una especie o apariencia por inferencia.
3. **Oficios con reparto provisional:** guardia, barquero, pescadora, algunos vecinos e instructores reutilizan civiles aprobados conforme a las autorizaciones del creador. Ambas tabernas costeras siguen usando la misma albatros. Tener el modelo actualizado no significa disponer de un diseño único para cada oficio.
4. **Mobiliario y herramientas menores:** interiores, yunque y piezas de herrería aún incluyen geometría sencilla original. Son funcionales y coherentes con el prototipo; faltan detalles propios y acabado final. También quedan el pulido de pesos, gestos por oficio y retopología documentados en HABITANTES_ANIMADOS.md.

Las casas de Junco/Albor, vegetación y ribera ya usan el acabado costero actual; no se detectó otro cuerpo antiguo de NPC dentro de estos pueblos. Esto no declara aprobado el arte final de todos sus elementos.

## Comprobación y límites

- Importación final sin errores ni advertencias.
- Auditoría: **32 comprobaciones**, tres estados reconstruidos independientemente —inicio, investigación del cuerpo y confrontación del Profeta—, sin fallos. Se registran las escenas visuales, esqueletos, primitivas y materiales históricos. Ninguna malla de los pueblos analizados usa el shader toon histórico tras este pase; esto es un diagnóstico de materiales, no un juicio artístico automático.
- Instructor: **34 comprobaciones** sin fallos, incluyendo diálogo real, entrenamiento, elección confirmada de técnica, bloqueo de armas, cambio entre estilos aprendidos, guardado/carga aislados y arma en combate. Se actualizó un índice obsoleto de la herramienta de prueba; las opciones del juego no cambiaron.
- Pueblos completos: **41 comprobaciones** sin fallos, entradas/salidas, recorridos, interiores, tabernera, bloqueos por misiones y compatibilidad de posiciones antiguas.
- Herramientas históricas de movimiento/cámara/agua y encargo del pescador completas, sin errores ni advertencias en esta ejecución. El encargo termina con `ENCARGO_V2_FINAL: true`.

**Godot se ejecutó exclusivamente sin ventana.** No se abrió el editor gráfico, el juego gráfico ni el depurador. Las imágenes siguientes son revisiones de las fuentes reales con Blender en segundo plano, no capturas de la cámara de juego. Falta la revisión artística jugando de la integración. Datos temporales separados; partida personal intacta.

## Archivos y edición

| Archivos | Función |
| --- | --- |
| `personajes/instructor_de_estilos.gd`, `.tscn` | Figura intercambiable, soporte y colisiones conservadas. |
| `personajes/tablon_de_junco.tscn` | Apariencia compartida por ambos tablones. |
| `mundo/salbruma/defensa_de_junco.tscn` | Solo materiales de empalizadas. |
| `mundo/pueblos/modelos/` | Dos GLB y texturas/importaciones generadas. |
| `arte_fuente/servicios_pueblos/` | Fuente Blender editable, procedencia e inventario de esta revisión. |
| `herramientas/blender/construir_utileria_servicios.py` | Reconstruye únicamente los dos accesorios nuevos. No regenera habitantes o casas. |
| `herramientas/blender/renderizar_servicios_pueblos.py` | Revisión de fuentes en segundo plano. |
| `herramientas/auditar_visuales_pueblos.gd` | Inventario reproducible, con directorio de salida como argumento. |
| `herramientas/prueba_instructores.gd` | Prueba actualizada y aislada. |
| `ESTADO_Y_PROXIMOS_PASOS.md`, `CAMBIOS_CODEX.md`, `PENDIENTES_DOCUMENTACION.md`, `HABITANTES_ANIMADOS.md`, `LEEME.md` | Continuidad y límites de lo provisional. |

Para probar: **Jugar_Proyecto_Emblema.cmd → Continuar**, entrar en Junco o Albor y hablar con el instructor usando E. No hace falta reiniciar la partida. Para un diseño propio futuro, cambiar `modelo_visual` del instructor sin tocar el entrenamiento.

Imágenes de revisión: `../AuditoriaPueblos20261205/Galeria/instructor_albatros.png` y `../AuditoriaPueblos20261205/Galeria/tablon_costero.png`. Registro completo de las instancias: `arte_fuente/servicios_pueblos/inventario_visuales.json`.
