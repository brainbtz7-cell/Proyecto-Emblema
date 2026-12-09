# Riscabruna · Muestra de arquitectura romana adaptada

Continuación del 09/12: el creador aprobó las variantes y pidió construir la ciudad revisando cada edificio. Primera construcción independiente con 28 modelos individuales y dos distritos en [CIUDAD_RISCABRUNA.md](CIUDAD_RISCABRUNA.md). Este visor conserva la comparación de seis modelos que originó la biblioteca; no es la única variedad usada en la ciudad.

09/12/2026. El creador aprobó la primera muestra y pidió mayor variedad de alturas y colores, conservando el estilo de construcción. Biblioteca ampliada a seis modelos: tres iniciales y tres variantes, conservando el acabado 3D actual y la distribución del [plano de ciudad](PLANO_RISCABRUNA.md). Todavía no sustituye la ciudad de aventura.

## Abrir la muestra

Doble clic en **Ver_Fachadas_Riscabruna.cmd**, en la carpeta Emblema. Se abre un visor independiente sin editor ni depurador. Usa su propio perfil en `Codex/MuestraRiscabruna/perfil`, desactiva el guardado y no crea protagonista jugable, encuentros, NPC o recompensas.

- **0:** conjunto; **1:** vivienda; **2:** taller; **3:** edificio cívico.
- **B / botón de variantes:** alternar las tres fachadas iniciales y las tres nuevas, conservando giro, zoom y encuadre. El visor abre con las variantes.
- Botón derecho y arrastrar: girar la cámara. Rueda: acercar/alejar.
- **F:** siguiente encuadre. **Esc:** cerrar.

La cámara es de inspección arquitectónica; no reemplaza la cámara de la aventura. El suelo y la separación de los edificios son de exposición, no una nueva distribución de Riscabruna.

![Variantes de altura y color](arte_diseno/riscabruna/fachadas/05_variantes.png)

## Variedad incorporada

| Variante | Altura de muro / cumbrera | Diferencia de composición |
| --- | --- | --- |
| Vivienda de dos plantas · ocre suave | 6,6 / 8,45 m | Cuerpo más estrecho, planta superior con ventanas frontales/laterales y franja de piedra entre pisos |
| Taller bajo · terracota apagada | 3,55 / 4,90 m, sin contar chimenea | Cuerpo más ancho, faldones más tendidos y portón adaptado para quedar bajo la cubierta |
| Archivo alto · gris salvia | 7,4 / 9,05 m | Volumen más estrecho y alto, ventanas superiores y galería de dos arcos |

Las alturas son de los modelos de muestra, no normas canónicas o dimensiones finales de la ciudad. Se mantienen puerta/ventanas a escala de uso, basamento, piedra tallada y la misma familia de tejas. No es una escala uniforme aplicada a los tres modelos. El marfil inicial se conserva como cuarto color disponible para combinar edificios en cada distrito.

- [Vivienda ocre de dos plantas](arte_diseno/riscabruna/fachadas/06_dos_plantas.png).
- [Taller bajo terracota](arte_diseno/riscabruna/fachadas/07_taller_bajo.png).
- [Archivo alto gris salvia](arte_diseno/riscabruna/fachadas/08_archivo_alto.png).

## Tres familias

| Modelo | Composición de muestra | Uso futuro propuesto |
| --- | --- | --- |
| Vivienda cantera | Revoque marfil, zócalo y esquinas de piedra, porche de madera, postigos, banco y vasijas | Casas de trabajadores y canteros |
| Taller de piedra | Portón ancho con arco, toldo de lino, mesa de herramientas, piedra acopiada y chimenea | Talleres y herrería, variando utilería y medidas |
| Casa cívica | Galería con tres arcos abiertos, columnas sencillas, escalera amplia, puerta profunda y bancos | Registro, archivo, galería o casa del jefe |

Piedra cálida, carpintería oscura y tejas de terracota apagada. Texturas de grano fino y materiales mates; sin nuevo sombreado cómic, contornos o conversión de los personajes. Los arcos son geometría con huecos reales. Las juntas de las tejas tienen soporte opaco continuo para evitar puntos de luz sobre los muros.

