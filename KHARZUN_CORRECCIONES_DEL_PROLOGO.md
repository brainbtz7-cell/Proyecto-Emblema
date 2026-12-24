# Kharzun · correcciones del prólogo

> Actualización: la revisión visual posterior ya fue autorizada y completada. Ver [resultados V5, capturas y arreglo de arranque](KHARZUN_REVISION_PROLOGO_V5.md). El apartado de revisión pendiente al final conserva el estado previo.

Revisión preparada exclusivamente en `codex/ajustes-companeros-20261217`, sobre `ab5c574`. La carpeta habitual, su partida y su lanzador siguen en `a0edef3`. Sin cambios en `project.godot`, escenas grandes, recursos de terceros, créditos o publicación en GitHub.

## Comportamiento incorporado

- **Forja:** hoja de puerta, marco, dintel, refuerzos, tirador y rótulo «Salida · E» desde dentro. Pared frontal separada alrededor del vano. Conserva el viaje E/fundido y su destino exterior.
- **Minimapa:** reutiliza la brújula existente, sin segunda cámara. Calles del plano aprobado, huellas de edificios y anillo del coliseo; marcador dorado con nombre y distancia del objetivo. Dentro de habitación/forja usa escala local y señala la salida o el forjador. El destino deriva del mismo estado que el texto de misión; la cueva todavía no construida no recibe un acceso ficticio. El proveedor local se libera al salir de Kharzun; Salbruma conserva su mapa anterior.
- **Niveles:** las ocho variantes jugables y los tres rivales de práctica arrancan N1 en este prólogo. Los guardados anteriores de la muestra ajustan nivel y progreso a 1 sin borrar hitos, clase o equipo; su vida se limita al máximo correspondiente. No modifica niveles de partidas de Salbruma ni inventa EXP en la práctica.
- **Domador:** Marca de Rastreo no ocupa un botón activo ni puede ejecutarse desde el motor en N1. Se habilita desde el nivel editable `nivel_insignia=2` del kit. Los desbloqueos por cacería siguen intactos.
- **Duelo:** las interacciones de los aspirantes siguen fuera. Las copias del motor de combate aparecen alrededor de `(64, 0.05, 18)`, dentro del coliseo, con su decorado. No mueve ni duplica estados de los actores de exploración; otras peleas conservan su centro anterior.
- **Veterano:** oculto hasta ganar el segundo duelo. Aparece mirando la puerta oeste; todavía requiere volver al forjador para iniciar su prueba, conservando ese orden aprobado.
- **Gradas:** seis escalones anulares continuos en una malla, con colisión y pasillo oeste abierto. Seis espectadores estáticos reutilizan el robusto aprobado, con leves variaciones de escala. El graderío hueco queda exceptuado de ocultación por su caja envolvente: su centro vacío no tapa a los combatientes.
- **Agua:** superficie ondulada a 18 m, visible por debajo y sin colisión, por encima de las cubiertas. La cámara local permite mirar hasta 40° hacia arriba, conservando su posición inicial. La cámara habitual mantiene sus límites. Superficie y peces se ocultan en los interiores, manteniendo la forja seca.
- **Peces:** veinte piezas pequeñas originales agrupadas en un MultiMesh, con cinco recorridos suaves; sin física, audio, encuentros, premios o guardado.
- **Nado:** solo el modelo de Kharzun activa el perfil horizontal de 72°. Brazos con barrido y piernas alternadas. La compensación de mirada se reparte entre espalda alta, cuello y cabeza (20/50/30), sin alargar huesos o descolocar sus posiciones. Se mezcla con la inclinación al entrar y salir. Caminar, correr, salto, nado de superficie de Salbruma y Whiskerwolf conservan sus rutas anteriores.

## Configuración y archivos principales

