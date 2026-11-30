# Catálogo Klaimyr · adaptación por diseño

**Capitán, 30/11/2026:** selección explícita del jefe ocre moteado 11. Copia con rig/tridente y animaciones integrada en La última marea; estudio estático conservado. Ver **CAPITAN_KLAIMYR_OCRE.md**. El catálogo sigue mostrando las fuentes estáticas, no los rigs de juego.

**Integración del robusto, 29/11/2026:** la referencia 12 aprobada tiene una copia con rig y animaciones en exploración/combate. Fuente y exportación estáticas del catálogo conservadas, sin reconstruir su anatomía. Ver **BANDIDO_ROBUSTO_JUGABLE.md**. El capitán fue incorporado posteriormente como jefe ocre 11 el 30/11; las otras variantes conservan su estado previo.

**Actualización del Portavoz:** el creador autorizó su sustitución como protagonista predeterminado después de refinar altura, rostro y melena. La versión jugable con rig es independiente del GLB estático del catálogo; ver [PORTAVOZ_JUGABLE.md](PORTAVOZ_JUGABLE.md). Los otros doce estudios conservan su estado anterior.

El creador aprobó visualmente el refinado del bandido robusto 12 y autorizó trabajar los otros diseños, incluido el Portavoz, pidiendo respetar sus identidades en vez de repetir la misma figura. Se preparan once bandidos adicionales y el Portavoz: doce piezas nuevas, trece entradas contando el robusto aprobado.

## Abrir y comparar

**Ver_Modelos_Klaimyr.cmd** abre el catálogo en Godot. Elegir con el selector o **←/→**; **F** muestra la imagen original exacta de la pieza; **B** abre su archivo nativo en Blender instalado. **V** cambia entre tres cuartos, frente, perfil, espalda y rostro. **C** oculta equipo/arma, **M** muestra arcilla, **S** silueta, **P** definición del juego, **Espacio** gira y **Esc** sale.

**Abrir_Portavoz_en_Blender.cmd** abre directamente el estudio del protagonista Klaimyr. **Abrir_Bandido_en_Blender.cmd** conserva su acceso al robusto aprobado. El catálogo no carga ni modifica la partida.

| Referencia | Pieza | Identificador |
| --- | --- | --- |
| 1 | Bandido naranja · tridente | bandido_naranja_tridente |
| 2 | Bandido ocre · espada | bandido_ocre_espada |
| 3 | Bandido élite oscuro | elite_oscuro |
| 4 | Bandido robusto · espada | bandido_robusto_espada |
| 5 | Bandido verde esbelto | bandido_verde_esbelto |
| 6 | Guerrera azul | guerrera_azul |
| 7 | Bandido rojo corpulento | bandido_rojo |
| 8 | Jefe verde | jefe_verde |
| 9 | Jefe gris | jefe_gris |
| 10 | Jefa púrpura | jefa_purpura |
| 11 | Jefe ocre moteado | jefe_ocre |
| 12 | Bandido robusto · manos vacías · aprobado | bandido_robusto |
| Portavoz | Portavoz Klaimyr | portavoz_klaimyr |

## Diferenciación y fuentes

Las piezas usan proporciones propias de pecho, cintura, abdomen, extremidades, piernas, rostro y cola. El esbelto verde, las figuras femeninas azul/púrpura, los corpulentos y los atléticos no son recolores del robusto. Crestas cortas, barridas, largas o en corona; chalecos, tirantes, bandas pectorales, pantalones/faldas y hombreras se configuran por referencia. Las referencias 4 y 12 sí representan el mismo diseño corporal con/sin espada; se conserva esa relación. El naranja 1 y el élite oscuro 3 también comparten la familia anatómica que muestran sus imágenes.

Los PNG del ZIP elegido están copiados intactos en `arte_fuente/referencias_aprobadas/catalogo_klaimyr/`; cada perfil conserva nombre original y SHA-256. El Portavoz usa **06_Portavoz_Pose_T/Portavoz reptiliano en pose T frontal.png**: anatomía atlética bípeda, naranja, cresta en corona, tirante y vendas. No se usa Bastiones.png ni el capitán pétreo. La imagen T es referencia de anatomía/indumentaria; el estudio se presenta en pose relajada, todavía sin rig.

