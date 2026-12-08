# Pícaro Asesino · Propuesta de kit N1–4

Revisión 0.2 aprobada por el creador e implementada el 08/12/2026. Camuflaje es gratuito antes de la principal y permite atacar en el mismo turno. El cuerpo conserva la especificación revisada como antecedente; las frases de trabajo pendiente se refieren al momento de la propuesta. Estado, cifras de ensayo, simulación y alcance actuales en ASESINO_JUGABLE.md. No se modifican los documentos fuente originales.

## Base que se conserva

Fuentes: Progresión y Clases v16, secciones 2–8 y 11; Maestro v66, 9.10–9.11. Asesino es Pícaro de Agilidad, con dos dagas, Salud 16 en N1 y +8 por nivel. Su identidad es preparar una ventana de daño explosivo mediante artimañas, Camuflaje, Veneno, Sangrado y Ceguera, asumiendo riesgo si falla. No tiene Lecturas, Guardias de duelo o Posturas de Guerrero.

Sin maná, energía, puntos de combo o consumibles obligatorios. Una principal por turno, técnicas por CD y dos dagas sin duplicar acciones. Insignia permanente N1; una elección entre cuatro activas N2, una entre dos pasivas N3 y otra entre cuatro activas N4. Mejora automática de insignia N2/N4 y +1 atributo N4. En N4 se llevan tres activas, no todo el abanico. La clase no cambia durante la aventura.

Se conserva el criterio del creador: comunes iguales, objetivo práctico de hasta cinco acciones propias; inferiores, una a tres; jefes según sus mecánicas. El piso de acierto de Uscita y el ajuste de ritmo siguen siendo compartidos. Esta propuesta aún no está simulada ni garantiza esas duraciones.

## Convenciones propuestas

**B** es el daño de una única acción básica con ambas dagas, antes del ajuste por nivel del rival. Incluye un dado del arma y el modificador de Agilidad; las dos dagas pueden animarse juntas, pero comparten una tirada de Ataque. Un multiplicador de B no concede otro ataque.

Todos los ataques usan las reglas globales: 1 ofensivo falla, 20 impacta con daño máximo, Ventaja/Desventaja se resuelven normalmente y el porcentaje del HUD debe coincidir con la tirada real. Ningún efecto de este kit fuerza un crítico o un acierto. Un ataque que falla no aplica estados ni gasta otra principal para terminar de ejecutarse.

Los bonus de daño de técnica, Camuflaje y pasiva se **suman sobre B**, no se multiplican entre sí. Se redondea el daño directo resultante una vez y después se aplica el ajuste común de nivel. Ejemplo: Puñalada Oportuna 1,5 B y Camuflaje N2 +0,5 B producen 2 B. Un crítico maximiza el dado que compone B; no vuelve a duplicar ese total.

CD significa turnos propios completos de espera después de activar. Con CD2, usar en T1 permite repetir en T4, según la convención actual. Se respeta Iniciativa; no se añade la prioridad especial de Muro. Todos los números y nombres nuevos de este documento son propuestas editables.

## N1 · Insignia: Camuflaje

**Preparación gratuita, CD3.** Se activa durante el turno propio sin consumir la principal ni pasar el turno. Cuenta como la preparación opcional permitida ese turno; no puede repetirse ni reiniciar su CD. No ataca automáticamente: después se elige el básico o la técnica ofensiva que se quiere potenciar y se ejecuta en ese mismo turno.

Da Ventaja defensiva ante el próximo intento de ataque enemigo, como máximo hasta iniciar el siguiente turno propio. No vuelve intocable al personaje ni obliga al rival a perder su acción. Si el personaje prefiere cubrirse, puede hacerlo en vez de atacar; es una elección defensiva, no una espera obligatoria para completar la insignia.

