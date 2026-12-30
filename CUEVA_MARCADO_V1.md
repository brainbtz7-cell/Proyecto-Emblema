# Cueva y primer encuentro con El Marcado · V1 aislada

**Cuatro viñetas y salvación de El Marcado en el juego principal.** El impacto abre las cuatro ilustraciones de avance manual. La última se amplía y funde con el Portavoz en 3D, con los brazos relajados y la postura sostenida durante el empalme. El ascenso continúa con el halo dorado de Aliento hasta el despertar en la posada. Mismo acceso habitual. El lote pasó 23 comprobaciones gráficas y 155 funcionales en la copia aislada. El traslado se comprobó por huellas de archivo, sin ejecutar Godot.

> Revisión gráfica posterior completada con autorización: [resultados y correcciones](CUEVA_REVISION_VISUAL.md), con [doce capturas finales](arte_fuente/cueva_revision_visual/index.html). Los 174 controles inferiores y su alcance sin ventanas corresponden a la construcción inicial.

Construcción solicitada por el creador sobre el plano V1 aprobado. Solamente en `C:/Users/Emi/.codex/worktrees/ajustes-companeros/EmblemaGodot-Revision`, rama `codex/ajustes-companeros-20261217`. La carpeta habitual mantiene `a6a5373`, sin cambios a sus archivos, lanzador o perfiles. Sin publicación en GitHub, generaciones Meshy, créditos o cambios a Windows.

## Cómo probar

Abrir `C:/Users/Emi/Desktop/Emblema/Probar_Kharzun_Aislado.cmd` y usar Continuar con el perfil aislado. Tras aceptar «La patrulla desaparecida», seguir la brújula al extremo norte de la calle próxima a Antico. **E · Entrar en la cueva prohibida** conduce al vestíbulo; desde allí se puede regresar con E antes del encuentro.

Recorrer el pasaje hasta la presencia de la cámara y usar E. El Marcado pronuncia una frase ya recogida en el Maestro y comienza el combate normal. Cada ronda incluye las acciones de ambos combatientes y después los daños pasivos, respetando su orden de Iniciativa. Tras la tercera ronda se resuelve la derrota narrativa, sin Reintentar ni otro botón de cierre; la Marca resplandece y el fundido lleva a la habitación de la posada.

El bloque termina al despertar. La denuncia de Antico, las viñetas de huida y el traslado canónico a Bajíos son la siguiente continuación. El origen no se marca como completado ni se concede el nivel 2 todavía. Antes de entrar, Antico conserva su salida temporal a Salbruma para pruebas; la versión principal conserva el comportamiento anterior.

Si el perfil aislado ya continuó a Salbruma, esta revisión no lo redirige ni borra su partida. Para recorrer el nuevo bloque se necesita un guardado de Kharzun o una nueva partida en ese perfil separado. No copiar un guardado de ensayo encima del habitual.

## Recinto y ambiente

- Vestíbulo, pasaje y cámara con huellas del [plano aprobado](arte_diseno/kharzun/cueva_v1/index.html), aproximadamente 55 m de avance. Una unión de 7 m conecta el vestíbulo y el pasaje sin grietas físicas.
- Acceso exterior en `(30,0,-53)`; retorno seguro a la calzada en `(30,.05,-50)`. Interior separado técnicamente en Y=-130; esa separación no establece una profundidad geográfica canónica.
- Suelo continuo de arena, paredes facetadas, bóveda de roca, algas discretas e iluminación parda tenue. Tres mallas principales con cuerpos estáticos; no se importan modelos pesados para formar el recorrido.
- Cueva inundada con perfil visual propio. Se delimitó la cámara seca de la forja para que no considere secos todos los recintos inferiores. Nado y locomoción existentes se conservan.
- Cámara de interior y minimapa con el contorno real y objetivo local. La guía exterior respeta el acceso editable; la cámara mantiene colisión con paredes y techo.
- La patrulla nunca estuvo aquí. No hay cadáveres, enemigos secundarios, premios o falsos rescates añadidos.

## Combate y salvación

`marcado_prueba.tres` usa una extensión del motor común exclusivamente para este encuentro. Conserva dados, habilidades, guardia, Iniciativa y pasivos. No modifica el motor ordinario: su presentador admite una ficha con fábrica de motor y un retorno automático optativo para derrota narrativa.

Durante las tres rondas se impiden bajas prematuras de ambos participantes; los daños efectivos y los PV del historial respetan ese límite. El cierre se produce después del daño pasivo de la tercera ronda, no al empezar el tercer turno ni por un temporizador. Un cierre externo prematuro no registra una derrota narrativa ni adelanta la salvación.

