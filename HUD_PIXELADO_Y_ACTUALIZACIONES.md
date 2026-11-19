# HUD pixelado y actualización del repositorio

2026-11-19. Se ajusta el estilo del HUD del duelo Especialista/Uscita, conservando su distribución y el fondo 3D contextual. Las demás especies siguen usando el combate legacy hasta disponer de sus fichas.

## Presentación

Marcos escalonados, sombras duras, verdes costeros, pergamino y arcilla. Entrada breve por pasos, respuesta al foco/cursor/pulsación, señal de preparación y resultado, y barras de PV interpoladas a valores enteros. El texto de PV refleja inmediatamente el valor del motor. Las animaciones no resuelven acciones ni bloquean turnos.

Editar `interfaz/piel_salbruma.tres` en el Inspector para cambiar colores, tamaño del píxel, duración de entrada, respuesta, cambio de PV y número de pasos. `animaciones` permite desactivarlas. `CombateDePrueba.piel` admite otro recurso para futuros lugares. El estilo es provisional y no fija arte final.

## Actualizaciones integradas

Se consultaron main y claude. Main permanecía en d95e8a5; claude avanzó a 8e86a77. Se integró esa rama mediante el commit local 117de16, sin conflictos: ambiente de olas/viento, pasos según superficie, salto, doble salto, aterrizaje y señal de ficha anómala. Incluye el generador y los WAV provisionales del colega. Se conservaron el motor v2, la arena contextual y los cambios locales. No se publicó nada en GitHub.

## Verificación

- Importación headless sin ERROR ni WARNING.
- Motor: 32 comprobaciones, cero fallos.
- Arena v2: cero fallos; retorno y conservación de PV.
- HUD: ocho comprobaciones, cero fallos; distribución estable, animación independiente de PV/turnos, casilla vacía, preparación, doble clic, convergencia de barra y animación desactivable.
- Encargo: siete victorias y entrega correctas, sin doble conteo.
- Movimiento: caminar, salto simple/doble, cámara, escalones y reaparición al entrar al agua.
- Sonido: dos bucles ambientales y reproducción de pasos/salto comprobados mediante el modo sonido; no se evaluó subjetivamente la mezcla de audio.
- Capturas Vulkan Forward+ en Radeon RX 580. Previsualización animada en ../CuadrosHudAnimado/HUD_animado.gif; capturas de arena en ../CapturasHudAnimado.

Archivos propios: interfaz/combate_de_prueba.gd, interfaz/estilo_pixelado.gd, interfaz/piel_de_combate.gd, interfaz/animador_de_hud.gd, interfaz/piel_salbruma.tres, sus UID, herramientas/prueba_hud_pixelado.gd y documentación. Los archivos de sonido/jugador/fauna y captura.gd provienen del merge indicado. No se modificaron project.godot, escenas grandes, geometría, cámaras de exploración ni reglas de combate.
