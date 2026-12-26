# Kharzun · actividades, viaje y compañero

> Revisión gráfica posterior autorizada, completada: [capturas, correcciones y comprobaciones](KHARZUN_PROLOGO_AMPLIADO_REVISION_VISUAL.md). Las referencias a revisión visual pendiente más abajo corresponden al estado anterior a esa pasada.


Esta ampliación está implementada **solo en la copia aislada**. La versión habitual continúa en `d677ed4`. Para probarla, usar `C:/Users/Emi/Desktop/Emblema/Probar_Kharzun_Aislado.cmd`. Nueva partida permite revisar todo; Continuar conserva los hitos que ya existan. No se borró ni se reemplazó el perfil habitual o el perfil jugable aislado.

## Recorrido implementado

1. La presentación del Veterano en la habitación se conserva. Al despedirse, espera fuera de la posada.
2. Puede preguntarnos qué esperamos del día de prueba. La respuesta se guarda, sin bonificaciones ocultas ni cambios de clase. Nos acompaña por las calles hacia el taller y espera si nos alejamos. Una carga retoma el recorrido desde su último tramo, sin atravesar edificios en diagonal.
3. Vecino de la posada, trabajador del taller y guardia ofrecen contexto del día. El vecino reacciona después de la prueba final.
4. El forjador pide asegurar la caja junto a la entrada. Después habilita la revisión del equipo en el banco de la cámara seca. Se presenta el arma de la clase sobre el tablero; no se cambian agarres, armas ocultas o movimientos del protagonista.
5. Las dos pruebas siguen siendo combates de nivel 1 dentro del coliseo. Sus invitaciones añaden instrucciones breves sobre defensa y ritmo, sin exigir habilidades de nivel superior ni turnos de preparación nuevos.
6. Los materiales permiten terminar el arma con el forjador. La prueba del Veterano conserva el motor de combate habitual.
7. Tras vencerlo, reconoce lo conseguido. Podemos permanecer en el coliseo, conversar y retomar la marcha antes de la segunda visión. Su guion anterior no fue sustituido por la propuesta histórica de seis viñetas, que sigue pendiente de revisión.
8. Después de Antico, el acceso de la cueva muestra una advertencia y ofrece **Aceptar / Todavía no**. Cancelar no cambia fase, EXP ni posición. Aceptar inicia el tramo final y desactiva el regreso libre desde la cueva.
9. Cinco viñetas muestran la ciudad alejándose, el viaje sumergido, la boca familiar, su recuerdo y el umbral. La primera aparece tras un segundo; las demás requieren interacción. El entramado aparece después de completarlas. Escape pausa, sin omitir. Los textos quedan dentro de cada viñeta.
10. Se llega al vestíbulo; debemos recorrer la cueva. El personaje todavía no conoce el nombre del antagonista: se muestra como **Desconocido**. Dice «Antico cumplió su parte. Te trajo hasta mí». Siguen las tres rondas, la salvación, la posada, el Veterano, la denuncia y la huida existentes. La advertencia de la posada reconoce lo que acabamos de escuchar, sin atribuir al Veterano conocimientos del acuerdo.
11. La llegada a Bajíos confirma el cierre y el **nivel 2** en una sola escritura. El puente temporal sigue fuera de este flujo.

## Experiencia de una sola vez

| Hito | EXP provisional |
|---|---:|
| Revisar el equipo | 10 |
| Primer aspirante | 15 |
| Segundo aspirante | 15 |
| Terminar el arma | 15 |
| Prueba del Veterano | 25 |
| Llegar a Salbruma | 20 |

Son puntos porcentuales: 80 antes de partir y 100 al llegar, quedando en nivel 2 con 0 %. Se guardan recibos únicos por hito. Fallar una escritura restaura el estado y la EXP anteriores. Los duelos no añaden EXP individual encima de esos premios. La recompensa final es configurable y garantiza alcanzar N2; también cubre hitos ausentes de versiones antiguas. Las llegadas antiguas de origen completado en N1 se corrigen; N2 o superiores se conservan. Equipo, clase, consumibles, monedas y vida actual se mantienen.

## Rescate del Whiskerwolf

