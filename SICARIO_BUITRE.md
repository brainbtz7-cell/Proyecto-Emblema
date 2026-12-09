# Sicario de Albor · Apariencia propia

09/12/2026. Pedido directo: cara de buitre y mirada amenazante, dentro del estilo de los habitantes de Junco y Albor. Diseño original a partir de esa descripción; no se presenta como una reconstrucción de una lámina aprobada que no fue suministrada para este personaje.

## Diseño e integración

Se conserva el cuerpo costero del civil gris, con sus proporciones, prendas, manos y patas articuladas. La cabeza anterior y su garganta de gaviota se sustituyen por cráneo y cuello desnudos de tonos pardos, pico corto y profundo con gancho descendente, cuencas oscuras, ojos ámbar estrechos, arcos óseos inclinados y un collar de plumas claras. El volumen orbital nace del cráneo para evitar ojos simplemente pegados sobre una esfera.

Túnica gris azulada y plumaje pardo, con el mismo acabado mate de los vecinos. La daga corresponde al arma que ya figuraba en su ficha: mango dentro de la mano, dedos cerrados y hoja vinculada al hueso de la mano derecha. No se cambia la ficha, patrón de combate, experiencia, diálogos, misión, ubicación o persistencia del rival.

El sicario real usa `figura_del_sicario`, exportada en `IntrigaAlbor`, que apunta a `personajes/modelos/sicario/sicario_buitre.tscn`. La figura comparte el contrato `FiguraHabitante`: respiración, mirada, marcha y parpadeo; la arena duplica este mismo modelo. Sigue apareciendo después de examinar al testigo en el Cayo y su derrota sigue siendo única. Las partidas no se reinician para volver a mostrar un enemigo ya vencido.

## Cómo probarlo en la aventura

Abrir `Jugar_Proyecto_Emblema.cmd`, en la carpeta Emblema, y elegir **Continuar**. El menú habitual carga `mundo/salbruma/salbruma.tscn`, donde está integrado el modelo nuevo. Se conserva el requisito de examinar al testigo del Cayo y la derrota única del sicario; no hace falta empezar de nuevo.

Para verlo directamente, abrir `Probar_Sicario_Buitre.cmd`, también en Emblema. Inicia esa misma aventura junto al sicario, con los encargos previos preparados y el cuerpo ya examinado. **E** inicia el encuentro normal. Usa `Codex/EnsayoSicario/perfil` como perfil aparte, progreso temporal y guardado automático desactivado. No reemplaza la partida habitual. Puede recorrerse el resto del mundo; este acceso no es una escena de combate aislada.

El lanzador del repositorio admite `/comprobar`: importa y arranca en segundo plano, comprueba el modelo real, suelo e interacción, siete Krabchio, Albor, Riscabruna, demora de fauna y patrullas del Bastión. La comprobación y el lanzador principal pasaron sin errores, sin abrir editor o debugger visibles. Los registros quedan en `Codex/EnsayoSicario` y `Codex/RegistrosLanzador`, respectivamente.

## Fuente y edición

- Fuente editable: `arte_fuente/sicario_buitre/Sicario_Buitre.blend`.
- Generador: `herramientas/blender/construir_sicario_buitre.py`.
- Modelo de juego: `personajes/modelos/sicario/sicario_buitre.glb` y su escena contenedora.
- `procedencia.json` registra el cuerpo reutilizado, su huella, la geometría nueva y la paleta. La imagen que conserva el Blender se identifica como referencia del cuerpo civil, no como aprobación del diseño del sicario.

El script abre una copia del civil articulado, retira las piezas de su cabeza, conserva el cuerpo/esqueleto y construye las partes nuevas. No sobrescribe la fuente civil ni regenera el resto del pueblo. La paleta, ancho craneal, longitud del pico, cejas y sus perfiles están separados de las reglas de combate y pueden revisarse. 21 huesos, 21 mallas y 9.379 vértices; cero vértices sin peso. Sin texturas nuevas, paquetes o assets externos. La aprobación artística final corresponde al creador.

## Revisión

Las capturas del modelo se generan con `herramientas/captura_sicario_buitre.gd`: cuerpo entero, rostro, perfil, espalda y comparación con el civil original. Son renders del GLB real en Godot, no ilustraciones. `herramientas/prueba_sicario_buitre.gd` verifica la figura en la misión y el combate actual; con una carpeta de salida también captura el Cayo y la arena. Todo se ejecuta con perfil y partida temporales, fuera del escritorio y sin debugger/editor visible.

15 comprobaciones específicas sin fallos: figura y huesos, poses finitas, marcha, parpadeo, daga articulada, ausencia de colisiones añadidas, ficha de 16 PV/daga intacta, identidad única, misma figura en la arena actual, victoria/retirada del mundo, avance único y guardado/continuación sin reaparición.

La investigación completa de Albor también pasó: testigo, sicario y nota, testimonios, líder, Profeta, La Voz y siguiente encargo. Regresiones de movimiento/cámara/agua y encargo base completadas, con `ENCARGO_V2_FINAL: true`. Importación final y renders del modelo sin errores de Godot; las herramientas de prueba que avisan de cuatro ObjectDB al cerrar conservan QA-03. No se presenta ese aviso como corregido por este modelo.

Capturas revisadas:

- [Cuerpo completo](arte_diseno/sicario_buitre/01_Sicario_buitre_completo.png).
- [Rostro de tres cuartos](arte_diseno/sicario_buitre/02_Rostro_tres_cuartos.png).
- [Perfil del pico](arte_diseno/sicario_buitre/03_Perfil_del_pico.png).
- [Espalda y collar](arte_diseno/sicario_buitre/04_Espalda_y_collar.png).
- [Comparación de estilo con el civil](arte_diseno/sicario_buitre/05_Estilo_costero_comparado.png).
- [Encuentro en el Cayo](arte_diseno/sicario_buitre/06_Sicario_en_el_Cayo.png).
- [Arena de combate real](arte_diseno/sicario_buitre/07_Sicario_en_combate.png).

Fuente, registros y capturas de trabajo en `Codex/SicarioBuitre`. La aventura se abre con el lanzador habitual y conserva el progreso de la partida; no se altera una misión completada para exhibir el personaje nuevo.
