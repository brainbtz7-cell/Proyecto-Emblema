# Aliento aplicado a los personajes

Aprobación expresa del creador: se adopta **Aliento**, los tres trazos orgánicos que nacen de un mismo punto. El Portavoz lleva la forma aprobada; El Marcado, exactamente la misma girada 180°. Umbral, Vínculo y la anterior E quedan como propuestas históricas. El título EMBLEMA se conserva: su posible integración con la marca se revisará aparte.

## Aplicación

- Portavoz Meshy: marca pequeña sobre la piel visible de la garganta, por encima del peto. Superficie de 280 vértices que conserva los huesos y pesos de los vértices originales. El modelo, sus texturas, manos, agarres, clips y la pose de enlace permanecen intactos.
- El Marcado: cicatriz de tono oscuro en la garganta visible del maniquí existente, bajo la barba y encima del peto. Se baja ligeramente el borde del peto y se deja el cuello como piel para que no sea una insignia pegada a la armadura. La figura completa sigue siendo **provisional**, no un nuevo modelo aprobado.
- No hay pulso permanente. La marca del Portavoz cobra luz durante el resplandor ya existente de la salvación y vuelve a su estado tenue al despertar o interrumpirse la secuencia. No se cambia su duración ni su progresión narrativa.
- Arena e inventario reconstruyen una sola marca, asociada a su propio esqueleto y con material independiente. El maniquí también reconstruye una sola figura al duplicarse para la arena.

## Fuente y edición

`efectos/marcas/aliento.tres` contiene tamaño, centro, separación de piel, pigmentos y luz editables. `marca_aliento.gd` construye la superficie vinculada; `piel_aliento.gdshader` recorta únicamente la región de Aliento de la lámina aprobada. La inversión se realiza sobre las mismas coordenadas, no a partir de otro dibujo.

`lamina_aprobada.res` es una conversión nativa sin cambiar un solo píxel del PNG original; evita exigir una importación global al jugar. `herramientas/preparar_lamina_aliento.gd` permite reproducirla. La fuente completa sigue en `arte_diseno/kharzun/marcas_v2/alternativas_umbral_vinculo_aliento.png`. No se pintaron ni reemplazaron las texturas del protagonista.

## Comprobación y límites

**Revisión visual posterior:** [galería, correcciones y alcance](ALIENTO_REVISION_VISUAL.md). Se corrigen la ocultación por el peto, el reflejo del Portavoz y los restos de la cartela, conservando la misma lámina.

27 controles sin ventanas en `herramientas/prueba_marcas_aliento.gd`: 14 clips, cuatro fases de cada uno, pesos, pertenencia al esqueleto, copias, materiales independientes, inversión, máscara y fuente intacta. Separación máxima medida entre la marca y la piel animada: **0,000601 m**. La geometría permanece fuera de barba/peto en El Marcado provisional.

Además se comprobaron los 138 contratos del prólogo ampliado, cierre y salvación. Aquella comprobación fue funcional y geométrica. La revisión gráfica posterior específica de Aliento está documentada por separado; la galería antigua del prólogo sigue como antecedente.

Registros iniciales acotados: `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/Aliento`. Sin ventanas, sonido nuevo, créditos Meshy, modificación del Documento Maestro o publicación remota.
