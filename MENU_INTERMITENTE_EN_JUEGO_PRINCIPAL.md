# Menú actualizado en el juego principal

> Actualización: este bloque ya está en el juego principal. Ver [integración completa y salida desde la posada](INTEGRACION_CUEVA_Y_KHARZUN_PRINCIPAL.md). Las referencias inferiores a trabajo aislado describen el momento de esa revisión.

Integración solicitada por el creador, limitada a la portada. Origen `ab902a0` de la copia aislada; versión principal previa `a6a5373`, conservada en `codex/respaldo-menu-a6a5373` y con copia externa de los archivos reemplazados.

## Cambios visibles

- Corriente suave de 2,4 segundos cada 5 segundos, con reposo entre pasadas. Fondo y oclusión del título comparten las mismas coordenadas.
- Tres respiraderos de burbujas, distribuidos en pantalla, cada 5, 7 y 8 segundos. Cinco burbujas por grupo con ascenso y desvanecimiento; independientes de la máscara de roca.
- Título EMBLEMA reducido de 900 a 700 de ancho base, opacidad `.52` y color atenuado para integrarlo al fondo oscuro. El PNG aprobado no se modifica.
- Perder foco u ocultar el fondo pausa su animación.

Se trasladaron únicamente cuatro archivos de `interfaz/menu`: `ajustes_cueva.gd`, `fondo_cueva.gd`, `titulo_de_cueva.gd` y `titulo_tras_rocas.gdshader`, junto con sus verificaciones ligeras. No se cambiaron la aventura, los escenarios, las clases, las misiones, los datos de guardado o las viñetas. La muestra de Blender, el nuevo acabado de Kharzun y el encuentro de la cueva continúan en la copia aislada.

## Cómo probar

Cerrar una instancia anterior y abrir el acceso habitual **Proyecto Emblema - Jugar**. No hace falta comenzar una partida nueva. Esperar cinco segundos en la portada para la primera corriente y el primer grupo de burbujas; los otros aparecen a los siete y ocho segundos. Los parámetros siguen editables en `interfaz/menu/ajustes_cueva.gd`.

## Verificación

205 controles ligeros en la carpeta principal: 17 de intervalos y título, 82 de portada, 98 de selección/composición/fundidos y 8 de primera visión, más arranque correcto. Sin ventanas, cargas del mundo completo o importaciones globales; perfiles temporales y marcadores finales comprobados. Sin errores o avisos del motor. Las dependencias no modificadas del menú coinciden con la revisión gráfica aprobada de la copia aislada; no se abrió una nueva ejecución gráfica del proyecto principal.

Las partidas originales se cotejaron mediante SHA-256 antes y después y permanecen idénticas. Lanzador y acceso directo sin cambios. El marcador temporal de actualización se retira al cerrar esta integración. Manifiesto, respaldo y registros en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/MenuPrincipalIntegracion/`. Sin créditos ni publicación remota.
