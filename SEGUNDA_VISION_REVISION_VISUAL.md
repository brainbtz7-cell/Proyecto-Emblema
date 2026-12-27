# Segunda visión · revisión gráfica autorizada

**Estado vigente: incorporado al juego principal y verificado.** [Guía de integración](INTEGRACION_SEGUNDA_VISION_Y_MODELOS.md). Los estados aislados de las secciones siguientes describen la preparación y revisión previas.

Completada en la copia aislada. **55 controles gráficos y 220 controles sin ventanas correctos**, con perfiles temporales. Ventanas cerradas sin errores o avisos. [Capturas reales](C:/Users/Emi/Desktop/Emblema/Codex/Entregas/Segunda_Vision_Kharzun_Revision_Visual/index.html).

## Qué se revisó

- Negro inicial de un segundo, primera viñeta y entrada acumulativa por clic y teclado.
- Los seis encuadres, el llamado personalizado, los ojos rojos y la reacción del Portavoz.
- Ausencia de bordes anticipados; entramado después de las seis apariciones.
- Textos interiores y legibles a 1280 × 720, 1024 × 768 y 800 × 600.
- Última interacción, ampliación de regreso y liberación de la interfaz.
- Activación al salir físicamente del coliseo, posición/vida/EXP conservadas y avance a `mision_antico` escrito en el archivo temporal real.
- Antico disponible y conversación mediante E junto al NPC; el nombre de la Voz sigue sin revelarse.

La prueba prepara explícitamente la fase del coliseo y su reconocimiento; no vuelve a ejecutar los duelos. El checkpoint final parte de N1/55 EXP, recibe los 25 de la prueba y queda N1/80 antes de la visión. El lector no concede experiencia adicional. Antico y los figurantes todavía usan los modelos provisionales existentes, pendientes de los 3D del creador.

## Corrección visual

Durante la primera inspección, las cartelas anteriores quedaban por encima del coliseo al ampliarse. Ahora se desvanecen durante el primer 18 % del cierre; el coliseo se amplía entre el 18 % y el 72 %, y el resto del tiempo se usa para el fundido. **Duración total conservada: 2,5 s.** No se cambian diálogos, imágenes, disposición, trama o pausas de lectura. Un fallo de guardado restaura la página y sus cartelas para poder reintentar.

El lector compartido conserva opacidad de diálogo 1 por defecto, y la reinicia al cargar una página o mostrar un error. La primera visión y el despertar mantienen su comportamiento. Las comprobaciones posteriores a la corrección suman 220: 67 de segunda visión/fundido, 51 de ambas páginas iniciales, 71 de bordes/espera y 31 de Antico/guardado.

## Evidencia y alcance

La pasada gráfica final es `mundo_v3_final`, con 14 PNG originales. Registros y manifiesto: `arte_fuente/segunda_vision_revision_visual/` y `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/SegundaVisionVisual`. Los intentos previos se conservan como antecedentes y no se publican como capturas finales. El fallo inicial de declaración del comprobador y el checkpoint previo corregido no forman parte del resultado aprobado.

Se inspeccionaron las capturas de la página, la aparición parcial, formatos menores, la transición y la conversación posterior. No se generaron ilustraciones nuevas ni se editaron los píxeles de las capturas. Se comprobó el cierre normal del proceso gráfico. No se modificaron el principal, sus fuentes relevantes comprobadas por SHA-256, los perfiles jugables habituales, los accesos o el Documento Maestro. Sin créditos Meshy o publicación remota.

La segunda visión y esta corrección quedan **solo en la copia aislada**, listas para su incorporación posterior al principal. Prueba manual: `C:/Users/Emi/Desktop/Emblema/Probar_Kharzun_Aislado.cmd`; un guardado que ya pasó a Antico no se rebobina.
