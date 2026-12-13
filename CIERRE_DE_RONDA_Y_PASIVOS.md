# Cierre de ronda y daños pasivos · 13/12/2026

## Regla aprobada

Una ronda comprende las acciones principales de ambos combatientes. Primero se resuelven esas acciones y sus respuestas inmediatas; después, los daños periódicos. Una preparación gratuita no cierra una ronda ni añade una acción. Perder la principal por Aturdimiento sí cuenta como haberla agotado.

Ejemplo: ataque del jugador → acción rival → cierre de ronda → siguientes turnos. Si el rival es más rápido, actúa primero; los pasivos siguen esperando a que ambos hayan agotado su principal.

Los pasivos se agrupan por **causante**, de mayor a menor Iniciativa, incluyendo los bonos existentes del acompañante. En empate se conserva la prioridad configurada del jugador. Dentro de un mismo causante el orden estable es **Aura de Asedio → Sangrado → Veneno**. No se agrupan primero todas las auras de ambos bandos.

La primera baja termina el combate inmediatamente: cancela acciones y pasivos pendientes, sin empate póstumo, segundo premio o consumo de los estados que no llegaron a resolverse. Esto también vale para una baja por daño directo antes del cierre.

## Qué cambia y qué conserva

- Aura de Asedio sigue automática y sin gastar una acción. Pulsa al cierre según las cargas conservadas entonces, incluidas las recuperadas durante la acción rival. Vulnerable de Detonación alcanza el cierre de la próxima ronda propia antes de expirar.
- Sangrado y Veneno dejan de activarse al comienzo del afectado. Su duración se consume una vez por cierre en el que llegan a ejecutarse. Un estado recién aplicado puede causar su primer daño al cierre de esa misma ronda, después de ambas acciones.
- Sangrado/Veneno conservan su daño sin tirada, mitigación ni contraataque. El aura conserva sus reglas de daño mágico, barrera y robo de vida; no genera una nueva respuesta de Buey durante el cierre.
- Acoso, Contrarréplica/Parry, respuestas de Muro y Buey siguen dentro de la acción que las provoca. No son pulsos periódicos ni conceden otra principal.
- Muro puede elegir antes de un rival más rápido, pero su principal solo se cuenta al ejecutarse realmente la acción diferida y sus respuestas.
- Jefes conservan mecanismos, ventanas, límites y desenlaces. No se inventa un pulso extra para una ronda terminal incompleta.
- No se cambian cifras de kits, equipo, EXP, clases disponibles, guardados, escenarios o modelos. Las magnitudes continúan editables en los recursos existentes.

La atribución de Sangrado/Veneno aprovecha el duelo actual de uno contra uno: su causante es el adversario del afectado. Un futuro combate con varios actores necesitará registrar el origen de cada estado; esta implementación no afirma resolver ese sistema todavía inexistente.

## Presentación compartida

El mismo motor que usa la aventura registra instancia, ronda, causante, objetivo y PV anteriores/posteriores. El HUD presenta cada efecto en orden con el rótulo «Cierre de ronda · Daños pasivos» y muestra sus PV correspondientes. Sangrado/Veneno/aura usan texto de efecto sobre el objetivo, sin repetir una animación de ataque.

El retorno automático después de ganar espera a que termine la presentación, incluso cuando la señal de victoria llega antes de que la interfaz marque la secuencia como ocupada. No requiere un botón nuevo.

## Verificación y límites

**515 comprobaciones ligeras aprobadas**, sin errores o advertencias en sus registros finales:

| Ensayo | Controles |
| --- | ---: |
| Cierre, Iniciativa, muertes, duraciones, Muro y dos auras | 35 |
| Presentador real con receptores mínimos y retorno automático | 6 |
| Asedio | 38 |
| Asesino | 53 |
| Cazador | 57 |
| Kit Guerrero | 38 |
| Muro | 48 |
| Encuentro cíclico de jefe | 25 |
| Pasivas Guerrero N3 | 40 |
| Guerrero N4 | 44 |
| Duelista N4 | 57 |
| Motor compartido | 36 |
| Órdenes Domador | 38 |

Pruebas deterministas breves mediante `--headless`, con perfil temporal en `Codex/CierreRonda20261213/perfil_unitario`. Registros finales `prueba_*.log` en esa carpeta; `cierre.log` corresponde al intento inicial fallido, anterior a la corrección del tipo Array, y no es el resultado final.

No se abrió juego, editor, depurador ni instancia gráfica, tampoco para capturas. No se cargó la aventura, importaron assets o ejecutaron simulaciones numerosas. La fluidez visual en pantalla y el impacto estadístico en la duración de las peleas siguen sin medir; necesitan permiso antes de ejecutar esas pruebas. Los conteos de balance históricos no validan automáticamente esta nueva temporización.