Las seis piezas comparten la familia de materiales pero cambian ancho, altura, color, acceso y presencia del pórtico. Están exportadas a GLB con basamento, muros, cubierta, galería, carpintería y utilería separados. El código de construcción y el archivo Blender se conservan para ajustar ventanas, proporciones y mobiliario.

- [Vivienda](arte_diseno/riscabruna/fachadas/02_vivienda.png).
- [Taller](arte_diseno/riscabruna/fachadas/03_taller.png).
- [Edificio cívico](arte_diseno/riscabruna/fachadas/04_civico.png).

## Alcance y pendientes

Esta muestra evalúa siluetas, materiales y fachadas. No es una reconstrucción completa de Riscabruna ni un intento de reproducción arqueológica. Los relieves geométricos son de estudio; no agregan emblemas religiosos o costumbres caprinas al canon.

Las puertas tienen hojas de muestra y no se abren. Las escenas reutilizables todavía no incluyen colisiones de edificio, interiores transitables, retirada de cubiertas o lógica de servicios. Esas funciones se incorporarán con los sistemas existentes cuando se construya la ciudad, preservando accesos reales a los habitantes y evitando piezas que desaparezcan arbitrariamente en la fachada.

Las plantas iniciales son de 8,4 × 6,6 m, 11,2 × 8 m y 14 × 9 m, sin contar galerías/alero. Se ajustarán al plano aprobado; no hay que llenar automáticamente las 28 huellas con la misma escala. Patios, aleros, rampas y espacio de cámara deben comprobarse con la maqueta. La ciudad jugable, sus siete misiones actuales, clases, anatomía, guardados y Documento Maestro siguen sin cambios.

## Archivos y reproducción

- `herramientas/blender/construir_fachadas_riscabruna.py`: fuente original y configuración de proporciones/materiales.
- `arte_fuente/riscabruna_romana/Fachadas_Riscabruna.blend`: fuente editable con texturas empaquetadas.
- `arte_fuente/riscabruna_romana/procedencia.json`: origen, semilla y alcance.
- `mundo/riscabruna_muestra/`: seis escenas reutilizables, modelos y texturas extraídas por Godot.
- `herramientas/muestra_riscabruna/`: visor y captura de cuatro vistas por grupo.
- `Ver_Fachadas_Riscabruna.cmd`: acceso independiente; `/comprobar` importa y abre la escena sin ventana.

Para reconstruir los modelos, ejecutar Blender en segundo plano con `--python herramientas/blender/construir_fachadas_riscabruna.py` y después importar en Godot. No requiere paquetes o assets externos. La biblioteca es original; no descarga ni transforma archivos de terceros.

Las capturas se regeneran abriendo la escena con `--sin-guardado --capturar-fachadas <carpeta>`. El visor guarda ocho PNG y cierra: cuatro de la biblioteca inicial y cuatro de las variantes, con encuadres equivalentes. Los registros locales están en `Codex/MuestraRiscabruna` y las imágenes de revisión también se conservan en `arte_diseno/riscabruna/fachadas`, carpeta excluida de la importación del juego.

## Verificación

Blender completó los seis GLB y la fuente editable. Importación, apertura sin ventana y render final en Godot 4.7.2 / Forward+ sin errores o advertencias del motor. Se revisaron las ocho capturas reales; corregidos el paso de luz por juntas y una conversión de color de las texturas. Ventanas adicionales, franja entre plantas y puerta del taller bajo ajustadas a sus cuerpos, sin cruzar la cubierta. El acceso `/comprobar` terminó correctamente. El perfil del visor no contiene archivos de partida JSON.

Regresiones existentes de movimiento, saltos, cámara, agua y encargo del pescador ejecutadas sin ventana y con perfiles separados. Sus resultados no validan colisiones o interiores de estas fachadas: esas funciones aún no están incorporadas. No se abrió depurador o editor visible ni se publicó a GitHub.
