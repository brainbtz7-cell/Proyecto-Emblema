# Corte lateral y guardia del látigo

**Estado vigente: incorporado al juego principal.** Mismo acceso «Proyecto Emblema - Jugar»; arranque y182 comprobaciones en la carpeta principal, además de433 aisladas. Partidas, proyecto y accesos intactos por SHA-256. Respaldo `codex/respaldo-latigo-da12678`. Las referencias al traslado pendiente describen la preparación anterior.

Adaptación solicitada, comprobada en la copia aislada y preparada para incorporar al principal.

## Comportamiento

- `Charged_Slash` deriva en `Latigo_corte`: recorte12–78%, duración1,05s, impacto al60% y recuperación0,28s. La cadera se limita a25°; máximo medido19,73°. Torsión de torso al40%, cabeza/cuello conservan orientación hacia el rival. La fuente del Guerrero no se altera.
- `Axe_Breathe_and_Look_Around` deriva en `Latigo_guardia`: tramo estable alrededor de1,5s, con respiración discreta y ciclo3,2s. Sin recorrer el giro completo de cabeza. Se activa en las copias del Domador dentro de la arena; no impone esta pose a exploración u otras armas. Clips generados solo al necesitarlos.
- Mango ligado a la palma derecha y orientación nativa de la muñeca; dedos cierran con la deformación existente, izquierda libre. Proxies de ambas palmas conservan su contrato, sin obligar a la izquierda a empuñar nada.
- Correa protegida contra una cápsula del torso que sigue Pelvis/ColumnaAlta. Se revisan puntos, tramos intermedios y malla suavizada. La reproyección conserva los1,8m simulados sin estirar el látigo al apartarlo del cuerpo. El arco inicial sigue saliendo tangente al mango.
- Encuadre del látigo elevado0,8m respecto de su mira anterior para mostrar los pies y la guardia por encima del HUD. Las demás armas mantienen su encuadre. Parámetros editables en `PerfilAnimacionesMeshy` y `ArenaDeCombate`.

Mismo motor y una única acción/contacto. Sin cambios a daño, Rastreo, duración de estados, desbloqueo del Uscita o respuesta del compañero. El gesto anterior permanece como alternativa para figuras que no ofrecen los clips. Al terminar el combate vuelven las armas ocultas y la locomoción normal.

## Validación

**433 controles sin ventanas y arranque correctos**: látigo13, reposo/armas86, locomoción24, dedos61, armas ocultas37, reglas Domador33, órdenes38 y presentación de clases141. Medición del mango0m de separación; giro19,73°, desvío de longitud simulada menor a0,001mm y superficie de correa al menos3,27cm fuera de la cápsula en el muestreo de fases.

**52 controles gráficos** entre vistas de detalle/arena y el duelo real. Coliseo final con el HUD habitual, guardia completa visible, ataque, respuesta rival, victoria y regreso a exploración; perfiles temporales, checkpoint y dados controlados. No equivale a un recorrido completo de la aventura. Las capturas muestran la armadura y la separación de correa/cuerpo. Ventanas cerradas normalmente. [Capturas y secuencias originales](C:/Users/Emi/Desktop/Emblema/Codex/Entregas/Latigo_Corte_y_Guardia/index.html).

Registros: `arte_fuente/latigo_adaptado/`. Los intentos iniciales quedan en `Codex/Revisiones/LatigoAdaptado`: la primera protección apartaba la correa pero la estiraba, corregido con reproyección; el visor del coliseo adelantaba su fin antes de completar las fases, corregido sin tocar el flujo del juego. Un comprobador recibió más cuadros de limpieza para cerrar sin avisos.

La auditoría antigua de clases exigía armas visibles y manos sujetas en el aire. Se reprodujeron sus diez fallos en la base principal antes del traslado; ahora comprueba el contrato aprobado de salto con brazos libres/armas ocultas, conservando las comprobaciones de agarre en carrera y combate. Un fallo adicional nuevo del proxy izquierdo del látigo se corrigió preservando su centro de palma, sin cambiar la pose libre.

Sin generación de modelos, texturas, sonidos o créditos Meshy; originales y partidas habituales conservados. No se publica en GitHub. La etapa de traslado y su respaldo se registran al terminar.
