# Domador, cacerías especiales y daño del Guerrero · 12/12/2026

## Alcance y decisiones

Comparados Maestro v66 y Progresión y Clases v16 con el juego y las decisiones posteriores. El camino de incorporación y los diseños abiertos están en [PLAN_CLASES_RESTANTES.md](PLAN_CLASES_RESTANTES.md). Se incorpora primero Domador, cuyo núcleo y primera recompensa están documentados. Cazador y las variantes de Mago aún necesitan definir sus núcleos; Duelista espera sus abanicos.

El creador confirmó compañero provisional sin especie, representación en el HUD y efecto de Acoso; cacerías descubiertas en el Diario, compatibles con encargos locales y sin EXP adicional. Luego corrigió las cacerías de clase: **un único ejemplar especial por especie**, en un lugar fijo, con rasgo visible y atributos levemente superiores. Esto sustituye las siete bajas del documento. Los encargos regionales conservan sus objetivos.

## Cómo probar

Nueva partida → Explorador → Domador de bestias. Clase fija, látigo y compañero inicialmente pasivo. Marca de Rastreo golpea como principal inmediata, sin turno de preparación, y deja Rastreado dos turnos propios al acertar.

Ver un Uscita cercano, dentro de la cámara y sin obstáculo delante descubre Rastros de Salbruma desde N2, nivel inicial actual. Tab → Diario indica el **claro al sur del sendero central de Bajíos**, antes de Junco. Aparece en X −2, Z 35, apoyado en el terreno, y pasea hasta dos metros alrededor. Cornamenta adicional y signo amarillo lo distinguen. Es neutral; E inicia el combate habitual y permite retirarse.

Vencerlo enseña Vínculo de Persecución automáticamente. Bajas comunes, otro ejemplar o retirarse no lo sustituyen. Si Pesca bajo asedio está activa, esa misma victoria aporta un lomo. No es Fauna Anómala ni entrega su ficha. Es único: no usa el temporizador de fauna ni reaparece después de vencerlo. Antes de vencerlo se puede reintentar; guardar/continuar conserva el resultado.

Con Vínculo, Marca acertada provoca Acoso en la misma principal: una respuesta por turno, sin otra tirada, turno o Salud propios. No responde al básico, a un fallo o contra un rival muerto por el látigo. No aplica dos veces el ajuste por diferencia de nivel. Se muestra en I → Habilidades y el HUD, sin ocupar una activa. La próxima pelea recibe el aprendizaje; los estados transitorios se reinician por encuentro. Las partidas anteriores conservan su clase.

## Valores provisionales editables

- `kit_domador_prueba.tres` / `kit_domador.gd`: Agilidad 13; látigo d6 +4 antes del modificador, precisión +4; Marca CD 2, rastreo 2 turnos; Acoso 50 % del daño efectivo del látigo redondeado, sin crítico independiente. Son magnitudes de ensayo.
- Salud documentada: 15 y +7,5 por nivel. Se conserva la fracción al calcular el total y se muestra el entero inferior: 15/22/30/37 en N1–4. `KitDeClase.vida_por_nivel` admite fracciones, reutilizable para Mago; las cifras enteras existentes conservan su resultado.
- `uscita_especial_prueba.tres`: N1 como la especie, 15 PV frente a 12; Agilidad 13 frente a 12; precisión +1 y daño fijo 0 frente a −1; pezuñas d3, armadura 0, neutral, retirada permitida y piso de acierto 80 %. Modelo existente con dos cuernos originales unidos al hueso de cabeza; archivo original sin modificar. Rasgo provisional, sin nueva aprobación artística.
- El compañero usa un icono abstracto original y un aviso de Acoso. No se eligió una especie ni se incorporó otro modelo de animal por inferencia.

## Refuerzo del Guerrero

Pedido posterior: daño fijo de Especialista **1→3**, Bárbaro **3→5** en `kit_guerrero_prueba.tres`. +2 por impacto antes de modificadores y ritmo. Con los atributos actuales, sin refuerzos, los básicos pasan de 3–8 a 5–10 y de 5–10 a 7–12 respectivamente. Se conservan armas/estilos aprendidos, posturas y efectos.

Medición de 2.800 duelos, cien semillas por caso, N2/N3, equipo coherente, cinco familias comunes y cuatro encuentros mayores. Los diez casos comunes por estilo ganan y cumplen el objetivo de duración en sus cien muestras. Serrabeak N3/conjunto completo: Especialista mediana 9, p90 11; Bárbaro mediana 8, p90 11; ambos 100/100 victorias. El refuerzo hace al Bárbaro algo más rápido que el objetivo ofensivo inicial aproximado de 9–12; no se cambió al jefe para ocultarlo. Balance revisable al jugar.

## Verificación y límites

**442 comprobaciones finales aprobadas:** Domador (29), motor (36), Guerrero (36), pasivas (40), Duelista (34), Asesino (50), Asedio (37), ritmo (32), balance/cadena (10), siete variantes desde Nueva partida (104), integración de Domador/cacería (34).

Integración real: pared que bloquea el avistamiento y retirada de esa pared; aparición única; acceso físico corto sin salto; baja común, desafío especial, retirada y reintento; premio que también cuenta para el pescador; EXP sin duplicados; Diario/inventario; pelea posterior con Acoso; guardar/continuar sin reponer el ejemplar. El tercer rival tiene PV preparados para observar el efecto; las primeras dos peleas usan las fichas del juego con dados máximos controlados. No equivale a recorrer manualmente todo Salbruma con Domador.

Medición inicial del núcleo: 2.200 duelos, con/sin Vínculo, N2/N3. Casos comunes: al menos 99 % dentro del objetivo. Serrabeak con Vínculo: mediana ofensiva 9 (100/100), piedad en ronda 12 (97/100). Precede el cambio de siete bajas al ejemplar especial; mide el mismo efecto de Vínculo, no el desafío nuevo. La ampliación al especial se detuvo al aclararse que las pruebas pesadas necesitan permiso; sus datos parciales no se consideran una medición terminada.

Movimiento/cámara/agua y encargo inicial completos, salida 0 y `ENCARGO_V2_FINAL: true`; conservan el aviso ObjectDB histórico QA-03. Registros funcionales finales sin errores de scripts/recursos. Importación comprobada durante la integración; no se lanzó otra tanda pesada tras la restricción. La instancia gráfica iniciada para capturas fue detenida por pedido del creador: no se declara una revisión visual nueva. Verificaciones finales sin ventanas y perfiles aislados. Evidencia: `Codex/Domador20261212`.

## Pendientes

Especie/modelo definitivo del compañero; recompensas de los especiales Escarión/Krabchio/Desgarracarnes y sus órdenes; mejoras hasta N4; núcleo/insignia del Cazador; núcleos y armas del Mago; abanicos del Duelista y N4 del Guerrero. No se generan desafíos sin premio definido ni se inventan economía, respec o N5+.

El creador ejecuta procesos en vivo: **pedir permiso antes de pruebas gráficas o pesadas**, incluso fuera de pantalla o con `--headless`. Pruebas ligeras sin ventanas. Regla en AGENTS.md y TRASPASO.md.
