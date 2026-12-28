# Vegetación y siembra de la costa de Salbruma

Incorporado al juego principal desde la revisión aislada 1f3e450. Respaldo previo codex/respaldo-vegetacion-7b9f5f6.

## Comparación de la carga

Se midió el mismo ingreso directo a Salbruma, sin ventana y con perfiles temporales. La primera comparación conserva el aspecto original; la tercera fila corresponde al diseño costero que el creador pidió después.

| Escenario | Carga completa | Resultado de la siembra |
| --- | ---: | --- |
| Césped anterior, generado en cada ingreso | 25,88–27,26 s | 161.821 matas |
| Césped anterior, precalculado | 17,34–19,28 s | Las mismas matrices, tonos, posiciones y alcances |
| Vegetación y rocas nuevas, siembra precalculada | 20.10 s | 2021 grupos de matas de los dos modelos recibidos |

La última prueba dedicó 56 ms a leer la siembra y crear sus lotes. El recurso precalculado funciona desde el primer ingreso. Si cambian el terreno, los caminos o las exclusiones, el juego recupera el generador y guarda la nueva distribución en el perfil local. Las cifras no incluyen el primer cuadro gráfico ni la compilación de materiales en GPU.

## Escenario y colisiones

Se sustituyeron el césped anterior, las rocas decorativas y la arboleda costera del continente, Junco y Albor. El nuevo césped usa una siembra más espaciada, con menos cobertura al este, que mantiene libres caminos y dunas. Los dos modelos de palmera están anclados en la base del tronco. Mantienen los manchones y claros de la arboleda anterior. Los árboles decorativos en las vistas lejanas no tienen cuerpos físicos. Se conservaron los bloqueos de salto, así como los elementos de la Gruta y los escenarios de montaña.

Se verificaron los conteos originales de las palmeras (106.994 y 98.012 triángulos) y los dos céspedes (88.808 y 89.698 por modelo). Las rocas recibidas comparten sus recursos. El límite de dibujo permite conservar sus mallas completas sin dibujar las piezas lejanas.

La prueba física detectó 221 troncos sólidos. Comprobó 61 personajes y el espacio alrededor de 147 puestos y accesos sin superposiciones con los troncos. También se verificaron lectura, escritura y rechazo de datos vencidos o truncados del caché local. Pasaron 30 controles del cierre interior de Junco, 56 del trazado de Albor y 82 de puentes, senderos y dunas.

Registros y comparaciones en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/CacheCespedSalbruma`.
