# Estado del frente Godot

Actualizado: 2026-11-19.

Dirección aprobada: continuar en este repositorio Godot, conservar exploración 3D pixelada y adaptar los combates a las reglas previamente acordadas. Portavoz al suroeste y rival al noreste en la vista de combate.

Implementado: primera adaptación Especialista/Uscita con arena 3D separada, motor v2, HUD compacto, cuatro casillas, fichas, preparaciones, Guardia, CDs, PV restantes y regreso al sendero. Exploración y encargos del colega conservados.

Provisional: encuadre del fondo contextual y figura encapuchada existente; magnitudes de arma/fauna y convenciones de prueba de los datos v2. El arte final y la anatomía no se cierran con esta entrega.

Pendiente: trasladar asaltantes, capitán y lagarto con fichas de combate apropiadas; dividir el mapa continuo en etapas aisladas según el diseño; revisar arte/modelo del Portavoz y arena costera con el creador; guardado general solo cuando se autorice ese frente.

Los combates no migrados conservan la versión legacy. El Documento Maestro no está en este repositorio ni se modificó. No se infieren estadísticas de otras especies ni recompensas.

Informe y verificación: COMBATE_V2_GODOT.md. El antecedente Unity sigue intacto en ../ProyectoEmblema. Rama local, sin publicación remota.

## Ajuste visual posterior del 19/11/2026

HUD agrupado en banda inferior y arena con decorado copiado del lugar real. Nombres compartidos con el mapa; suelo, agua, vegetación y construcciones reutilizados sin duplicar colisiones ni NPC. La exploración conserva su geometría y su cámara se restaura al salir. Ver LAYOUT_Y_ENTORNOS.md.

## Estilo animado y sonido integrado

La distribución del HUD se conserva; marcos pixelados y efectos breves configurables en interfaz/piel_salbruma.tres. Se integró claude 8e86a77 con sonidos provisionales del colega (main no tenía novedades). Reglas v2 y exploración conservadas. Informe: HUD_PIXELADO_Y_ACTUALIZACIONES.md. Todo local, sin push.
