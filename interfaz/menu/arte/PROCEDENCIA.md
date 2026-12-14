# Cueva profunda · imagen aprobada para el menú

## Título ambiental · 14/12/2026

«Proyecto Emblema» se compone como texto dinámico con Cormorant Garamond ya incluida y su licencia existente en `interfaz/fuentes`. No hay nueva generación o edición de imágenes, fuente descargada o modificación destructiva de las ilustraciones. La misma máscara SVG del macizo oculta parcialmente las letras mediante un shader; no incorpora símbolos o elementos narrativos. Configuración y límites en MENU_CUEVA_LA_VOZ.md; resultado visual pendiente de revisión.

## Mapa de planos de roca · 14/12/2026

`planos_roca_cueva.svg`: recurso vectorial original de datos, 1672 × 941, trazado sobre el encuadre compartido por v2/v3. Rojo = túnel profundo; verde = pared intermedia; azul = boca/macizo cercano. Los canales se mezclan en los bordes mediante trazos de opacidad graduada y se normalizan en el shader. No se interpretan como colores de iluminación ni llevan conversión sRGB; tampoco se muestran directamente.

Usado para profundidad ambiental y distribución de reflejos, dentro del contorno/suelo ya existentes. No es una imagen generada, paquete descargado o modificación destructiva del arte; las ilustraciones aprobadas permanecen intactas. Trazado reemplazable al cambiar el fondo, resultado estético pendiente de revisión.

## Exterior recuperado de v2 · 14/12/2026

`alrededores_cueva_v2.png`: copia íntegra de `exec-11645d66-f6db-4095-9a83-907b16d0aa4c.png`, generada previamente con la herramienta integrada para esta conversación. Resolución 1672 × 941; SHA-256 `6bd387fa5b76721c9a8bd9be28f45efb17f6f3f22bf33fd59b7a8525410a5f65`. No hay nueva generación, descarga ni retoque del PNG. La v2 tiene el mismo encuadre distante que v3, pero conserva detalles exteriores que esta última oscureció.

Se utiliza exclusivamente fuera de la máscara de la cueva, con recuperación de sombras e intensidad propias en el shader. Su suelo queda oculto mediante una franja independiente. V3 sigue siendo la imagen central y la imagen aprobada original permanece intacta. Incorporación pendiente de valoración visual; esta decisión sustituye la nota histórica inferior sobre v2 no incorporada.

## Algas originales de ensayo · 14/12/2026

`algas_cueva_v1.png`: imagen generada con la herramienta integrada, fondo transparente RGBA, 1024 × 1536. Origen `exec-0ac0f7f7-5002-425c-bae4-80750e74a869.png`; SHA-256 `b0e6f5d0543346224f2fdce3ae95fb93d1198cbb0077f4da1c7b73edb24484c4`. Copiada íntegra y usada en tres grupos recolocables. El shader aplica iluminación nocturna, balanceo y tratamiento del borde alfa sin modificar el PNG. No es un asset descargado/comprado; todavía pendiente de valoración estética.

Prompt usado:

> Use case: stylized-concept, transparent game-environment foliage asset. Create ONE isolated small cluster of underwater coastal algae for compositing onto the rocks of a very dark submerged cave menu. Genuine transparent alpha background, no ground plane and no surrounding scene. Premium refined fantasy environment illustration with believable dimensional form and slightly painterly 3D material shading, not pixel art, not a cartoon icon. Cluster has around six slender flexible ribbon-like fronds of varied length, a few shorter curled blades, subtle waviness and tapering translucent tips, all emerging from one compact natural holdfast at bottom center. Muted desaturated blue-green and dark olive tones; soft cool diffuse underwater shading without sunlight, hard glints, neon glow or luminescence. Very restrained low-key lighting but enough material detail to remain usable when darkened in-engine. Main fronds curve gently in slightly different directions; silhouette delicate and irregular, not symmetric and not a terrestrial fern, grass tuft or bush. Vertical composition with the entire plant visible, wide empty transparent padding on every edge and especially above the tips, holdfast inside bottom margin. No rocks, sand, pot, water surface, bubbles, fish, symbols, text, logo, cast shadow, checkerboard or opaque background. Deliver a single clean high-quality RGBA cutout. This is original temporary algae art, not a copy of a commercial asset.

## Máscara de contorno · 14/12/2026

`mascara_contorno_cueva.svg` es un recurso vectorial original de visibilidad trazado en coordenadas de la ilustración v3. No es una nueva imagen generada ni un paquete externo: blanco conserva la cueva, negro oculta el entorno y las franjas grises suavizan el borde. El trazado sigue rocas/salientes y reemplaza el recorte ovalado rechazado. Su `<path id="cueva">` se puede editar al modificar la composición. Ilustraciones anteriores intactas; sin nueva aprobación estética inferida.

## Vista vigente de ensayo · siluetas abisales v3

`cueva_abisal_siluetas_v3.png` responde a los pedidos posteriores: encuadre más alejado, oscuridad nocturna, contornos apenas legibles y ausencia de suelo reconocible. Es una nueva versión para revisar, no una aprobación estética inferida. La imagen aprobada original descrita debajo permanece intacta.

