# Tipografía de la interfaz · 14/12/2026

## Dirección vigente

Cormorant Garamond existente en el proyecto para portada, menú, pausa, inventario, diario, HUD y combate. El título no forma parte de las opciones: ahora aparece grande y tenue dentro de la composición de fondo, parcialmente oculto por la máscara natural de roca. Las opciones conservan posición baja, solo palabras y respuesta cromática al foco/cursor. Ilustración aprobada intacta; título como capa de texto independiente y editable. Detalle en MENU_CUEVA_LA_VOZ.md.

Los paneles del HUD/combate se conservan. El cambio no modifica reglas, probabilidades, daño, turnos, efectos, experiencia, guardado o condiciones de las habilidades.

## Ajustes reutilizables

- `interfaz/menu/tipografia_menu.tres`: menú inicial, título oculto, opciones 22 y composición sin recuadros. `eje_opciones` en el menú controla su altura.
- `interfaz/menu/tipografia_partida.tres`: pausa, diario e inventario; paneles de lectura y mínimos de 20 en textos del inventario.
- `interfaz/menu/tipografia_hud.tres`: cuerpo/opciones 20, secundario 18, trazo reforzado 0,25 y paneles conservados. Compartido con `piel_salbruma.tres` para el combate. Todas estas cifras y la fuente son editables.
- `tipografia_menu.gd` crea copias locales del tema, variantes de lectura/negrita y asegura tamaños mínimos. Los controles de texto usan filtrado lineal sin cambiar los marcos pixelados.

HUD adaptado: vida, EXP, seguimiento de encargos, avisos/notificaciones, atajos, nombre del lugar, acompañantes, sigilo, brújula y nombres sobre personajes. Vida a 22, secundarios a 18 o más. EXP puede envolver sus textos; el cartel de lugar baja cuando la EXP necesita más altura. El panel de vida mantiene su margen inferior. El mapa grande, diálogos, comercio y tablón conservan sus temas actuales.

Combate: botones principales 20, habilidades/estados 18 como mínimo, PV propios 22 y PV rival 18. Habilidades con ancho mínimo 180 y ajuste de línea, conservando nombres y avisos completos. La franja inferior y el resumen se recolocan según el mínimo del grupo de acciones para no desbordar hacia abajo. El botón de inspección tiene espacio propio junto al nombre/PV rival. Ficha enriquecida y adaptación de combate anterior heredan la familia. No hay abreviación de habilidades ni cambio de lógica.

## Verificación

82 controles de menú y 6 del presentador de cierre aprobados sin fallos, errores o advertencias finales. Medición adicional a 1280 × 720 sobre las ocho variantes, sin cargar escenario o modelos: acciones dentro de pantalla, cuatro nombres/avisos largos completos, tamaño de PV, fuentes efectivas y separación entre EXP/lugar. La franja medida ocupa 188 px de alto; las acciones terminan en Y 702. El crecimiento depende del texto y los ajustes.

Registros en `Codex/TipografiaHudCombate20261214`: `prueba_menu.log`, `prueba_cierre.log` y `mediciones.log`. Perfil temporal y audio Dummy; sin ventanas, debugger, capturas, aventura, importaciones o pruebas pesadas. Los controles verifican comportamiento y geometría de texto, no sustituyen la valoración visual del creador.
