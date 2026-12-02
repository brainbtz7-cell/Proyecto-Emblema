# Asaltantes Klaimyr en combate compartido

**Decisión posterior vigente · 02/12/2026:** se sustituye la barca de Albor y la población permanente: siete exploradores aparecen solo para Mermar sus filas dentro de Junco, sin reposición por descanso. Caleta → Campamento → Bastión forman el recorrido del rescate y una segunda visita de dos soldados + capitán. Acceso provisional sin buceo. Ver RECONOCIMIENTO_Y_BASTION.md; lo siguiente conserva el antecedente histórico y las demás correcciones.

**Actualización 02/12:** los comunes están ahora en un recorte separado al que lleva la barca de Albor con Mermar sus filas; la emboscada encadena sus tres duelos sin retirada. El capitán también usa v2 con ficha de prueba y límite 15. Ver CORRECCIONES_COSTA_Y_COMBATE.md. Lo que sigue registra la entrega del 30/11.

30/11/2026. El creador confirmó la ficha provisional con «Sí dale». Reemplaza el pendiente de ASALTANTES_V2_PREPARACION.md; no convierte sus cifras en balance definitivo.

## En el juego

Reabrir el acceso habitual → Continuar y buscar Caleta de las Redes Rotas, al norte de Junco. E inicia el combate; en nivel 1 se conserva la agresión por cercanía. Los ocho puntos de Caleta y los tres rivales de la emboscada usan ahora el motor v2, arena contextual, habilidades y pasiva elegida del Guerrero. No hace falta empezar otra partida.

Los siete diseños conservan su reparto y animaciones: espada corta, tridente estoca y el robusto usa puños. La ficha muestra el arma correspondiente mediante una copia por aparición; no cambia el recurso compartido ni deduce bonos por apariencia. No se crean premios nuevos.

Victoria: retorno automático, enemigo retirado, EXP y avance por las claves existentes. Una baja de Caleta permanece ausente al continuar y vuelve al descansar en la taberna. Los únicos de misión conservan sus puntos contados y no se reponen por descanso. Derrota: conserva las opciones anteriores de reintento/salida; no otorga premios.

Retirarse conserva la salida gratuita del marcador anterior. El botón está disponible en turno propio, fuera de animaciones y ficha abierta. Cierra/restaura la arena con la misma función que el resultado normal, mantiene y autoguarda los PV restantes, conserva al enemigo y no concede EXP, avance ni baja. Los atajos de habilidades v2 no se reasignan para esta opción.

## Configuración provisional aprobada

`nucleo/combate/asaltante_prueba.tres`, editable en Inspector y asignado en `personajes/asaltante_klaimyr.tscn`:

| Dato | Valor |
| --- | --- |
| Nivel / PV | 1 / 16 |
| Fuerza / Agilidad | 12 / 8 |
| Defensa base / armadura | 10 / 1 |
| Precisión / dado / daño fijo | 0 / d4 / 0 |
| Daño resultante | 1d4 + 1 por Fuerza |
| Patrón | golpe → carga → embestida → guardia |

Arcana, Resonancia y Elocuencia quedan en 0 sin acciones asociadas, como en la preparación ensayada. Los siete diseños comparten cifras. La armadura suma Defensa, no reduce daño. La carga concede Ventaja a la embestida siguiente y puede interrumpirse mediante las reglas existentes; no usa el multiplicador legacy. Los estados visuales siguen al motor.

La retirada se habilita por FichaRival.permite_retirada, con valor por defecto falso para conservar las fichas de fauna anteriores. No se introduce una regla de huida general ni un coste/probabilidad nuevos.

## Alcance conservado

Capitán anula explícitamente la ficha heredada: continúa con jefe ocre, 22 PV, 7 daño y límite de 15 turnos en el sistema anterior. Sicario y profeta también siguen pendientes de migración. El panel N3 refleja ese alcance; COM-01 sigue parcial.

No cambian el mapa, las escenas grandes, project.godot, geometría, modelos, movimiento, cámara de exploración, diálogos, requisitos de misión, recompensa, formato de guardado o Documento Maestro. Las pruebas usan archivos temporales; no abren ni escriben la partida personal. Trabajo local sin push.

## Comprobaciones

| Prueba | Resultado |
| --- | --- |
| Campaña: retirada, derrota, guardado, descanso y emboscada | 54/54 |
| Fichas, siete diseños, poses, técnica N2 y pasiva N3 | 58/58 |
| Variantes y galería, incluidas espada/tridente | 189/189 |
| Capitán ocre y límite anterior | 36/36 |
| Audio y Caleta | 54/54 |
| Ciclo de combate y descanso en ambas tabernas | 40/40 |
| Motor / kit / pasivas del Guerrero | 32/32 + 36/36 + 40/40 |
| Elección de pasivas en interfaz | 25/25 |
| Desbloqueos de misiones | 369/369 |
| Encargo de siete asaltantes, modo guardia | Completo |
| Importación final Godot 4.7.2 | Salida 0, sin ERROR/WARNING |

933 comprobaciones sin fallos. Capturas y registros en ../AsaltantesV2/Activacion. Se revisaron gráficamente el botón de retirada, la arena, variantes y poses. El ciclo de descanso espera el alcance real dentro de la taberna en vez de pulsar E tras un número fijo de cuadros. Algunas herramientas headless anteriores siguen mostrando la advertencia heredada de cuatro ObjectDB al salir (QA-03); no hay errores de compilación nuevos.

El creador pidió dejar de abrir ventanas del juego/depurador: se cerró la prueba gráfica en curso. Las comprobaciones restantes y futuras se realizan sin ventana, con --headless; no se relanzan pruebas gráficas automáticamente.

Herramientas adaptadas: prueba_variantes_klaimyr.gd, prueba_audio_y_caleta.gd, prueba_ciclo_combate_descanso.gd y captura.gd modo guardia. Nueva prueba_asaltantes_campana.gd valida encuentros por E y proximidad, retirada bloqueada durante resolución, autoguardado de heridas, derrota/reintento, premio único, continuidad, reposición y los tres rivales únicos de la emboscada. prueba_fichas_klaimyr_v2.gd usa ahora la ficha heredada del prefab, sin inyectarla a mano.

Los dados controlados, PV reducidos para cerrar encuentros y curaciones de la herramienta de misión aíslan el flujo y no modifican la campaña. Esto no es una evaluación estadística de balance.

## Continuación

El creador quiere dar valor a explorar después del combate. Priorizar los secretos documentados de Bajíos y Marismas, con señales legibles, desvíos cortos en Z, revelación correcta y persistencia de recompensas. Los premios concretos y la economía siguen por acordar; no se colocó contenido ni botín por inferencia en esta migración. Capitán y encuentros de Albor tienen aún sus fichas pendientes.


Verificación final sin ventanas: movimiento/cámara/agua completados y encargo Uscita con ocho combates y entrega completado (ENCARGO_V2_FINAL: true), salida 0. Importación final sin ERROR/WARNING; registros sin errores de scripts. Las advertencias heredadas de cierre headless siguen descritas en QA-03. No se vuelve a lanzar el juego ni el depurador.