El siguiente ataque de **este turno** obtiene **Ventaja y +50 % de B**. Puede ser básico o técnica ofensiva; una sola tirada y un solo bonus por acción. Se consume al intentar el ataque, acierte o falle, y vence al terminar el turno actual si no se usa. No puede guardarse para el turno posterior. La protección defensiva conserva su duración separada hasta el siguiente turno propio.

Así el turno puede ser Camuflaje + Puñalada Oportuna, gastando una sola principal y sin esperar una respuesta rival entre ambos. No aumenta el número de ataques o acciones principales: el básico/técnica elegido consume la principal normal. El riesgo es perder la ventana y el CD al fallar, sin reintento gratuito; ya no se paga un turno previo. Camuflaje conserva Ventaja/daño propio contra jefes inmunes a estados. Al retirar el coste de principal, sus bonus requieren nueva calibración antes de implementarlos: las cifras de la propuesta no se consideran balance cerrado.

**Mejora automática N2:** el ataque preparado suma además +1 a la tirada de Ataque. **Mejora N4:** el bonus de daño pasa de +50 % a +75 % de B, conservando la mejora de precisión. No se añade una casilla o una segunda insignia. No altera el sigilo de exploración del Bastión.

## N2 · Elegir una activa

| Técnica propuesta | Efecto | CD |
| --- | --- | --- |
| Filo Envenenado | Ataque de 1 B. Si impacta, aplica Veneno. Daño persistente para un rival que sobreviva a la descarga. | 2 |
| Corte Arterial | Ataque de 1,25 B. Si impacta, aplica Sangrado. Más daño inmediato y menor efecto persistente base. | 2 |
| Polvo Cegador | Ataque de 0,75 B seguido de la artimaña. Si impacta, aplica Ceguera al próximo ataque enemigo. Sacrifica daño por protección. | 2 |
| Puñalada Oportuna | Ataque de 1 B; pasa a 1,5 B si sale de Camuflaje o el rival ya tiene Veneno, Sangrado o Ceguera al iniciar el ataque. La condición se aplica una sola vez, aunque cumpla varias. | 3 |

Se activan y ejecutan directamente como principal. No requieren pulsar una preparación y después otro botón de ataque. Camuflaje se integra en esa misma tirada si está disponible.

## Estados del ensayo

- **Veneno:** 2 PV al inicio de cada una de las siguientes tres activaciones del rival. Total potencial 6. Mantiene una ventana persistente para aprovecharlo con técnicas posteriores. El daño no hace una segunda tirada ni otro crítico.
- **Sangrado:** 1 PV en esas mismas condiciones durante dos activaciones, conservando la magnitud básica ya probada con Guerrero. La pasiva propuesta de Asesino puede mejorar únicamente el Sangrado que él aplica.
- **Ceguera:** Desventaja al siguiente intento de ataque enemigo. No aturde, no borra el turno y no se consume porque el enemigo se cubra o prepare una acción.
- Reaplicar el mismo estado renueva su duración o reemplaza Ceguera por una única aplicación; no crea pilas ni suma duraciones. Veneno y Sangrado son distintos y pueden coexistir.
- Las inmunidades explícitas del perfil enemigo se respetan. No se atribuyen nuevas inmunidades a todos los jefes por inferencia. El daño directo de la técnica permanece si el golpe conecta aunque se rechace su estado.
- Los efectos temporales terminan con el encuentro; no contaminan el siguiente combate o un guardado. Los ticks conservan su valor fijo: no reciben los bonus de Camuflaje/Paciencia Letal ni el multiplicador de daño directo por diferencia de nivel. Ese criterio se someterá a la medición junto con el arma, sin afirmar que ya está calibrado.

## N3 · Elegir una pasiva

| Pasiva propuesta | Efecto |
| --- | --- |
| Heridas Profundas | Un ataque acertado favorecido por Camuflaje aplica Sangrado. Todo Sangrado aplicado por este Asesino causa 2 PV por activación durante dos activaciones, en vez de 1. Si la técnica ya aplicaba Sangrado, se mantiene un solo efecto. Abre una ruta de desgaste para cualquiera de las elecciones N2. |
| Paciencia Letal | El ataque favorecido por Camuflaje obtiene +0,25 B de daño directo. Se aplica una vez por acción, sin forzar crítico, repetir tirada o mejorar los ticks de estados. Favorece la descarga y sirve contra rivales inmunes a estados. |

