# Correcciones de costa y combate

**Estado posterior · 09/12/2026:** Cayo, cuentas individuales de fauna, Albor y dificultad de sigilo actualizados en [CORRECCIONES_COSTERAS_20261209.md](CORRECCIONES_COSTERAS_20261209.md). El descanso ya no repone fauna. Las ubicaciones y dos visitas del texto histórico de abajo no son el estado vigente.

Actualización vigente del Bastión · 03/12/2026: una incursión compacta de sigilo sustituye las dos visitas y dos soldados obligatorios. Ver BASTION_SIGILO.md. Posturas, emboscada de Junco, herrería y ajustes de costa de este informe se mantienen.

**Actualización posterior · 02/12/2026:** la reubicación de Albor/Cayo y la adaptación conjunta del río, terreno y accesos ya se implementan en REUBICACION_REGIONAL_SALBRUMA.md. Las menciones de geografía pendiente de este informe registran el estado anterior.

**Decisión posterior vigente · 02/12/2026:** se sustituye la barca de Albor y la población permanente: siete exploradores aparecen solo para Mermar sus filas dentro de Junco, sin reposición por descanso. Caleta → Campamento → Bastión forman el recorrido del rescate y una segunda visita de dos soldados + capitán. Acceso provisional sin buceo. Ver RECONOCIMIENTO_Y_BASTION.md; lo siguiente conserva el antecedente histórico y las demás correcciones.

02/12/2026. Pedido directo del creador. Se conserva Godot 4.7.2, exploración, cámara, clase Guerrero, equipo, EXP y guardado. Sin assets externos, modificaciones al Documento Maestro o publicación remota.

## Posturas equipadas

Escorpión se equipa por defecto desde nivel 2 y está activa durante toda la pelea, incluso si el rival tiene la iniciativa. Madura a Maestría/Cólera en el segundo turno propio, como antes. No se ofrece entre las técnicas del instructor ni ocupa una habilidad activa; no puede apagarse mediante un botón de combate. El HUD la muestra debajo de turno y ubicación. I → Posturas muestra la equipada y permite elegir entre las disponibles cuando se incorporen otras.

El registro de desbloqueos y la selección están separados de las técnicas en EstiloDelGuerrero. La partida guarda ambos campos. Si antes se había elegido Escorpión como técnica, conserva la postura y libera la elección activa para el instructor; las demás elecciones confirmadas se conservan. Solo Escorpión tiene efectos implementados: Buey y las posteriores siguen en sus pendientes de progresión, sin simular efectos no definidos.

## Emboscada

Sospechas en la calma recomienda descansar tanto al anunciarse/aceptarse como en la indicación del diario. Los tres rivales se enfrentan consecutivamente mediante el presentador común. Se bloquean movimiento, inventario, cambios de arma, curación y viajes entre ellos; la emboscada obligatoria no ofrece retirada gratuita. Se conserva la vida al pasar al siguiente rival, sin reposición entre duelos. La derrota conserva el reintento del duelo actual; salir no cuenta una victoria.

Las claves Avanzada/Flanco/Retaguardia siguen siendo únicas. Al continuar se omiten los derrotados y el diálogo de revelación ya visto; salir del área tras una derrota permite iniciar los restantes. El descanso no repone estos enemigos de misión. El bloqueo se libera también al salir de la escena.

## Asaltantes y barca

Los ocho asaltantes comunes ahora están en `mundo/salbruma/caleta_de_renegados.tscn`, una sección de prueba aislada de la vista del recorrido civil. Es un recorte instanciado dentro del mundo actual: reutiliza el fundido del bote, el jugador y el guardado existentes. No se reescribió el sistema de carga ni la progresión para colocar este encuentro.

El recorte está a X=700 como separación técnica, no como posición canónica en el mapa regional. Tiene terreno y agua propios, desembarco, rocas, juncos, carga y barca de retorno. Mantiene los modelos, armas, fichas y ocho claves de aparición existentes; el nodo Asaltantes conserva su ruta persistente, por lo que las bajas anteriores siguen guardadas y vuelven al descansar en una taberna.

La barca de Albor está en (110, -155), en el muelle exterior. Se habilita al aceptar Mermar sus filas y sigue disponible después. El ramal exterior desde (56, -151), por (56, -139), evita el recinto de la ciudad. Albor y sus servicios siguen exigiendo las siete entregas de Junco. Este es el criterio de trabajo propuesto en la consulta: acceso al muelle sin adelantar el segundo pueblo. Mapa, brújula y diario indican la barca; dentro del recorte el mapa muestra un plano local y el retorno.

## Agua y suelo

Olas hasta −40 dB a 1 m, fundido hasta silencio a 7 m; viento hasta −38 dB. Valores editables en `nucleo/ambiente_salbruma.tres`. La distancia usa el suelo bajo el protagonista: saltar no acerca el sonido ni cambia su ganancia. Los pasos propios tienen ganancia estable respecto de la cámara y los de agua reciben otros −10 dB. Se comprueba terreno inundado real para elegirlos. El ambiente y la brújula reconocen el recorte actual.

