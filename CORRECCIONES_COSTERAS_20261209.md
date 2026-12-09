# Costa, reapariciones y sigilo · 09/12/2026

**Actualización posterior:** el sicario ya tiene figura propia de buitre por pedido del creador. Ver [SICARIO_BUITRE.md](SICARIO_BUITRE.md). El apartado que describe el genérico conserva el antecedente de estas correcciones.

Pedido del creador: ampliar el Cayo, garantizar siete Krabchio, sustituir la reposición por descanso por cuentas individuales de tres minutos, señalar fauna de misión, dar aire y techo al edificio cívico de Albor y complejizar la infiltración. Se conserva la aventura, sus encargos y el combate actual. Sin debugger/editor visible, nuevos paquetes, assets externos o cambios al Maestro.

## Cayo y fauna

El Cayo conserva su centro y conexión por barca. Sus semiejes pasan de 11 × 7,5 a 14,5 × 10 metros: aproximadamente 76 % más de superficie, sin unirlo al continente. `EXTENSION_CAYO` comparte la medida entre terreno y ubicación contextual. La manada ya estaba configurada con `cantidad = 7`; el problema era conseguir las siete colocaciones válidas. Se mantiene ese total, con más tierra firme, 240 intentos por individuo y reintento de los puntos faltantes. No se añaden nueve por sumar dos a la configuración antigua.

Cada punto de fauna tiene una cuenta independiente de 180 segundos desde su derrota. El valor es editable en `Manada.demora_reaparicion`; no es una cuenta compartida por la especie. Al terminar, vuelve exactamente ese individuo lógico, conservando su clave de experiencia y el tratamiento de repeticiones existente. Si temporalmente no encuentra lugar, reintenta sin crear duplicados. Guardar/continuar conserva lo que queda; cerrar el juego no adelanta el tiempo y pausar lo detiene. Las bajas de partidas antiguas que no tienen cuenta reciben tres minutos al cargarse.

Descansar sigue siendo gratuito y cura; ya no repone fauna ni reinicia cuentas. Cambia también el texto del servicio. Los exploradores de encargo, patrullas, Capitán, sicario y Profeta conservan sus bajas únicas; no pertenecen a manadas repetibles.

La exclamación amarilla se coloca por encima de la envolvente visible del animal. Aparece solo mientras una misión activa necesita su objeto o su derrota pendiente. Se apaga al completar la cantidad, aunque falte entregar, y durante el combate. Respeta los enemigos ocultos y la profundidad: no revela objetivos a través de muros. No se confunde con la sospecha `?` de los vigías ni con la marca del dador.

## Albor

Se separan solares/servicios 16 % en X y 12 % en Z alrededor de su centro. Son aproximadamente doce metros adicionales de ancho repartidos en las calles; no se agrandan los modelos ni se suma una casa. Se mantienen misiones, posiciones relativas, embarque y enlaces. Suelo físico/visual, vecinos, puertas, límites naturales, vista exterior, plano y brújula comparten esa transformación.

El patio existente del líder recibe una cubierta completa reutilizando la paja de CasaPrincipal. Se ve desde fuera y solo se retira al cruzar el recinto del ayuntamiento, con cámara interior; al salir vuelve. No se vuelve a usar la desaparición de piezas por distancia. Revisión geográfica 7: las partidas anteriores de Albor se adaptan conservando el progreso; no hace falta reiniciar. Riscabruna y su migración anterior se mantienen.

Parámetros: `mundo/albor/distribucion_espacial.tres`. Edificio: `mundo/albor/ayuntamiento.gd`. La distribución sigue siendo un ajuste de la ciudad ya construida, no otro mapa canónico nuevo.

## Bastión

Tres patrullas opcionales, con los mismos conos, sospecha, colisiones y motor de combate. La tercera vigila el acceso al cautiverio. Dos acopios altos interrumpen el antiguo atajo recto por el sur y alternan el paso norte/sur; una cobertura adicional protege la espera frente al último vigía. Ocho coberturas en total. Rutas y volúmenes siguen editables en `bastion_compacto.tscn`.