Ambas funcionan con la insignia desde el momento en que se eligen; no exigen esperar una técnica N4 para aportar algo. La mejora de Sangrado es una propiedad del efecto aplicado por Asesino, no un aumento global del Sangrado de Guerrero.

## N4 · Elegir una activa adicional

| Técnica propuesta | Efecto | CD |
| --- | --- | --- |
| Doble Incisión | Ataque de 1,5 B que aplica Sangrado al impactar. Si consume Camuflaje, también aplica Veneno. Las dos dagas forman una única resolución; no duplica los estados por arma. | 3 |
| Eviscerar | Ataque de 1,5 B; pasa a 2 B si el rival ya está envenenado o sangrando al iniciar la acción. El bonus es uno aunque tenga ambos. Puede combinarse con Camuflaje, sin exigirlo. | 3 |
| Humo Asfixiante | Ataque de 0,75 B que aplica Veneno y Ceguera al impactar. Prioriza preparación y protección mediante estados sobre la descarga inmediata. | 3 |
| Paso de Humo | Ataque de 1 B. Tras ejecutarlo, obtiene Ventaja defensiva ante el próximo ataque rival, hasta iniciar el siguiente turno propio, incluso si el golpe falló. No activa ni renueva Camuflaje, no reinicia su CD y no concede una acción extra. | 3 |

La descarga más alta propuesta es Eviscerar sobre un estado previo, Camuflaje N4 y Paciencia Letal: 2 B +0,75 B +0,25 B = **3 B**, en una tirada. Es alcanzable con Filo Envenenado en T1 y Camuflaje gratuito + Eviscerar en T2. Exige dos principales, condición previa y esa elección de pasiva; un fallo consume la ventana. Sin estado previo, el ataque suma 2,5 B y puede salir en la primera principal. Se medirán ambos casos, especialmente contra jefes, antes de fijar cifras finales: la versión gratuita es más potente que la propuesta anterior.

## Ejemplos y criterios para integrar

- **Descarga inmediata:** T1: Camuflaje gratuito + Puñalada Oportuna. En N2, una sola principal de 2 B si acierta; si falla, no se repite el ataque gratis.
- **Desgaste:** T1: Camuflaje gratuito + Filo Envenenado. T2: Eviscerar aprovecha Veneno. Con Heridas Profundas, el ataque de T1 también aporta Sangrado.
- **Descarga sobre un estado previo:** T1: Filo Envenenado. T2: Camuflaje gratuito + Eviscerar. Se reserva la insignia para potenciar el remate, sin gastar una principal intermedia para prepararse.
- **Defensa con daño:** Polvo Cegador o Paso de Humo ejecutan el golpe en su propia principal. Ceguera modifica el siguiente ataque rival; no elimina la oportunidad de actuar.

Antes de habilitarlo: aprobar/revisar esta propuesta; calibrar el dado, precisión y daño fijo del par de dagas; probar cada elección N2/N4 y ambas pasivas, salida de Camuflaje acertada/fallida, caducidad, inmunidades, críticos y renovaciones. Medir el motor real contra comunes iguales/inferiores y jefes por separado, no declarar validado el balance del Asesino a partir del ensayo de Duelista.

La integración posterior reutilizará KitDeClase/EstiloConHitos, inventario y guardado, mostrará nombre/efectos/CD/porcentaje de cada acción y estado de Camuflaje, y añadirá Asesino a Pícaro en Nueva partida. No habrá cambio de clase durante la aventura ni conversión automática de partidas actuales. El precio y servicio de respec siguen pendientes; esta propuesta no los habilita.
