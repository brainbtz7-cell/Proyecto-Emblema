# Krabchio especial y anómalo · cuatro vistas individuales

El creador aprobó los dos diseños de la [lámina v1](../lamina_v1.png). Se entregan **ocho PNG de 1536 × 1024**, originales generados sin recorte, reflejo o remuestreo. [Abrir galería](galeria.html).

| Vista | Especial de cacería | Anómalo |
|---|---|---|
| Frente | [01_frente.png](especial/01_frente.png) | [01_frente.png](anomalo/01_frente.png) |
| Perfil izquierdo, frente hacia la izquierda | [02_izquierda.png](especial/02_izquierda.png) | [02_izquierda.png](anomalo/02_izquierda.png) |
| Espalda | [03_espalda.png](especial/03_espalda.png) | [03_espalda.png](anomalo/03_espalda.png) |
| Perfil derecho, frente hacia la derecha | [04_derecha.png](especial/04_derecha.png) | [04_derecha.png](anomalo/04_derecha.png) |

ZIP en `Codex/Entregas`: `Krabchio_Especial_Meshy_20261216.zip` y `Krabchio_Anomalo_Meshy_20261216.zip`, cuatro imágenes cada uno. Extraer y cargar juntos los cuatro PNG de una sola variante; procesar especial y anómalo por separado. La galería/lámina no son entradas del modelo.

## Continuidad visual

Un animal por imagen, fondo blanco, pose quieta y neutra, caparazón nivelado, patas apoyadas, ojos alineados con el cuerpo y pinzas relajadas algo abiertas. Frentes corregidos para mostrar **seis patas caminadoras, tres a cada lado, además de dos brazos con pinzas**. De perfil se ven las tres patas cercanas y las lejanas quedan ocultas; de espalda las pinzas y ojos permanecen delante del cuerpo, mayormente ocultos por el caparazón. No faltan ni se agregan miembros por cambiar de vista.

- **Especial:** azul pizarra/arena envejecidos, bordes gastados y percebes; cristales pastel opacos/mellados y gran cristal rosa roto. La pinza derecha anatómica es dominante: aparece a la izquierda del observador de frente, cerca en el perfil derecho y lejos en el izquierdo. Conserva su mella y desgaste claro. No se invierte el dibujo para crear el otro costado.
- **Anómalo:** caparazón violeta oscuro, bordes marfil/arena, vetas ámbar y cristales violetas/ámbar con crecimiento irregular. Brillo contenido. El perfil derecho se corrigió para bajar las pinzas al reposo de las otras vistas.

Se inspeccionaron orientación, pose, pinzas, conteo de patas visible, paleta y encuadre de las ocho salidas. Son **referencias ilustradas, no proyecciones de una malla única**: pueden variar pequeños cristales, percebes, proporciones, pliegues de placas y ángulos entre vistas. El reverso y costados ocultos se reconstruyen como continuación del diseño aprobado. Tras generar el 3D, comprobar lateralidad de pinza grande, dos pinzas separadas de seis patas, posición de cristales y ausencia de miembros fusionados. No se definen nuevas mecánicas por el aspecto.

## Procedencia

Se usó **image_gen integrada**, desde la lámina aprobada, Krabchio normal y las vistas neutrales nuevas. [Prompts y correcciones exactos](prompts/), [dimensiones y SHA-256](archivos.json), [preparación](preparacion.json). Ocho PNG distintos verificados por firma, dimensiones y CRC; ambos ZIP comprobados por contenido y CRC, cuatro PNG cada uno. Fuentes y lámina intactas. No se generó 3D ni se gastaron créditos Meshy.

El creador generará los modelos. El aumento jugable del 30 % de los especiales y los ajustes de Domador/autoguardado se documentan por separado en [la guía del juego](../../../../AJUSTES_DOMADOR_CACERIAS_20261216.md); los modelos actuales de Krabchio especial y anómalo no se reemplazan hasta recibir los nuevos.
