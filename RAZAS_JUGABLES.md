# Razas y naciones jugables

## Decisión anatómica vigente · 08/12/2026

El creador precisó que solo Depredadores y Abisales conservarán cola acuática sin piernas. Aclaró expresamente que «Abisales» corresponde a **Volthyr / Eléctricos, Soberana Abisal**, no a la antigua subraza Abisal independiente que la documentación dejaba en evaluación.

| Nación | Anatomía de la adaptación jugable |
| --- | --- |
| Klaimyr / Bastiones | Adaptación con piernas, como el protagonista vigente |
| Nerakai / Depredadores | Cola acuática, sin piernas |
| Vaelith / Glaciales | Adaptación con piernas |
| Venyrix / Aguja | Adaptación con piernas |
| Volthyr / Eléctricos | Cola acuática, sin piernas |

Esta decisión posterior reemplaza para la adaptación jugable la regla visual antigua que exigía cola sin piernas para todos. No modifica las reglas de clase, estadísticas, recompensas, narrativa de origen ni los documentos originales. No se agregan aptitudes raciales, restricciones de clase o prólogos por inferencia. Las clases iniciales por nación siguen pendientes de diseño.

## Primer paso: muestra de Nerakai

Referencia directa: `C:/Users/Emi/Desktop/Emblema/Depredador masculino.png`, «Colmillo Abisal». Identidad en Razas y Naciones y Biblia Visual: cocodrilo marino, paleta oscura rojiza, placas integradas, ornamentación gris limitada, aletas de antebrazo y cola bifurcada. Rastreador Óseo es un diseño reservado y no se utiliza como apariencia estándar.

La muestra es una adaptación original provisional, **no un modelo aprobado ni un reemplazo automático del Portavoz**. Se revisa por separado antes de conectarla al selector de la aventura. No declara integradas las otras cuatro apariencias. Fuente editable en `arte_fuente/razas_jugables/nerakai/colmillo_abisal.blend`, exportación en `personajes/modelos/nerakai/colmillo_abisal.glb` y constructor reproducible en `herramientas/blender/construir_nerakai.py`.

El rig tiene raíz, torso, cabeza, brazos/manos y once segmentos de cola. No contiene muslos, piernas ni pies ocultos. Tres clips de ensayo —Reposo, Deslizamiento y Nado— permiten evaluar la deformación; no sustituyen la locomoción o física del protagonista actual. Los clips y el material no conceden mecánicas de combate o natación nuevas.

Abrir `Ver_Nerakai.cmd` desde Emblema. El visor ofrece 1/2/3 para los clips, Espacio para pausa, clic derecho y arrastre para girar, rueda para acercar, F para rostro, R para cuerpo y Esc para cerrar. Usa perfil separado, no crea un Jugador ni carga o escribe la partida habitual. `/comprobar` realiza importación y apertura sin ventanas. Los renders de revisión se guardan fuera del repositorio, en `Codex/RevisionNerakai20261208`.

## Siguientes trabajos

Revisión artística del Nerakai; ajustar su fidelidad antes de integrarlo. Después: agarres para las armas existentes, equipo visible adaptado a su anatomía, réplica de arena e inventario, elección persistente de nación y compatibilidad con guardados históricos. Volthyr debe conservar su cola y partir de Soberana Abisal; Vaelith y Venyrix requieren sus propias adaptaciones con piernas. No recolorear al Klaimyr para presentarlo como un modelo distinto.

## Verificación de la muestra

`herramientas/prueba_nerakai.gd`: 13 comprobaciones sin fallos en Godot 4.7.2, sin ventana: un rig independiente, once huesos de cola sin piernas/pies, manos, mallas/materiales/piel, tres clips con deformación real y copia sin alterar el original. Visor y menú habitual importan y abren sin errores. Movimiento/agua/reaparición y entrega histórica completos; persiste QA-03 de cuatro ObjectDB al salir del ensayo de movimiento. No se abrió el depurador ni se usó el guardado personal.

La muestra tiene 13 mallas agrupadas por material y aproximadamente 135.500 triángulos. Es un estudio, pendiente de retopología y optimización antes de poblar el juego con copias. Los renders de Blender permiten revisar formas y paleta; no equivalen a una captura del juego o a una aprobación artística. Blender guardó la fuente y el GLB; su generación de miniatura auxiliar de archivo falló en la caché local, sin impedir los archivos de trabajo o los renders.
