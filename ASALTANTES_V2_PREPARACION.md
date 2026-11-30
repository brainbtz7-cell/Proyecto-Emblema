# Asaltantes Klaimyr · antecedente de preparación

**Actualización:** el creador confirmó los valores provisionales con «Sí dale». La activación posterior se documenta en ASALTANTES_V2.md. El resto de este archivo conserva el estado anterior a esa confirmación.

30/11/2026. Continuación solicitada: comunes primero, capitán después; exploración con descubrimientos y recompensas como frente posterior.

## Estado y decisión pendiente

La campaña **todavía conserva el combate anterior** para los asaltantes. No se asignó una ficha nueva al prefab, ni se cambió la dificultad de la partida. Capitán, sicario y profeta también conservan sus encuentros anteriores. COM-01 sigue abierto.

Se preparó `nucleo/combate/asaltante_propuesta.tres`, sin referencia desde las escenas de campaña. Está pendiente la respuesta del creador a la propuesta: nivel 1, 16 PV, Fuerza 12, Agilidad 8, Defensa base 10, precisión 0, armadura 1 y daño 1d4+1 (d4 más modificador de Fuerza; daño fijo 0). Los demás atributos permanecen en 0 como en las fichas técnicas actuales, sin acción asociada. Los siete diseños compartirían números; no se deducen ventajas por apariencia o arma. Todo se edita en el Inspector. Estos valores no son canon ni balance aprobado.

El patrón propuesto conserva el orden golpe → carga → embestida → guardia. En v2 la carga concede Ventaja a la embestida siguiente y un crítico puede interrumpirla; no se conserva el multiplicador de daño del marcador legacy. Se reutilizan las reglas del motor vigente, sin una segunda implementación de estados.

## Preparado y corregido

- FichaRival admite disposición y nombres/identificadores editables de arma y protección. Los valores por defecto mantienen el contrato anterior de fauna neutral con protección natural.
- Asaltante duplica cualquier ficha que se le asigne antes de adaptar el nombre del arma al modelo: puños, espada o tridente. La ficha compartida y sus cifras no se modifican. Sin ficha mantiene el comportamiento anterior.
- Se corrigen las poses invertidas de carga y guardia del presentador v2; la pose se sincroniza con los estados reales. Una carga interrumpida o consumida no queda visualmente activa.
- Bajar la guardia limpia también la preparación visual en modelos que admiten ese protocolo. Movimiento, colisiones, modelos, distribución, misiones, premios y guardado no se rehacen.

## Ensayo reproducible

`herramientas/prueba_fichas_klaimyr_v2.gd` inyecta la ficha propuesta únicamente en siete copias de prueba. Usa el mundo real para enfrentar una con tridente al Guerrero N3, conservando su arena suroeste–noreste, habilidades, pasiva, patrón rival, interrupción, victoria y retorno. Los PV extra de un tramo del ensayo y los dados controlados son exclusivos de la prueba, no se escriben al recurso.

55/55 comprobaciones sin fallos. También pasan motor 32/32, kit 36/36 y pasivas N3 40/40. Importación inicial limpia. Capturas y registros: `../AsaltantesV2`. Guardado aislado por proceso; la partida personal no se abre ni se escribe.

## Para cerrar la migración

1. Confirmar o corregir la ficha propuesta.
2. Asignarla a los comunes y excluir expresamente al capitán de la herencia de esa ficha.
3. Conservar la retirada del marcador anterior sin inventarle coste o probabilidad; adaptar las pruebas de Caleta, ciclo de descanso, variantes y encargo del guardia al panel v2.
4. Verificar encuentros por E y agresión por nivel, emboscada, derrota/reintento, bajas, guardado/continuación, reposición tras descanso y ausencia de premios duplicados.
5. Actualizar el alcance del panel de pasivas y COM-01 solo cuando esté integrado en la campaña.

## Exploración después del combate

Prioridad expresada por el creador: que explorar valga la pena. Empezar por el recorrido existente y los secretos documentados: arbusto de Bajíos, roca de Marismas y sus condiciones de descubrimiento. Revisar señales legibles, desvíos cortos en Z, premios ocultos antes de descubrirlos y persistencia para impedir duplicados.

El contenido exacto y las cantidades de consumibles/equipo, fuentes ordinarias de botín y economía siguen abiertos (MAP-02/04/18, EQ y FAU-05 del tablero). Acordarlos antes de asignar premios nuevos. No se colocaron cofres, recursos, monedas, misiones o secretos adicionales en esta preparación.


Verificación final de esta preparación: movimiento/cámara/agua y encargo Uscita con ocho combates y entrega en GPU completos, salida 0. Ensayo de fichas 55/55 y reglas/kit/pasivas 108/108. Capturas y registros en ../AsaltantesV2. La migración en campaña sigue pendiente de confirmar la ficha; no se confunde el ensayo con su activación.