El suelo arenoso y la densidad del pasto comparten la misma máscara costera: tierras bajas mayormente arenosas, transición hacia vegetación interior. Se preservan las marismas y los juncos; las alturas físicas, dimensiones y recorridos principales se conservan. El terreno del refugio usa materiales propios y no reemplaza el mapa de alturas global del suelo civil.

## Herrería y defensas

La casa de (58, 40) ahora es HerreriaJunco, transitable con rampa, rellano, puerta, colisiones, cartel, fragua y chimenea. Herrero y yunque quedan dentro. Se recortan techo y muros cuando entra el jugador, usando el encuadre interior existente. El pasto excluye el edificio. No se inventó un servicio de fabricación o recetas.

Empalizadas revisadas como perímetro civil: Entrada (49.7, 38.5), Ribera (86, 12.8), Muelle (97, 31.1). Sus colliders quedan fuera de los caminos y del ancho de la pasarela. Conservan las claves y estados guardados de la misión; se sigue impidiendo levantar una colisión encima del personaje.

## Capitán

La última marea usa ahora FichaRival, MotorDeCombate, la arena, habilidades, posturas, pasivas y HUD compartidos. Se conservan 22 PV, modelo ocre, tridente, baja única, premio incluido en la misión y máximo de 15 turnos propios. Agotar el límite es derrota, sin EXP ni avance; una victoria vuelve automáticamente a explorar.

Ficha provisional editable en `nucleo/combate/capitan_klaimyr_prueba.tres`: nivel 2, Fuerza 14, Agilidad 8, armadura 2, precisión 0 y 1d4+1 fijo, más 2 por Fuerza: 4–7 de daño normal. Se aplica como prueba propuesta, pendiente de comentarios sobre balance; no es canon definitivo. Sicario y profeta siguen pendientes de migración, sin cambios a sus encuentros en este pedido.

## Revisión del plano regional

Se cotejó la imagen del anexo de Salbruma embebida en el Maestro v66 del paquete documental, no solo su texto. Se extrajo para consulta en `../CorreccionesCostaCombate/referencia_image1.png`, sin alterar el documento.

Coinciden Bajíos al oeste de Junco, Marismas hacia el noroeste y Faros antes de Albor. Se detectaron dos discrepancias que requieren redistribuir el río, pueblos y accesos conjuntamente: el plano coloca Albor al **noroeste** de Junco, mientras el recorte lo tiene ligeramente al este; coloca el Cayo al **sur** de Albor, mientras hoy está al norte. Queda pendiente esa redistribución general para revisión con el creador; no se considera resuelta por mover marcadores. El mapa sigue representando las posiciones físicas actuales y amplía su encuadre para no recortar el Cayo. El refugio nuevo se representa como sección local separada, sin afirmar una coordenada canónica nueva.

## Verificación

Pruebas automatizadas sin ventanas y con archivos de guardado temporales. La prueba integrada recorre la puerta de la Herrería, el ramal exterior y la barca; verifica continuación dentro del refugio y retorno; ejecuta los tres duelos de la emboscada desde el presentador real, mantiene PV y comprueba bloqueos; cubre migración de posturas y límite de turnos del capitán. Se ejecutan además audio con salto real, capitán, habilidades, pasivas, reglas, probabilidades, desbloqueos y las pruebas generales de movimiento y encargo Uscita.

La importación comprueba errores de scripts/recursos. La revisión estética y la percepción final del volumen quedan para la prueba manual del creador: no se abrieron juego, editor o depurador ni se presentan capturas de cámara como si se hubiera hecho una inspección visual en Play.

Resultados de cierre: importación con **0 ERROR / 0 WARNING**; correcciones integradas **45/45**, audio/salto/fondo local **58/58**, capitán **36/36**, fichas Klaimyr **58/58**, desbloqueos **369/369**, pasivas/interfaz **25/25**, kit **36/36**, pasivas **40/40**, reglas **36/36**, probabilidades **11/11**, habilidades jugables sin fallos. Movimiento/cámara/agua y encargo Uscita completos con salida 0; `ENCARGO_V2_FINAL: true`. La herramienta de audio conserva el aviso de cuatro ObjectDB al cerrar, ya registrado como QA-03; no hay errores de script o recurso en sus registros finales.

## Archivos principales

- Combate/posturas: `nucleo/estilo_del_guerrero.gd`, `nucleo/combate/kit_guerrero.gd`, `motor_de_combate.gd`, ficha del capitán y `personajes/capitan_klaimyr.tscn`; `fauna/criatura_de_prueba.gd`.
- Presentación: `interfaz/combate_de_prueba.gd`, `interfaz.gd`, inventario, brújula, mapa, `entorno_de_combate.gd` y nuevo `plano_del_refugio.gd`.
- Mundo: **`mundo/salbruma/salbruma.tscn`**, elementos, encuentro, trazado, terreno/pasto, recorte de renegados y nueva Herrería.
- Sonido/suelo: `nucleo/sonido.gd`, ambiente, perfil y `suelo.gd`; pasos de las figuras del protagonista y `shaders/terreno.gdshader`.
- Misiones: indicaciones de Mermar sus filas y Sospechas en la calma. Pruebas y documentación de estado actualizadas.
