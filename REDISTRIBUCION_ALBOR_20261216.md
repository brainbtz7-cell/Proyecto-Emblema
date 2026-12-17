# Puerto Albor · redistribución y cuatro módulos para revisar

**Actualización · 17/12/2026:** el creador aprobó estas cuatro piezas y su lote de 84 créditos. Ya están generadas e incorporadas: [estado vigente, galería y gasto](ALBOR_MESHY_20261217.md). Las menciones posteriores a aprobación o generación pendiente describen la etapa histórica de esta propuesta.

[Mapa actualizado de la implementación](arte_diseno/albor/mapa_actual_20261217/albor_distribucion_actual.png) · [SVG y alcance](arte_diseno/albor/mapa_actual_20261217/LEEME.md), preparados el 17/12/2026 a partir de las posiciones actuales.

Se aplica la composición del [plano aprobado](arte_diseno/albor/plano_albor_propuesto_20261216.svg) con la biblioteca actual del proyecto. La aprobación del plano **no se interpreta como aprobación de las cuatro láminas ni de generar modelos 3D**. No hubo operaciones de generación en Meshy ni gastos de sus créditos.

## Distribución incorporada a la aventura

- Albor sigue siendo **una sola etapa**, con las mismas cinco viviendas, taberna, ayuntamiento, siete encargos, actores y servicios. No se agrandaron las casas ni la superficie general del recinto.
- Entrada oeste con explanada y acceso directo a la plaza. Tablón visible desde la llegada, mercader al norte y espacio del instructor al sureste, fuera del eje de tránsito.
- Taberna al suroeste, con el mismo interior, tabernera y descanso. Viviendas repartidas en los bordes norte y sur; puertas orientadas a las calles.
- Ayuntamiento al noroeste, con cubierta orientada al portón, pavimento elevado y una rampa que alcanza la altura real del terreno. Líder, Profeta y aldeanos del portón usan el mismo solar compartido. Los aldeanos se apoyan nuevamente al crear la rampa.
- Muelle al este, conservando sus pasarelas, bote al Cayo y regreso. Barquero, pescadora, redes y cargas acompañan el embarcadero sin obstruirlo.
- Ramal norte a Praderas separado de las casas y del patio cívico. Se conecta a la plaza mediante una calle propia; conserva guardia, bloqueo hasta siete encargos de Albor, fundido y encuentro posterior del Bardo rumbo a Riscabruna. Señal física «Praderas de Piedra · Hacia Riscabruna» al comenzar el ramal. No se reconstruye Riscabruna en este pase.
- Cinco calles compartidas por el suelo y el minimapa. Arena más clara y tierra firme en vías/plaza, pasto en bordes. La vegetación respeta solares, patio y corredores; árboles apartados del nuevo ayuntamiento y del ramal.
- Preview exterior actualizada con la misma distribución y el mismo suelo del recinto, sin colisiones, conversaciones ni copias estáticas de habitantes. El río y la ribera opuesta se conservan.
- La huida tras la acusación pasa alrededor del nuevo tablón y termina en la misma salida oeste. Veto del guardia, permiso con el jefe y tres conversaciones interiores conservados. No cambia la lógica de combate, clase, cacerías o recompensas.

## Datos y compatibilidad

`mundo/albor/distribucion_espacial.gd` concentra solares, orientación de casas, posiciones de servicios, utilería, centro cívico y calles. Son datos editables para recolocar manualmente. Se conservan la separación espacial X/Z y el relieve; los tres recursos de terreno preparados se regeneraron porque sus huellas incluyen esta configuración, manteniendo la carga preparada. No se modificaron los modelos ni el catálogo de colisiones de Riscabruna.

Revisión geográfica **9**. Una partida previa guardada dentro de Albor se apoya en la nueva entrada segura para evitar aparecer dentro de una casa trasladada. Una huida antigua en curso retoma el último tramo hacia la salida. Inventario, clase, misiones, asignaciones del Maestro y permiso del guardia conservan sus datos. No se requiere Nueva partida.

Archivos jugables: `albor.gd`, `distribucion_espacial.gd`, `ayuntamiento.gd`, `salida_a_praderas.gd`, `suelo_de_albor.gdshader`; posición del patio en `intriga_de_albor.gd`; ruta en `acusacion_y_huida_albor.gd`; migración en `salbruma.gd`; tres `.res` de `mundo/preparados`. No se modificaron `project.godot` ni la escena grande de Salbruma.

## Láminas

[Abrir las cuatro juntas](arte_diseno/albor/modulos_20261216/galeria.html):

1. [Fachada cívica costera](arte_diseno/albor/modulos_20261216/01_fachada_civica_v1.png).
2. [Vivienda de pescadores](arte_diseno/albor/modulos_20261216/02_vivienda_pescadores_v1.png).
3. [Cobertizo de trabajo](arte_diseno/albor/modulos_20261216/03_cobertizo_trabajo_v1.png).
4. [Módulo de roca y talud](arte_diseno/albor/modulos_20261216/04_roca_talud_v1.png).

Láminas originales creadas mediante la herramienta integrada de imágenes; cada PNG tiene una perspectiva principal y estudios auxiliares. [Prompts completos](arte_diseno/albor/modulos_20261216/prompts.json), [procedencia y huellas](arte_diseno/albor/modulos_20261216/procedencia.json). Detalles secundarios de los estudios, escala impresa y solución de puertas deberán consolidarse en vistas limpias antes de enviarlas a Meshy. No son archivos listos para representar varias piezas simultáneas en una sola generación.

Presupuesto anterior: **84 créditos estimados**, cuatro modelos a 21 cada uno con T3 Preview + Meshy 7 PBR 2K y ajuste de tamaño. Volver a consultar la cotización antes de generar. **Este pase consumió cero créditos de Meshy.** Las fachadas actuales siguen siendo las del proyecto; las láminas todavía no aparecen como modelos en el juego.

## Verificación

**125 controles aprobados:** redistribución/recorrido/apoyo/migración 37; Maestro/veto/carga preparada 46; geometría preparada 42. Sin errores de script en las ejecuciones finales; permanece el aviso conocido del almacén de certificados de Windows.

Registros en `arte_fuente/redistribucion_albor_20261216`. Comprobación automática sin ventanas y con perfil temporal; no se tocó el guardado habitual. Se recorren entrada/plaza, muelle, taberna, rampa cívica, salida a Praderas y los cinco tramos de huida sin salto. Se comprueban apoyo y acceso a NPC, metadatos del plano, preview, migración antigua, persistencia del Maestro y veto, y validez de la geometría preparada. No equivale a una revisión artística del pueblo en pantalla ni a una partida completa de los siete encargos.

**Provisional:** arquitectura existente reutilizada hasta aprobar las láminas y generar/importar sus modelos. El pavimento/rampa cívicos y el cartel del ramal usan materiales básicos originales. Se conserva el presupuesto orientativo y los textos de enlace sujetos a revisión del creador.
