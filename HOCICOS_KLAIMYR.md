# Hocicos más cortos · todos los Klaimyr vigentes

30/11/2026. Pedido explícito del creador posterior a la incorporación del jefe ocre: reducir el largo de trompas/bocas de todos los Klaimyr, incluido el protagonista. Este pedido modifica las mallas aprobadas anteriores; sus imágenes de referencia permanecen intactas y Git conserva la versión previa.

## Alcance y forma

Los trece diseños del catálogo se actualizan en sus fuentes Blender y GLB: doce bandidos/jefes y Portavoz. Se actualizan también las tres exportaciones articuladas que usa el juego: robusto común/emboscada, capitán ocre y protagonista. Son **15 archivos nativos y 16 GLB**; el Portavoz conserva su rig dentro de la misma fuente del catálogo. Los modelos históricos descartados de la primera galería no son la base de los diseños vigentes ni sustituyen sus figuras actuales.

El ajuste comprime la proyección del hocico hacia la cara, con continuidad en la mandíbula y el puente nasal. Mantiene anchura y altura, ojos separados del ajuste, crestas/melena, paletas, ropa, armas y diferencias anatómicas entre diseños. No se escala toda la cabeza ni se reconstruye la anatomía. La primera revisión mostró un labio nasal saliente; se amplió la continuidad vertical y se situó la raíz de compresión delante de las órbitas para conservar un perfil redondeado.

Los pesos, materiales, atributos de color y esqueletos nativos se conservan. Los controles comparan esas firmas antes/después y verifican que el equipo y el cuerpo fuera del rostro permanezcan iguales. No se regenera ningún rig. No cambian animadores, cápsulas, mecánicas, estadísticas, habilidades, misiones, cámara o guardado.

## Ajustar y reproducir

Configuración compartida: `arte_fuente/estudios_klaimyr/ajustes_hocicos.json`.

- `factor_proyeccion`: **0.60**, conserva el 60 % de la porción que sobresale de la raíz definida; no significa reducir el 40 % del largo total de la cabeza.
- `raiz_hocico_y`: −0.68 en las coordenadas base del estudio. La transformación respeta la profundidad facial y las alturas propias de cada perfil.
- Bandas de altura: entrada suave desde cuello/mandíbula y salida suave hacia la frente, para evitar un escalón sobre la nariz.
- `por_modelo`: permite excepciones por identificador del catálogo sin duplicar la lógica.

`herramientas/blender/hocicos_klaimyr.py` contiene la transformación común. El generador de estudios existente la aplica después del detalle facial y antes de guardar/exportar; así una regeneración conserva el ajuste. No se modifica `Direccion.punto`, que también utiliza el constructor de huesos.

Para editar las **mallas ya existentes sin reconstruirlas**, ejecutar Blender con `--python herramientas/blender/acortar_hocicos_klaimyr.py`. Esta herramienta actualiza fuentes/GLB y fichas de medidas/procedencia. Conserva en cada malla el ajuste aplicado: repetir el mismo valor no vuelve a acortar y cambiarlo deshace primero la corrección anterior. Un factor 1 restaura la proyección previa. No ejecutar encima de retoques manuales sin conservar antes una copia.

Las fichas de las dos copias enemigas se actualizan con el SHA-256 de su fuente modificada. Los hashes de fuentes preservadas que figuran en informes del 29/11 y del capitán previo son antecedentes históricos, reemplazados para estas mallas por este pedido explícito. No se alteran las imágenes aprobadas ni el Documento Maestro.

## Ver y probar

Cerrar la instancia anterior y reabrir el acceso habitual → **Continuar**. El protagonista, comunes y capitán cargan los modelos actualizados sin borrar progreso. Los diseños restantes están disponibles con `Ver_Modelos_Klaimyr.cmd`; V permite alternar frente/perfil/rostro.

Comparación local: `../HocicosKlaimyr/Antes` y `Despues`, 26 vistas por tanda (perfil y tres cuartos de las trece piezas). Se obtienen con `herramientas/capturar_rostros_klaimyr.gd`; usa el visor y no carga una partida. `auditoria.json` registra los siete controles sobre cada uno de los quince nativos. Las capturas y controles complementan la revisión visual; el creador conserva la decisión sobre el acabado.

Es un ajuste de forma del prototipo. Retopología/UV finales y pulido de pesos/dedos mantienen su estado anterior. Sin assets externos, instalaciones, cambios de escenas grandes o publicación remota.

## Verificación

- **105/105 controles nativos**: siete por cada fuente; pesos, colores/materiales, huesos, equipo, ancho/altura, cuerpo y ajuste correcto.
- **13/13 referencias PNG idénticas** a la versión anterior de Git.
- Catálogo **109/109**, Portavoz/armas **50/50**, robusto **27/27** y capitán/misión/guardado/descanso **36/36**, todos en GPU.
- Importación sin ERROR/WARNING; acceso habitual `/comprobar` correcto. Vistas finales de perfil/tres cuartos revisadas, además de las capturas de poses y combate.

Las fuentes y fichas de procedencia reflejan el ajuste nuevo; las animaciones y la partida personal conservan su estado. Los registros están en ../HocicosKlaimyr.

Cierre verificado: 105 controles nativos, catálogo 109/109, Portavoz 50/50, robusto 27/27 y capitán 36/36; movimiento/cámara/agua y encargo Uscita con ocho encuentros/entrega completos en GPU, salida 0. Importación y lanzador correctos, sin errores/advertencias del motor en estas pruebas. Referencias PNG intactas 13/13; partida personal intacta. Capturas/registros en ../HocicosKlaimyr.

## Continuidad con las variantes animadas · 30/11/2026

Las diez copias articuladas posteriores heredan los hocicos ya aprobados de sus fuentes. El actualizador también las incluye para futuras correcciones; el conjunto pasa a 25 nativos y 26 GLB contando catálogos y copias de juego. Este cambio de herramienta no vuelve a modificar los hocicos actuales. Ver **VARIANTES_KLAIMYR_ANIMADAS.md**.
