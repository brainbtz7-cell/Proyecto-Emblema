# Cueva de Antico y salida provisional a Salbruma

> Continuación posterior: el creador aprobó construir el plano. [Cueva y encuentro de tres rondas ya funcionales en copia aislada](CUEVA_MARCADO_V1.md). El juego principal conserva la salida temporal descrita aquí.

## Decisiones del creador

Antes de construir, revisar el plano de la cueva. Para el encuentro se aprobó el motor de combate actual durante tres rondas, seguido de la derrota narrativa y la salvación por la Marca, sin perder objetos ni EXP; tiempos y cifras editables. La huida de Kharzun se contará mediante viñetas. El medio concreto de traslado sigue abierto.

Además se autorizó una salida temporal hacia Salbruma al final del tramo jugable, conservando el personaje sin marcar como completadas la cueva ni la huida.

## Cómo ir a Salbruma ahora

Desde **Proyecto Emblema - Jugar**, completar el tramo existente hasta aceptar «La patrulla desaparecida». Volver a hablar con Antico y elegir **Continuar a Salbruma (prueba)**. «Seguir en Kharzun» es la opción inicial y permite cancelar sin cambiar nada.

Se prepara Salbruma con la espera existente y se guarda antes del cambio. Se conservan clase/subclase, nivel, EXP, PV, equipo, consumibles, llaves y monedas; el destino usa la llegada normal de Bajíos, sin heredar coordenadas de Kharzun. Continuar abre Salbruma después del traslado.

La misión de Antico permanece en `cueva`, con su aceptación registrada. No se completa la salvación, la posada ni la huida, no se simulan premios y no se afirma que el prólogo ocurrió. Un progreso anterior existente de Salbruma no se sobrescribe. Los fallos de lectura/escritura liberan el control para reintentar. Si se guardó el traslado pero falla abrir la escena, se puede usar Continuar o reintentar sin reemplazar el personaje.

## Plano para revisar, todavía sin construir

[Ver la lámina y sus notas](arte_diseno/kharzun/cueva_v1/index.html) · [SVG](arte_diseno/kharzun/cueva_v1/plano.svg) · [medidas editables](arte_diseno/kharzun/cueva_v1/plano.json).

Propuesta: vestíbulo de acceso → pasaje corto → antiguo punto de comunicación de La Voz. Unos 55 m de avance, sin salas vacías para alargar el trayecto. Entrada desde el extremo norte de la calle X=30 de Kharzun, aproximadamente 44 m de Antico; enlace a un recinto separado. Se conserva protagonista al suroeste y rival al noreste en el combate.

Agua parda, piedra, arena y algas discretas, con techo de roca. No se interpreta la cueva como cámara seca. La patrulla nunca estuvo allí: no se añaden cadáveres, rescates reales, EXP o botín para justificar la mentira de Antico.

**Qué es provisional:** planta, medidas, acceso y encuadres de la lámina, sujetos a revisión. No se construyó ningún acceso ni geometría de la cueva. Falta acordar el aspecto de El Marcado; no se reutiliza al Falso Profeta como sustituto. La forma de la Marca, diálogos precisos, transición sobrenatural a la posada y traslado final todavía requieren diseño. La aprobación de las tres rondas y las viñetas no resuelve esos huecos.

## Comprobaciones

Primero en la copia aislada, con perfiles temporales y sin ventanas:

- 19 controles del traslado: interacción real con Antico, elección/cancelación, espera, fallos de carga y escritura, protección del destino previo, restricciones de fase, cambio de escena, conservación del personaje y limpieza de interfaz.
- 31 controles del encuentro previo con Antico y su persistencia.
- 8 controles de la primera visión para conservar la entrada existente.

La prueba del traslado usa el diálogo y guardado reales con escenas mínimas. No carga los modelos ni el mundo completo de Salbruma, por lo que no constituye una revisión gráfica del trayecto. Se reutiliza el mismo cargador de escenas ya verificado en el juego principal. El único error exceptuado es el conocido del almacén de certificados raíz de Windows.

Prueba nueva: `herramientas/prueba_salida_provisional_kharzun.gd`. Servicio: `mundo/kharzun/salida_de_prueba.gd`. Registros de trabajo en `Codex/Revisiones/IntegracionKharzun/`. Sin cambio a `project.godot`, escenas grandes, perfiles habituales, modelos, créditos o Windows.

## Integración al acceso habitual

Revisión `451576b` incorporada mediante avance directo a `codex/kharzun-principal-20261223`. En esa carpeta se repitieron los 19 controles del traslado y los 31 de Antico: **50 aprobados**, además del arranque sin ventanas. La copia aislada conserva 58 controles de preparación; el total no se presenta como cobertura gráfica.

Base estable `a8111b5` conservada en `codex/respaldo-antes-salida-antico-20261224_024307`. Respaldos, huellas y registros en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/SalidaProvisionalAntico_20261224_024307/`. Los archivos existentes de los perfiles principal/aislado conservaron sus huellas y los ausentes siguen ausentes. No se mezclaron perfiles ni se cambió el lanzador; «Proyecto Emblema - Jugar» mantiene el mismo destino.

Marcador de transferencia retirado tras la validación. La entrada canónica a Salbruma sigue pendiente del bloque cueva/salvación/huida; este botón permite probar el Acto 1 entretanto.

## Fuentes y próximo paso

Maestro v66 §§8.7 y 9.2, Misiones y Escenarios (Origen Klaimyr), [continuidad](KHARZUN_REVISION_DE_CONTINUIDAD.md) y decisiones posteriores del creador. Antico inventa la patrulla, El Marcado prepara la emboscada y la Marca salva al portador; no se invierte ese orden. Tras revisar la planta se construirá la cueva en la copia aislada; la salida temporal solo permite seguir probando el Acto 1 entretanto.