| Área | Archivos |
| --- | --- |
| Progreso y mundo | `mundo/kharzun/kharzun.gd`, `estado_bloque.gd`, `jugador_de_kharzun.gd`, `puesto_kharzun.gd`, tres fichas de rivales |
| Guía | `mundo/kharzun/guia_del_origen.gd`, `interfaz/brujula_de_exploracion.gd` |
| Combate | `interfaz/arena_de_combate.gd`, `entorno_de_combate.gd` |
| Nivel de Rastreo | `nucleo/combate/kit_domador.gd`, `combate_domador.gd`, `nucleo/estilo_del_explorador.gd` |
| Geometría y agua | `construccion_kharzun.gd`, `graderio.gd`, `ambiente_sumergido.gd`, `peces_de_ambiente.gd`, `superficie_vista_desde_abajo.gdshader`, `ajustes_kharzun.gd` |
| Nado | `jugador/nado_horizontal.gd`, `figura_portavoz_meshy.gd` |

Altura de superficie y límite de mirada se editan desde `ajustes_kharzun.tres`; inclinación, ritmo y reparto del cuello desde el perfil `nado_horizontal.gd`. Cantidad de niveles del graderío es parámetro de construcción, y posiciones/escala de figurantes y recorridos de peces permanecen separadas de la progresión. No se consolidan como canon esos adornos.

## Validación realizada

Todas las ejecuciones usan `verificar_revision.ps1`, `--headless` y perfiles temporales. No se abrió juego, editor, debugger, capturador ni render fuera de pantalla. No se cargó la capital completa ni las mallas/texturas pesadas del protagonista para estos controles.

| Comprobador | Controles | Resultado |
| --- | ---: | --- |
| `prueba_ajustes_prologo.gd` | 30 | N1 en ocho variantes, adaptación de datos, Rastreo N1/N2, destinos, puerta, movimiento de peces, gradas y hueco de acceso comprobados con rayos físicos |
| `prueba_nado_kharzun.gd` | 18 | 35 huesos del modelo aprobado reconstruidos desde su cabecera GLB, sin cargar geometría: mirada horizontal en cinco fases, cuello menor a 40°, rotaciones finitas, escala/posición sin deformación, piernas activas y vuelta a vertical |
| `prueba_encuadre_y_guia_kharzun.gd` | 12 | Escena acotada: aparición/orientación del veterano, rechazo de Rastreo N1, arena desplazada al coliseo con graderío visible en sus nodos, exploración intacta y centro original de otros combates |
| `prueba_encuentro_antico.gd` | 31 | Diálogo, hitos, guardado real, recarga y recuperación ante fallo conservados |
| `prueba_progreso_kharzun.gd` | 18 | Orden y recuperación del arco conservados |
| Arranque ligero | — | Sin errores de scripts ni avisos nuevos |

Total: **109 controles**, todos con marcador final y cero fallos. Registros `ajustes_prologo_*.log` en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/Kharzun`. Se admite únicamente el mensaje conocido del almacén de certificados raíz de Windows, conforme al verificador del proyecto.

El backend sin pantalla no devuelve transformaciones útiles del MultiMesh: el control de peces verifica la misma función de transformación usada para enviar cada instancia al motor. No equivale a observación del render.

## Revisión visual pendiente

Hace falta permiso del creador antes de abrir una ejecución 3D y cargar el mundo completo. Comprobar en esa revisión:

1. Salida visible y accesible de forja, flecha/objetivo de brújula en habitación, calle, forja y coliseo.
2. Reposo → nado → caminar en varios ángulos; mirada, cuello, hombros, codos y apoyo. La validación matemática de reposos no certifica todavía la mezcla visual con los clips y la armadura.
3. Duelo de cada aspirante dentro del coliseo; derrota/reintento y victoria/retorno en la posición original.
4. Veterano ausente antes de dos victorias y orientado al acceso después; continuidad de forja y segunda visión.
5. Apariencia del graderío, espectadores, superficie desde abajo y peces, sin intersecciones con fachadas o cámara; compilación gráfica del shader y rendimiento real.

Para la prueba autorizada: cerrar la ejecución aislada anterior y usar `Probar_Kharzun_Aislado.cmd`. No usar el acceso habitual para este bloque. No trasladar esta revisión al juego principal antes de completar la comprobación visual.