Antes del combate se escribe un punto de recuperación. Al finalizar, `derrota_marcado` pasa de `cueva` a `salvacion`. La llegada a la posada confirma `salvacion_marca` y pasa a `posada`; el cambio de posición y ese avance se escriben juntos. Un fallo revierte fase y posición, muestra la opción de reintentar y no obliga a pelear otra vez. Un guardado interrumpido en `salvacion` retoma esa transición. Al recargar la posada no se repite la pelea.

La vida de exploración anterior al combate se conserva, junto con clase, nivel, EXP, equipo, consumibles, llaves y dinero. No hay derrota ordinaria, botín, gasto de objetos ni recibos de victoria. El resplandor no dibuja un símbolo inventado de la Marca.

## Parámetros y partes provisionales

En la raíz de Kharzun, **ajustes_cueva** permite editar acceso/retorno, posición del interior y rival, despertar, cámara, altura de techo, color del agua, figura y tiempos de luz/fundido. En la ficha se editan tres rondas y cifras de presión del rival. El plano JSON conserva las huellas de los tres ambientes.

**Provisionales:** geometría y materiales de la base funcional, luces, tiempos, conservación de la vida previa y ficha narrativa (N1, 100 PV, Fuerza 16, Agilidad 12, armadura 3 y d6+1). No se presenta esa ficha como balance ordinario: es el enfrentamiento narrativo imposible de ganar previsto en el documento.

**El Marcado:** se encontraron `El Marcado.png`, `El Marcado 2.png` y `El Marcado 3.png` en la carpeta Emblema. El Maestro v66 §7.2 establece el caballero de armadura cerrada como dirección principal. El encuentro contiene un maniquí geométrico reemplazable que señala armadura oscura, rostro pálido y cabello/barba ceniza; **no es una adaptación 3D final ni una nueva aprobación artística**. Campo `modelo_marcado` disponible para sustituirlo. No se usa al Falso Profeta como modelo ni se inventa el símbolo de la Marca.

El texto de entrada procede de §7.3: la frase sobre generaciones que empuñaron la misma espada. No revela el pasado de El Marcado, su relación con Antico o la mentira de la patrulla. No se agrega una intervención nueva de La Voz fuera de viñetas.

## Verificación ligera, sin ventanas

| Comprobación | Controles |
| --- | ---: |
| Recinto, apoyo, paso de cápsula, bóveda, cierre de paredes y tres rondas en las ocho variantes/con ambas iniciativas | 58 |
| Accesos E/fundido, interfaz real, cierre, cancelación, salvación, fallos de escritura y recarga real | 29 |
| Diálogo y persistencia de Antico | 31 |
| Niveles, forja, coliseo, peces/superficie y guía de acceso editable | 31 |
| Presentación ordinaria de daños pasivos y retorno | 6 |
| Salida temporal de Antico a Salbruma | 19 |
| **Total** | **174** |

Además, arranque general correcto. Perfiles temporales independientes y marcadores finales con cero fallos. Se exceptúa únicamente el aviso conocido del almacén de certificados raíz de Windows. [Resultado y huellas de registros](arte_fuente/cueva_marcado_v1/resultado.json).

Las pruebas usan el recinto real con receptores ligeros de personaje y la interfaz/guardado del juego. **No son una revisión gráfica**, no cargan toda la capital ni importan modelos; no se abrieron juego, editor, debugger o capturas. El apoyo se comprobó en 60 puntos de la ruta y con una cápsula del tamaño del personaje; no se afirma una revisión artística del nado o del modelo.

Durante el desarrollo se detectaron y corrigieron la orientación física de la bóveda y la colisión interior de las paredes. Los registros finales ya no presentan esos fallos.

## Siguiente paso visual y narrativo

Primero una muestra de la cámara principal en **Blender**, conservando esta huella y las distancias de combate. Después extender el acabado aprobado a entrada/pasaje; Meshy puede aportar piezas individuales tras revisar sus láminas, sin generar una cueva cerrada que obligue a rehacer la navegación. No se encargaron modelos ni se gastaron créditos en este bloque. La revisión gráfica y cualquier trabajo pesado requieren autorización previa.

Después: desarrollar la reacción de Antico, la denuncia y la huida mediante viñetas ya aprobada como formato. El contenido concreto de esas escenas y el traslado final siguen abiertos. Fuentes: Maestro v66 §§7.1–7.3 y 9.2, Misiones y Escenarios (Origen Klaimyr), plano V1 y decisiones posteriores del creador.