Las armas de los bandidos son elementos visuales extraíbles, según sus ilustraciones. El Portavoz se entrega sin arma incrustada: su arma funcional debe seguir dependiendo del estilo/equipo del personaje. Esto no cambia la clase ni habilita un selector de razas/clases en la partida.

## Archivos y edición

- Perfiles editables: `arte_fuente/estudios_klaimyr/perfiles/<id>.json`.
- Fuentes nativas con referencia empaquetada: `arte_fuente/estudios_klaimyr/catalogo/<id>/<id>.blend`.
- Exportaciones: `personajes/modelos/klaimyr/catalogo/<id>.glb`.
- Índice del visor: `personajes/modelos/klaimyr/catalogo/catalogo.json`.
- Construcción: `herramientas/blender/construir_bandido_robusto.py -- --sin-render --perfil arte_fuente/estudios_klaimyr/perfiles/<id>.json`, ejecutado con Blender.
- Dirección reutilizable de anatomía, vestuario y armas: `herramientas/blender/direccion_klaimyr.py`.

El generador conserva su modo por defecto del robusto. Con `--perfil` escribe únicamente la carpeta/GLB de esa pieza. **Regenerar sobrescribe las ediciones manuales de ese estudio**; conservar una copia si se retocó el .blend. Las colecciones de anatomía, equipo y referencia están separadas. Todos los GLB comparten el importador de colores ya existente; los visores comparten cámara y controles.

## Estado y límites

El robusto 12 está aprobado para esta etapa visual y sus archivos de malla se conservan. Las doce adaptaciones nuevas quedan para revisión respecto de sus respectivas imágenes; no se presentan como arte final aprobado. Las espaldas y superficies que no muestran las referencias son interpretaciones de volumen provisionales. Son mallas de estudio densas: faltan retopología/UV finales, rig, pesos y animaciones antes de sustituir personajes funcionales.

El nuevo Portavoz está preparado como candidato visual para elegir un Klaimyr, pero no sustituye todavía al modelo con las animaciones existentes. No se reescribe el movimiento, la cámara, el combate, la selección de estilos/clase, las misiones o el guardado para mostrar arte. Ninguna escena de campaña ni project.godot se modifica.

Sin assets externos, instalaciones, servicios 3D, compras ni publicación remota. Modelado y exportación locales en Blender ya instalado. Verificación: `herramientas/revisar_catalogo_klaimyr.gd`, capturas en `../CapturasCatalogoKlaimyr` y logs contiguos al proyecto con prefijo catalogo_. Los controles técnicos de geometría/materiales complementan la comparación visual; no la sustituyen.

## Verificación del 24/11/2026

- Doce fuentes Blender construidas y exportadas; piel fusionada con una sola isla corporal significativa en cada pieza nueva.
- Godot 4.7.2: importación final sin ERROR/WARNING; catálogo 109 comprobaciones, 0 fallos; visor robusto 15 comprobaciones, 0 fallos.
- Regresión de movimiento `captura.gd prueba` y encargo Uscita `captura.gd encargo` completadas, salida 0 y entrega confirmada. Acceso `Ver_Modelos_Klaimyr.cmd /comprobar`: salida 0.
- Tres vistas por entrada (color, anatomía frontal y rostro), 39 capturas en `../CapturasCatalogoKlaimyr`; `catalogo_color.jpg` reúne las trece entradas y `muestra_modelos.jpg` ofrece cuatro ejemplos. Comparación visual de complexiones, prendas y Portavoz; segunda pasada corrige uniones de brazos delgados, hombreras y bandas pectorales, suaviza pecho atlético y da color naranja a la corona del Portavoz.
- Hash Git de la fuente robusta aprobada: `b245b16f25d1bd81b7183b8a897e1f2dcd2774f9`; de su GLB: `5b0ea747db7d33dbfc9ee2ddff1a9a5e6ed31e19`. Ambos idénticos al commit anterior. Solo cambia la ficha de estado a aprobado.

Las capturas y logs son entregables de revisión locales, contiguos al repositorio. La aprobación visual de los otros doce estudios y su preparación para animación siguen pendientes.

## Corrección de ancho facial · 24/11/2026