- Herramienta integrada de generación/edición de imágenes; sin paquetes externos.
- Origen final: `exec-d1a29341-c49a-44c2-82a8-804d3b6ea7fa.png`, carpeta de imágenes generadas de esta conversación.
- Resolución: 1672 × 941; SHA-256: `13f5efa796252728ecca49dac7339c2055ebeff5e62cbf63e77d4c6bb5b8fa0a`.
- Referencia de la edición: propuesta intermedia `exec-11645d66-f6db-4095-9a83-907b16d0aa4c.png`, generada desde la imagen aprobada con retirada del encuadre de aproximadamente 25 %. Inicialmente no se incorporó porque mostraba suelo; ahora se reutiliza únicamente su exterior, con suelo oculto, según el bloque vigente superior.

Prompt final de edición usado:

> Edit this exact distant underwater cave artwork. Critical correction from the art director: it is STILL FAR TOO BRIGHT and the FLOOR MUST NOT BE VISIBLE AT ALL. Keep the pulled-back centered frontal cave composition and professional dimensional painted quality, but create genuinely nocturnal, near-black abyssal darkness. The viewer cannot tell whether the foreground is a bottomless void or water continuing into the depths. Entire bottom third: nearly featureless blue-black darkness; absolutely NO visible sand, floor plane, seabed texture, path, ripples, stones, shoreline, horizontal ground line, reflective floor, or pool. All of that must disappear into the darkness organically, with no rectangular vignette boundary or blur smudge. Cave rocks themselves should be mostly BLACK SILHOUETTES, with only a few extremely faint cold desaturated contour slivers around the distant arch to make its outline just readable. Greatly suppress the illuminated rock faces and all exterior surface texture. Near-black empty deep water fills the surrounding space. No glow from above or outer lighting, no overhead surface, no sky, no rays, no horizon. Keep just a VERY SMALL, exceptionally dim diffuse hint of hidden light deep inside the cave around normalized (0.51,0.58), leaving the rest of the tunnel inscrutable and black. No visible lightning bolt, no glowing ball or portal, no brightly lit cave interior. Atmosphere: mysterious, ominous, intimidating oceanic depth, a little frightening, night-black isolation, uncertainty about what lies below, subtle monumental silhouette. Do not add monsters, people, eyes, symbols, UI, words or buttons. This is a background only, wide 16:9. Preserve the distant framing, do not zoom in. Prioritize the explicitly requested dark silhouettes and total concealment of the floor over showing off detailed scenery.

El recurso visual se importa sin pérdida o reducción de resolución. Los ajustes de oscuridad y la ocultación adicional del primer plano se aplican por separado, sin retocar destructivamente el PNG.

## Antecedente · imagen aprobada original

`cueva_profunda_aprobada.png` es la segunda propuesta generada con la herramienta integrada de imágenes en esta conversación. El creador respondió «Muchísimo mejor» y luego aprobó animarla e incorporarla al menú.

- Resolución original: 1672 × 941 píxeles.
- SHA-256: `0cedb25939133c57cea8a9890c2cd9d0a4c0bc31dd8aa7d60f6ac5e596df5c8a`.
- Archivo de origen: `exec-ef702ea3-06f0-4c8d-9553-725f5bfa46ee.png`, en la carpeta de imágenes generadas de esta conversación.
- Copia idéntica, sin retoques destructivos, reducción de resolución o incorporación de textos.
- No es un paquete descargado ni un asset comprado de terceros. No se le atribuye una licencia externa o exclusividad no comprobada.

## Dirección aprobada

Cueva sumergida vista desde fuera y de frente, centrada, con menos brillo que la primera propuesta. Sin superficie ni rayos de sol: agua profunda y aislada. Roca detallada y un pequeño resplandor sobrenatural tenue dentro. Sin personajes, símbolos, rótulos o botones dibujados.

## Prompt de revisión usado

> Edit the previous generated underwater cave artwork. Preserve its professional high-detail fantasy environment illustration quality, natural weathered stone, sandy bottom, believable cave depth, and wide 16:9 composition. Make these specific changes: 1) Recompose with the cave entrance CENTERED horizontally in the image, facing directly into it from outside; its mouth should be the clear central focal point, with rock masses balanced naturally on both sides. No reserved side area for menu controls. 2) This cave is in DEEP, ISOLATED water. Remove ALL visible water surface, ripples at the top, sky, surface line, overhead sunlight shafts, sunbeams and bright caustic patterns on sand or rock. The upper portion must be dark deep-water haze and shadowed rock, with no indication that the surface is close. 3) Substantially lower the overall brightness and especially the internal glow. Use restrained soft diffuse deep-blue/teal ambient illumination sufficient to read rock forms and entrance silhouette, with rich shadow gradations rather than black clipping. The cave interior is mostly dark; only a tiny, faint, localized pale blue supernatural glimmer bends around a distant interior rock, much softer and dimmer than before. No bright portal, halo, electric bolt or floodlight. Mood: profound depth, stillness, solitude, mysterious sacred presence without depicting any entity. Material details remain refined and readable where dim ambient light catches them. Sparse fine suspended particles only, no flashy glitter. Desaturated slate-teal rocks, muted sandy floor, darker blue water. Do not add text, UI, characters, fish, symbols, structures or logos. Deliver a single polished finished environmental image.

La animación se aplica por separado en `fondo_cueva.gd` y `imagen_sumergida.gdshader`. La ilustración sigue disponible intacta para futuros ajustes o sustituciones.
