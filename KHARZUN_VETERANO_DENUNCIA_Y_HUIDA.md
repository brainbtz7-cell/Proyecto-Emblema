# Veterano, denuncia de Antico y huida de Kharzun

Implementado en la copia aislada `codex/ajustes-companeros-20261217`. El juego principal permanece en `564c37c`; esta revisión todavía no se trasladó a su acceso habitual.

## Cómo probar

Abrir `C:/Users/Emi/Desktop/Emblema/Probar_Kharzun_Aislado.cmd`.

- **Nueva partida:** clase/subclase → nombre → primera visión → habitación. El Veterano inicia la conversación y presenta el día de prueba. Después se retira; vuelve a aparecer en el coliseo únicamente después del segundo duelo.
- **Continuar en la posada después de la salvación:** el mismo Veterano explica la denuncia de Antico y advierte de la expulsión. Tras la conversación empiezan las viñetas.
- **Continuar una lectura interrumpida:** se recuperan la línea del diálogo o la página y las viñetas ya reveladas. No se repiten las recompensas.
- **Partidas que ya llegaron a Salbruma:** permanecen allí. No se las devuelve al prólogo ni se reemplaza ese progreso.

Los dos accesos usan versiones distintas. El acceso «Proyecto Emblema - Jugar» mantiene por ahora el bloque anterior y su salida temporal. No se ha modificado ninguna partida habitual ni el perfil jugable aislado para realizar estas pruebas.

## El mismo Veterano en ambos momentos

Se reutiliza el NPC existente del coliseo, sin duplicarlo. En la habitación aparece orientado hacia el protagonista; al terminar la presentación se vuelve hacia la puerta y se retira. En la posada es quien nos advierte y, al terminar, mira hacia la salida.

Los **13 parlamentos de presentación y 16 de advertencia aprobados** están en [dialogos.json](mundo/kharzun/cierre/dialogos.json). El nombre del jugador se incorpora al texto. El Veterano no conoce ni explica el acuerdo entre Antico y El Marcado.

## Viñetas y conexión con Salbruma

Dos páginas diferentes, con cuatro ilustraciones cada una:

| Página | Disposición | Lectura |
| --- | --- | --- |
| Denuncia | Columna alta a la izquierda, dos paneles a la derecha y franja inferior | Antico acusa; orden de expulsión; búsqueda; salida de la posada. |
| Huida | Franja superior, dos paneles centrales y franja inferior | Persecución; huida de la ciudad; Kharzun queda atrás; llegada a Bajíos. |

La primera viñeta espera 1 segundo. Las siguientes se revelan con clic, Enter o Espacio, respetando un tiempo breve de aparición/lectura. Las viñetas permanecen acumuladas, con textos interiores; el entramado metálico solo aparece una vez completada cada página. Esc pausa la secuencia. No permite saltarse el cierre.

La acusación es «Su presencia pone en peligro a Kharzun». La autoridad permanece fuera de cuadro, sin delito ni gobernante nuevo. La huida termina en una elipsis: **no se establece ni muestra el medio exacto del traslado a Salbruma**. Se conserva el agua parda de Kharzun. Estas páginas no presentan a La Voz ni cambian su revelación posterior mediante el Bardo.

Al terminar, el último panel se amplía y funde; se prepara Salbruma y se abre Bajíos automáticamente. Esta revisión no ofrece «Continuar a Salbruma (prueba)», ni desde Antico ni desde la habitación. El servicio anterior se conserva internamente para compatibilidad y para reutilizar su preparación de escena, sin exponer el atajo en el flujo nuevo.

## Guardado y recuperación

Cada línea completada y cada panel se confirman en el guardado. Si falla una escritura, no se adelanta el estado y se permite reintentar. La denuncia cambia `posada` a `huida`; el cierre completo confirma `huida_kharzun`, termina el origen y registra el destino en una sola escritura.

Se conservan nombre, clase, subclase, nivel, experiencia, vida, inventario y equipo. No se inventan premios, niveles ni EXP adicionales. Un destino Salbruma ya guardado se protege de sobrescrituras. Si falla la preparación o apertura del destino, se puede reintentar o usar Continuar después del punto confirmado.

## Qué se puede modificar

- [ajustes.tres](mundo/kharzun/cierre/ajustes.tres) / [ajustes.gd](mundo/kharzun/cierre/ajustes.gd): posiciones del Veterano, despedida, espera, aparición, pausas y fundidos.
- [dialogos.json](mundo/kharzun/cierre/dialogos.json): los diálogos aprobados.
- [paginas.json](mundo/kharzun/cierre/paginas.json): composición, textos, imágenes, regiones de cada ilustración y encuadres.
- [controlador.gd](mundo/kharzun/cierre/controlador.gd): continuidad y recuperación del relato.

## Ilustraciones y límites

Dos originales generados con la herramienta de imágenes integrada, usando las referencias aprobadas de rostro, arquitectura y costa. Se conservan sin editar los píxeles; el juego toma cada cuadrante y compone sus páginas mediante regiones de textura. [Referencias, instrucciones y huellas de los archivos](arte_diseno/kharzun/cierre_v1/PROCEDENCIA.md).

![Cuatro ilustraciones de la denuncia](interfaz/narrativa/arte_cierre/denuncia.png)

![Cuatro ilustraciones de la huida](interfaz/narrativa/arte_cierre/huida.png)

Estas láminas fuente **no son capturas del juego ni su disposición final**. Antico ilustrado y los detalles secundarios siguen siendo provisionales; no constituyen un nuevo modelo 3D aprobado. El Veterano mantiene el modelo que ya tenía. Sin audio nuevo, recursos de Meshy ni créditos gastados en Meshy.

## Verificación realizada

**360 controles ligeros aprobados**, ejecutados sin ventanas y con perfiles temporales:

| Prueba | Controles |
| --- | ---: |
| Flujo completo del cierre: Veterano, guardado, recuperación, errores y viaje real con destino ligero | 35 |
| Composición de las dos páginas; texto interior y legible a 640×480, 1280×720 y 1920×1080 | 63 |
| Bordes y espera inicial de las viñetas previas | 69 |
| Viñetas ilustradas anteriores | 51 |
| Primera visión | 8 |
| Cueva, tres rondas y salvación | 58 |
| Compatibilidad de la salida anterior | 45 |
| Encuentro de Antico | 31 |

También se comprueba el arranque con el verificador del proyecto. No se abrió editor, juego o debugger, no hubo capturas fuera de pantalla y no se cargó el mundo completo en las pruebas del cierre. Registros externos: `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/CierreNarrativo`.

**Revisión visual posterior completada:** Veterano reubicado para entrar completo en la cámara y cartelas/encuadres ajustados. 42 controles gráficos del recorrido y 13 adicionales de la retirada sin rótulo/restauración en el coliseo, con 19 capturas seleccionadas de los dos diálogos, páginas y llegada automática a Salbruma; después se repitieron 98 controles ligeros afectados. [Galería, correcciones y límites](KHARZUN_CIERRE_REVISION_VISUAL.md). Falta la conformidad del creador sobre estas capturas antes de incorporar el bloque al principal.