Evento único para Domador recién llegado, en una hondonada próxima a la entrada de Bajíos, antes de Junco. Un Desgarracarnes lo mantiene acorralado. Hay que intervenir en combate y, tras vencer, acercarse al animal. El rescate no da EXP adicional, botín, niveles o regeneración del enemigo. Una derrota permite volver a intentarlo; el compañero no muere durante el evento.

Reclutamiento y ataque coordinado son dos condiciones distintas. El rescate concede compañía visible; **la cacería del Uscita especial conserva el desbloqueo de Vínculo de Persecución**. El combate comprueba ambas. Las partidas antiguas que ya tenían compañero conservan ese estado; no se les impone repetir el rescate. Caminar y nado del modelo no se modifican.

La presentación del evento aparece únicamente cuando el jugador está cerca, para evitar cargar ambos modelos al iniciar el mundo. Ubicación, distancia y ficha están en `mundo/salbruma/ajustes_rescate_whiskerwolf.gd`. Las dos muestras aritméticas con daño medio y sin vínculo resultaron de tres turnos; no garantizan esa duración con cualquier secuencia de dados.

## Marcas e ilustraciones

[Lámina de ambas marcas](arte_diseno/kharzun/marcas_v1/propuesta_marcas_y_titulo.png): propuesta de una E abierta para el Portavoz y la misma familia invertida para El Marcado. Incluye una prueba de sustitución de la primera E de EMBLEMA. **La forma, ubicación y aplicación deben revisarse antes de alterar el logo o las pieles 3D.** No se aplicaron símbolos nuevos en el juego. [Procedencia y directrices](arte_diseno/kharzun/marcas_v1/LEEME.md).

El viaje usa un atlas nuevo de seis celdas; se utilizan cinco con recortes UV. No hay patrulla, cuerpos ni equipo abandonado que contradigan el engaño de Antico. No se añadieron coordenadas geográficas nuevas para la cueva. No se generó música ni sonido, ni se utilizaron créditos Meshy.

## Configuración y límites

- Reglas y premios: `mundo/kharzun/vida/ajustes.gd` y `.tres`.
- Actividades, acompañamiento y banco: `vida/distrito.gd`.
- Diálogos del Marcado: `vida/dialogos_marcado.json`; aviso del Veterano: `cierre/dialogos.json`.
- Viaje: `vida/viaje.gd`, `lector_viaje.gd`, `viaje.json`.
- Progresión de llegada: `vida/experiencia.gd` y escritura atómica del guardado.
- Reclutamiento: `mundo/salbruma/rescate_whiskerwolf.gd`.

Vecino, trabajador, guardia y mobiliario de preparación son representaciones provisionales con recursos existentes; no constituyen diseños nuevos aprobados. El banco no obliga al personaje a sujetar objetos. Falta revisar visualmente los nuevos encuadres y apoyos con la ciudad y la fauna reales. Esta vez no se abrió juego, editor ni debugger, ni se cargó Salbruma completa. Tampoco se cronometró una partida para prometer una duración del prólogo.

## Verificación

**138 controles aprobados**, más compilación y arranque limpio. Comprobadores con perfiles temporales, receptores mínimos y ejecución sin ventanas; la prueba de cierre llega a una Salbruma mínima, no al mundo completo.

| Comprobador | Controles | Resultado |
|---|---:|---|
| `prueba_prologo_ampliado.gd` | 71 | hitos, EXP, cancelación, reintentos, cursor desde archivo, pausa, cartelas en tres tamaños, nivel 2 en ocho variantes, rescate y ataque coordinado |
| `prueba_cierre_kharzun.gd` | 36 | intro/aviso, denuncia, huida, recuperación, llegada y guardado de N2 |
| `prueba_salvacion_marcado.gd` | 31 | acceso E real, cinco viñetas, diálogo del Desconocido, tres rondas, salvación y recarga de posada |

Registros finales y recuento en `mundo/kharzun/vida/verificacion.json`. Pasadas iniciales con relojes de prueba no estabilizados se descartaron y se corrigieron; no forman parte del recuento aprobado. El caso del Veterano se comprobó tras corregir su posición al restaurar el recorrido.

El principal sigue limpio en `d677ed4`. La revisión se conserva en un commit local de la rama aislada; no se publicó ni se trasladó al principal.