Se puede llegar sin combatir observando los giros y eligiendo cuándo cruzar. Ser descubierto sigue iniciando un duelo; vencer retira esa patrulla. No se añaden dos combates obligatorios ni una segunda incursión: Jefe Pesquero, Capitán y regreso a Junco conservan la secuencia y los premios anteriores. La dificultad espacial y la tercera patrulla son un ajuste de prueba solicitado, revisable al jugar.

## Sicario y siguiente bloque

**El sicario no tiene modelo 3D propio.** Tiene ficha y combate actuales, pero `_rival` usa el Modelo del aldeano genérico cuando no recibe un visual. El Profeta sí tiene su escena visual específica. No se inventa ahora una referencia aprobada ni se presenta el genérico como terminado.

Queda registrado para el siguiente bloque: dar personalidad a los habitantes y a La Voz mediante viñetas estáticas de estilo cómic, conversación entre viñetas y una pregunta o elección solo cuando corresponda. Esto es una presentación narrativa; no cambia la dirección gráfica 3D actual. El pedido lo sitúa después de estas correcciones, por lo que en este pase no se dibujan escenas ni se reescriben diálogos canónicos.

## Verificación

Pruebas sin ventanas y con partidas temporales, sin tocar la habitual:

- `prueba_costa_reapariciones_20261209.gd`: 49 comprobaciones, cero fallos. Siete Krabchio, marcas de misión/objetivo cumplido, victoria real, timer de 180 s, vencimientos independientes usando un plazo reducido en el ensayo, pausa, ausencia de reposición al descansar, conversión de bajas antiguas, techo por entrada, migración de Albor y guardado del tiempo pendiente. No se afirma haber esperado tres minutos reales para cada caso: se prueba el reloj real con ventanas cortas y se avanza el tiempo controladamente en los casos de compatibilidad.
- `prueba_pueblos_unificados.gd`: 41 comprobaciones, cero fallos; servicios, ambos pueblos, accesos, retorno, montaña y siete Krabchio.
- `prueba_sigilo_bastion.gd`: 57 comprobaciones, cero fallos. Atajo anterior bloqueado, recorrido sin ser descubierto con las tres patrullas activas, esperas y coberturas, detección y duelo, baja única, Capitán/rescate/regreso, recompensas y partidas históricas.
- `prueba_albor_encargos.gd`: primera tanda completa, incluida la caza real de siete Krabchio, botín por combate y entrega de siete caparazones.
- `prueba_intriga_albor.gd`: investigación completa, sicario/nota, testimonios, líder, Profeta con combate actual, La Voz y siguiente misión.
- `prueba_integracion_riscabruna.gd`: 80 comprobaciones sin fallos después de la revisión 7; conserva conexiones, personaje, inventario, equipo, EXP, misiones y Bardo.
- Importación final de Godot sin errores ni advertencias.
- Movimiento/cámara/agua y encargo base: completados, `ENCARGO_V2_FINAL: true`.

Los ensayos históricos que avisan de cuatro ObjectDB al cerrar mantienen QA-03; no se presenta como una regresión corregida aquí. Los registros finales de las pruebas específicas no muestran errores de compilación o ejecución. Los scripts históricos que adelantaban el descanso para reponer fauna ahora adelantan explícitamente el reloj de sus manadas; el ciclo de curación comprueba que descansar ya no lo hace.

Capturas de Godot revisadas, con cinco vistas (las generales usan cámara de inspección y las de indicadores/interior usan la cámara jugable):

- [Isla ampliada](arte_diseno/correcciones_costa_20261209/01_Cayo_ampliado_y_siete_Krabchio.png).
- [Marcas amarillas desde el juego](arte_diseno/correcciones_costa_20261209/02_Indicadores_amarillos_en_juego.png).
- [Albor y su ayuntamiento](arte_diseno/correcciones_costa_20261209/03_Albor_mas_espacioso_y_ayuntamiento.png).
- [Ayuntamiento al entrar](arte_diseno/correcciones_costa_20261209/04_Ayuntamiento_interior.png).
- [Bastión y patrullas](arte_diseno/correcciones_costa_20261209/05_Bastion_tres_patrullas_y_acopios.png).

La cámara de inspección utiliza el ambiente regional aprobado, igual que la lente jugable. Los archivos/registros del ensayo están en `Codex/CorreccionesCosta`. No se abre el debugger ni se publica al remoto.
