# Procedencia de las ilustraciones del cierre

Método: herramienta integrada `image_gen`, dos generaciones con imágenes de referencia; sin CLI ni llamadas a Meshy. Los originales se copiaron al proyecto sin edición de píxeles. El juego usa `region_uv` para leer cada cuadrante y ajustar el encuadre.

## Referencias

- `interfaz/narrativa/arte_vinetas/rostro_abierto.png`: identidad aprobada del protagonista.
- `arte_fuente/cueva_muestra_blender/revision/04_forja_exterior.png`: arquitectura y agua parda de Kharzun.
- `arte_fuente/pueblos_costa/revision/06_Bajios_camara_jugable.png`: geografía/paleta de llegada a Salbruma.

## Instrucción común

Create a 2-by-2 CONTACT SHEET of FOUR distinct narrative illustrations, exact equal rectangular quadrants, no gutters, no borders, no text anywhere. This sheet will be sampled by a game into separate comic panels, NOT shown as a finished page. Landscape 4:3 total canvas, high resolution, refined painterly cinematic fantasy illustration, not a screenshot, consistent character identity. Reference 1 is the APPROVED protagonist face: orange Klaimyr reptilian male, angular triangular face, short muzzle, amber eyes, cream throat, orange and charcoal downward fin mane, TWO legs and one compact pointed tail, dark brown leather torso and shoulder armor, no weapons in hands. Reference 2 is Kharzun architecture and WATER PALETTE: completely submerged brown-water capital, clay, rock and sand, blocky monumental heavy stone details, very little bronze, suspended sediment and sparse bubbles; NO BLUE water, NO sky, NO sea surface, NO fire. Reference 3 is only Salbruma coast geography when explicitly requested. Human-like upright anatomy with reptilian head, no humans, no centaurs, no quadruped hero, no huge tail fin. Faces and important actions centered in EACH quadrant so independent portrait/landscape cropping is possible. Lower 25% of each quadrant subdued for LIVE text to be added by the game; do not paint boxes or writing. No magical symbols or invented emblem. Authorities and king must remain OFFSCREEN.

## Indicaciones por imagen

Resumen normalizado de las indicaciones específicas de cada generación, para reproducción artística; no es una transcripción literal de esos fragmentos.

**denuncia.png:** arriba izquierda, Antico en manto pardo acusa hacia una autoridad ausente del encuadre; arriba derecha, guardias Klaimyr reciben la orden; abajo izquierda, sombras y búsqueda ante la posada; abajo derecha, el protagonista abandona la posada con su equipo, manos libres. Sin autoridad visible, nuevo delito, nombre o símbolo. Todas las escenas bajo el agua parda.

**huida.png:** arriba izquierda, persecución en la calle; arriba derecha, protagonista huye nadando horizontalmente; abajo izquierda, entrada de Kharzun queda atrás; abajo derecha, costa de Bajíos tras una elipsis, sin representar embarcación, portal ni mecanismo de traslado. Mismo protagonista, armadura y cola corta en todas las escenas.

## Archivos finales y originales

- Final: `interfaz/narrativa/arte_cierre/denuncia.png`
  - Original: `C:/Users/Emi/.codex/generated_images/01a103f5-d2c2-7ef0-99d7-90ce65e68e03/exec-04e9a47c-118b-4c75-8b9f-e0d34d82921f.png`
  - SHA-256: `3ec4ea6c9132e1370cd1e789c6e4df3e72ee7306c274c0b94526b2b4b1e6ffaf`
- Final: `interfaz/narrativa/arte_cierre/huida.png`
  - Original: `C:/Users/Emi/.codex/generated_images/01a103f5-d2c2-7ef0-99d7-90ce65e68e03/exec-33ae1897-8b5d-42f3-a9cf-5420640040c4.png`
  - SHA-256: `3173a49b6a0bf326888e5a23a2663cb90a9af763300363ba3b1b1f029275c865`

Las ilustraciones no fijan un nuevo modelo 3D de Antico. Sus detalles visuales secundarios permanecen provisionales. Textos y entramado se dibujan en el juego, no en las imágenes. La composición de lectura se encuentra en `mundo/kharzun/cierre/paginas.json`; las dos láminas fuente no son páginas finales.
