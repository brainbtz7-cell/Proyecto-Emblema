# Cumbre, Serrabeak y Tableta · base de integración

## Estado al 10/12/2026

La solicitud es cerrar el Acto 1 en el juego principal. **Ese cierre todavía no está integrado.** Se preparó y probó la base independiente mientras se consultan las contradicciones y vacíos del diseño. No se completó la misión dorada ni se otorgaron Estribos/recompensas en partidas reales.

## Preparado y verificado

- `mundo/cumbre/paraje_de_cumbre.gd` y `terreno_de_cumbre.gd`: dos recortes reutilizables, ascenso con tres quebradas y meseta. Pasarelas físicas de cuerdas/madera, apoyos y colliders; los tres pasos se cruzan sin salto. Instalación serializable; recuperación local de caídas sin daño inventado. Rocas del catálogo original de Junco, sin descargas.
- Tableta grande incrustada en pared, luz preparada, sin inventar inscripciones. Zona de interacción emite una señal; aún no ejecuta una visión.
- Serrabeak: adaptación original revisable desde la lámina aprobada `Serrabeak alado en toon 3D.png`. Cuatro patas aviares, plumaje pizarra/marfil, alas de equilibrio y anclaje minero. Fuente Blender, GLB, procedencia y generador propio; no cambia al Desgarracarnes ni los modelos que el creador sustituirá externamente.
- Motor habitual con un componente **opcional** `EncuentroCiclico` y recurso `ReglasDeEncuentroCiclico`. Solo actúa cuando una ficha lo equipa. No hay condiciones por nombre del enemigo ni motor paralelo.
- Ciclo: hostigamiento, preparación no interrumpible, carga no interrumpible y mecanismo. El siguiente ataque garantiza impacto sin crítico automático ni multiplicador añadido. Continúan Guardia, barreras, efectos y reglas de clase.
- Un único obstáculo contextual: despejar consume la principal; magia a distancia puede ignorarlo; curación, refuerzos y defensa siguen disponibles. Botones específicos de despejar/retirar anclaje, estado y pronóstico coherente.
- Piedad devuelve automáticamente a la aventura sin matar al rival. Perfil de encuadre opcional para un rival grande, limpiado en el duelo siguiente; cámara de exploración intacta.

## Decisiones consultadas, todavía sin respuesta

1. Si el Bardo no fue reclutado: llegada como testigo a la Tableta sin reclutamiento ni bonos, o presencia solo si es compañero.
2. Estribos: desbloquear doble salto en partidas nuevas, conservando el de partidas antiguas, o conservarlo inicial también en nuevas. **El doble salto actual no se modificó.**
3. Piedad: exclusivamente cuarta inmovilización (12) o también quinta (15). La base toma `[4]` del canon y permite cambiar esa lista desde el recurso.
4. Ficha de nivel 3 de Serrabeak: autorizar estadísticas provisionales editables/calibración o recibir cifras del creador. **No existe una ficha de Serrabeak conectada a la aventura y no se realizó balance de este jefe.** Los perfiles de 10.000 PV de los tests son exclusivamente bancos de ensayo para verificar ciclos.
5. Texto provisional de la visión limitado a Portavoz, pregunta sobre el falso profeta y llamado a Zona 2; nombres de premios «Lágrimas»/«Recursos de Serrabeak» sin receta ni atributos permanentes inventados, o texto/premios del creador.
6. Convención de turnos: contar 15 acciones de Serrabeak y permitir responder al mecanismo 3/6/9/12/15 antes de agotar el encuentro. La base ensaya esa interpretación; no la consolida como regla nueva del Documento Maestro.

## Pendiente para integrar el cierre

Conectar Nidal–ascenso–meseta con los fundidos existentes, tras los catorce encargos de Riscabruna. Reutilizar al jefe caprino real como guía temporal (no confundir con el Maestro de obras ni duplicarlo en la ciudad). Instalación asistida de pasos y mecanismo visible; ficha calibrada de Serrabeak; derrota/reintento y ambos desenlaces. Visión de la Tableta, testigos, premio único, Estribos, cierre explícito, retorno/revisita y preparación de Zona 2 sin construirla ni revelar su personaje. Pruebas de guardar/cargar durante cada fase y de ambas rutas antes de dar el Acto 1 por cerrado.

## Verificación ejecutada

- Motor cíclico: 22 comprobaciones, sin fallos.
- Ascenso/colisiones/estado/modelo: 12 comprobaciones, sin fallos. Caminata real por cada pasarela, sin salto ni doble salto; no equivale a recorrido narrativo desde el Nidal.
- Interfaz contextual: 10 comprobaciones, sin fallos. Botones reales, piedad, retorno y limpieza al duelo siguiente.
- Regresión de combate: 293 comprobaciones, sin fallos: motor v2 (36), Muro (64), Asedio (37), Duelista (34), Asesino (50), pasivas de Guerrero (40), ritmo por nivel (32).
- Capturas reales fuera de pantalla de los recortes aislados; planos y modelos siguen siendo revisables. No se probaron todavía combate balanceado contra Serrabeak, visión o final narrativo.

Herramientas: `prueba_encuentro_ciclico.gd`, `prueba_ascenso_cumbre.gd` (opcional `--capturas`) y `prueba_interfaz_ciclica.gd`. Ejecutar con perfil de prueba, nunca con la partida personal. Evidencia externa en `Codex/CierreCumbre20261210`.

No se abrió el debugger ni el editor visible, no se modificó el Documento Maestro, no se descargaron paquetes y no se subió a GitHub.

Verificación complementaria de esta base: importación y menú mediante el lanzador habitual correctos; recorrido/movimiento/cámara/agua completados y `ENCARGO_V2_FINAL: true`. El ensayo base de encargos conserva el aviso de cierre de cuatro instancias ObjectDB (QA-03 histórica); no hubo errores de scripts ni recursos en las ejecuciones finales. No se presenta ese aviso como resuelto.