El creador pidió estrechar la cara del Portavoz y del Jefe gris y luego aumentar esa reducción. Se aplica `ancho_cara` de **0.70** y **0.68**, respectivamente: 30 % y 32 % menos ancho respecto del catálogo inicial. Es un multiplicador independiente del perfil `rostro`, aplicado solo a la anatomía cefálica con transición suave en el cuello. No altera altura/profundidad del rostro, cuerpo, ropa o armas. Valor por defecto 1 para las demás piezas; no se regeneran sus modelos. Fuentes Blender y exportaciones de estas dos entradas actualizadas, con las referencias originales conservadas.

Comparación antes/después y logs de esta corrección en `../AjusteRostrosKlaimyr`; capturas actuales en `../CapturasCatalogoKlaimyr`. Continúan como estudios sin rig.

Verificación de la reducción cefálica: 109/109 comprobaciones del catálogo; importación sin ERROR/WARNING; movimiento y encargo Uscita completados con salida 0. Comparación de posiciones GLB antes/después confirma conservación de altura/profundidad, cuerpo inferior al cuello y equipo, y factores de ancho cefálico 0.70/0.68. Los GLB pueden reordenar vértices al exportar; se comparan coordenadas ordenadas en el espacio del modelo.

### Afinado localizado del hocico

El creador valoró la reducción, pero pidió afinar específicamente el hocico tomando el Portavoz activo en el juego. Se identifica en `jugador/jugador.tscn` → `jugador/modelos/portavoz_klaimyr.tscn`; su hocico tiene ancho 0.23 frente a cráneo 0.39 (aprox. 59 %), en lugar de la proporción casi pareja del estudio inicial. Se capturó ese modelo funcional sin modificarlo: `../AjusteRostrosKlaimyr/PortavozActivo/cabeza_frente.png`.

Se mantienen los anchos cefálicos ya corregidos y se añade `ancho_hocico: 0.68` a ambas piezas. Afinado adicional progresivo hacia la nariz y frente de mandíbula, sin estrechar uniformemente todo el cráneo; incluye narinas y boca para conservar continuidad. El valor 1 mantiene la forma anterior en los demás perfiles. No se copia el equipo ni la anatomía corporal del modelo funcional. Comparaciones en `../AjusteRostrosKlaimyr`, láminas actuales en `../CapturasCatalogoKlaimyr`.

Remate verificado: importación sin ERROR/WARNING y catálogo 109/109. Comparación geométrica antes/después valida la deformación localizada de cara y hocico, con cuerpo/equipo/altura/profundidad conservados. Primeros planos revisados; `comparacion_hocicos.jpg` muestra el afinado respecto de la cabeza ya estrechada, y `comparacion_rostros.jpg` respecto del catálogo inicial. Movimiento y encargo se probaron durante este ajuste; el remate del hocico no cambia sus archivos ni recursos funcionales.

## Definición posterior del Portavoz

Nueva solicitud: comparar con su diseño y definir el modelo de Blender. El Portavoz recibe acabado propio de rostro, escamas superpuestas, corona laminar, prendas y vendas; se conserva la anchura facial corregida. Los demás estudios permanecen iguales. Fuente, comparación, edición y límites en [REFINADO_PORTAVOZ.md](REFINADO_PORTAVOZ.md).

## Hocicos más cortos · 30/11/2026

El creador pide reducirlos en todos los diseños, incluido el Portavoz. Actualizados los trece nativos/GLB del catálogo y las copias de juego del robusto, capitán y protagonista. Las menciones anteriores a conservar las mallas describen su estado histórico: esta modificación de forma está autorizada por el nuevo pedido. Imágenes aprobadas intactas. Configuración compartida, continuidad del perfil, comparaciones y pruebas en **HOCICOS_KLAIMYR.md**.

## Copias animadas completas de bandidos · 30/11/2026

Las diez variantes pendientes ya tienen copias con rig y animación por arma, además del robusto y el capitán existentes. **Ver_Klaimyr_Animados.cmd** permite ensayar sus doce figuras enemigas; el catálogo estático conserva las trece fuentes, incluido el Portavoz. Siete diseños comunes se reparten por Caleta; otros jefes/élite esperan asignación. No se reconstruyeron las anatomías ni se sobrescribieron las fuentes aprobadas. Ver **VARIANTES_KLAIMYR_ANIMADAS.md**.
