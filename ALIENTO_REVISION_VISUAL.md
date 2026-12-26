# Aliento · revisión visual de personajes y salvación

Revisión gráfica expresamente autorizada, realizada en la copia aislada. Se cargaron una sola Kharzun y sus figuras reales por pasada, con perfiles temporales. Se preparó el checkpoint anterior a El Marcado: no se volvió a recorrer todo el prólogo ni se modificaron partidas habituales.

[Galería de ocho capturas finales](arte_fuente/revision_aliento/index.html).

## Hallazgos corregidos

1. El peto ocultaba dos trazos y el Portavoz parecía llevar una sola curva. Aliento se sitúa ahora en piel libre de la garganta, a 1,60 m en el espacio de enlace del modelo, con un tamaño de 12 × 7,5 cm. Los tres trazos quedan visibles en reposo y locomoción. La marca sigue los mismos pesos de piel; no se cambian rig, clip, agarres ni texturas originales.
2. El dibujo se reflejaba horizontalmente al aplicarlo al Portavoz. Se corrigió la proyección: la lectura frontal coincide con la lámina y el símbolo del Marcado queda girado 180°, sin una reflexión adicional.
3. La región de referencia incluía parte de la palabra «Portavoz», que dejaba dos pequeños puntos sobre la piel del Marcado. Se excluye esa esquina, ajena al glifo, y se afina el umbral del contorno. El PNG aprobado no se edita.
4. Se recupera la codificación correcta de algunos comentarios y un aviso del módulo de marcas, sin cambios al diálogo narrativo.

## Qué se revisó

- Lectura de cada uno de los tres trazos, tanto en Portavoz como en El Marcado; contraste de capturas con/sin la superficie para detectar ocultamientos reales por armadura/barba.
- Reposo, clips de marcha/carrera/ataque y movimiento continuo mediante el controlador visual usado en la partida. La deformación del cuello es normal; una postura de ataque puede ocultar parte de la garganta por la cabeza o el brazo.
- Una sola marca por figura y por copia en la arena del combate actual.
- Encuentro narrativo real de **tres rondas completas**; el motor pasa a su índice de ronda 4 al resolver la derrota prevista. Resplandor progresivo, fundido y despertar real en la posada, con control recuperado.
- La emisión llega a 1,6 y vuelve a cero al despertar. Se conservan color, ubicación y tiempos de la iluminación general de salvación; no se añade otra coreografía de cámara al juego.

Los primeros planos son una cámara de inspección usada solo por el comprobador. La captura de la arena muestra la cámara habitual. No se debe confundir esta revisión con un cambio del encuadre de la salvación en el juego.

## Evidencia y límites

Pasada final: **131 controles gráficos**, incluidos controles repetidos de encuadre/presencia durante el movimiento y las capturas; no son 131 combates. Quince capturas originales, ocho seleccionadas sin editar. Registro final y resultado sin errores/avisos del motor, salvo el aviso raíz de certificados si lo emite Windows. Las dos primeras pasadas quedan como antecedentes descartados por los defectos corregidos.

Comprobación posterior sin ventanas: marcas 27 y salvación 31, más arranque. Superficie actual de 280 vértices; la separación máxima medida en los 14 clips sigue por debajo de un milímetro. Perfiles y directorios de evidencia en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/AlientoVisual`.

El Marcado mantiene su figura provisional; esta revisión valida su marca y no aprueba un diseño definitivo del personaje. Título y Documento Maestro conservados. Sin generaciones, créditos Meshy ni publicación remota. Las ventanas de revisión quedan cerradas.

## Orden acordado para continuar

1. Perspectivas coherentes de los personajes que ya tienen diseño aprobado, para que el creador los lleve a Meshy. Partir de las láminas aprobadas, no de los maniquíes de prueba.
2. Diseños nuevos de Antico, el Veterano de Guerra y los habitantes, revisados antes de preparar sus vistas o generar modelos.

## Incorporación al juego principal

Correcciones trasladadas después de terminar la revisión gráfica y guardar su commit aislado `0cbfd8f`. **58 controles ligeros y arranque aprobados otra vez en el principal**, con perfiles temporales y sin ventanas. Respaldo estable: `codex/respaldo-aliento-visual-3ecc8fc`. Partidas habituales y sus copias, perfil aislado, proyecto y lanzadores idénticos por SHA-256. Mismo acceso «Proyecto Emblema - Jugar»; no hace falta iniciar una partida nueva para ver estas correcciones de la marca.

Manifiesto de 25 archivos, respaldo y registros: `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/AlientoVisual/integracion`. Sin publicación remota.
