# Uscita especial y Anómalo · cuatro vistas individuales · 16/12/2026

El creador aprobó el Anómalo de la lámina v1 y luego el especial de la v2 con cuerno cortado y cicatrices evidentes. Pidió sus cuatro vistas individuales para generar los modelos en Meshy, manteniendo el diseño y una pose neutra.

[Abrir galería comparativa](galeria.html). **Ocho PNG de 1254 × 1254**, originales generados sin recorte, deformación ni remuestreo. Una criatura y una vista por archivo, fondo blanco, sin rótulos, cabeza alineada con el cuerpo y postura de apoyo tranquila. Los perfiles no tienen la cabeza girada hacia cámara ni una pose de marcha.

| Vista | Especial de cacería | Anómalo |
|---|---|---|
| Frente | [01_frente.png](especial/01_frente.png) | [01_frente.png](anomalo/01_frente.png) |
| Perfil izquierdo, hocico a la izquierda | [02_izquierda.png](especial/02_izquierda.png) | [02_izquierda.png](anomalo/02_izquierda.png) |
| Espalda | [03_espalda.png](especial/03_espalda.png) | [03_espalda.png](anomalo/03_espalda.png) |
| Perfil derecho, hocico a la derecha | [04_derecha.png](especial/04_derecha.png) | [04_derecha.png](anomalo/04_derecha.png) |

## Para cargar en Meshy

Extraer el ZIP de la variante elegida y cargar juntos sus cuatro PNG: frente, izquierda, espalda y derecha. Cada ZIP contiene únicamente esas cuatro imágenes, identificadas y ordenadas por nombre. Procesar el especial y el Anómalo como modelos separados. Los ZIP están junto al proyecto, en `Codex/Entregas/`:

- `Uscita_Especial_Meshy_20261216.zip`
- `Uscita_Anomalo_Meshy_20261216.zip`

La galería y las láminas comparativas sirven para revisar; las entradas del modelo son los archivos individuales de `especial/` o `anomalo/`.

## Identidad y lados

- **Especial:** ocre/crema, membranas azules, un cuerno largo y otro cortado, tres cicatrices curadas sobre el hombro **izquierdo anatómico**. El cuerno cortado también es el izquierdo: aparece a la derecha del observador en la vista frontal y a la izquierda en la trasera. El hombro derecho queda sin cicatrices.
- **Anómalo:** marfil con marcas azul grisáceas, dos cuernos intactos con bandas claras/oscuras. El izquierdo anatómico es más largo, grueso y curvado hacia atrás/afuera; el derecho es más corto y erguido. Se corrigió la superposición de sus raíces en el perfil derecho para distinguir el costado opuesto.
- Ambos conservan cuatro patas, pezuñas, orejas membranosas y cola compacta de abanico de la especie aprobada. No se agregaron extremidades ni otra evolución.

Se contrastaron frente/perfiles/espalda, cuernos y cicatrices por lado, paleta, contorno completo, orientación de cabeza, apoyos y cola. Son ilustraciones complementarias, **no proyecciones extraídas de una malla única**: pequeñas variaciones de escala, planos de color y curvatura pueden persistir. El reverso y el costado antes oculto son una continuación ilustrada del diseño; sus detalles nuevos no se presentan como otra lámina previamente aprobada. Comprobar especialmente los dos cuernos, las membranas y los cuatro apoyos al obtener el modelo de Meshy.

## Procedencia y alcance

Generación y dos correcciones de imagen con **image_gen integrada**. Referencias: [lámina aprobada v2](../lamina_v2.png), diseño normal original y perfiles nuevos usados para fijar identidad entre vistas. [Prompts exactos](prompts/) y [archivos, dimensiones, SHA-256 y paquetes](archivos.json). `preparacion.json` registra las salidas seleccionadas de la herramienta. No se modificaron las láminas v1/v2 ni los originales del creador.

Ocho archivos PNG comprobados por firma, dimensiones y CRC; ocho contenidos distintos. Dos ZIP verificados por contenido y CRC, cada uno con sus cuatro vistas. Revisión visual realizada sobre las imágenes generadas. No fue necesario abrir Godot, editor, debugger, renders del juego ni pruebas de rendimiento. No se generó 3D, no se gastaron créditos Meshy y el juego y las partidas permanecen intactos.
