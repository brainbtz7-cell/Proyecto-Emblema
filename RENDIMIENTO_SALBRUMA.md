# Lentitud de Salbruma · diagnóstico y ajuste aislado

## Estado operativo

La costa aprobada está en el **principal `8379106`**, respaldo `codex/respaldo-costa-1d5dd16`, con 82 controles y arranque correctos. El acceso «Proyecto Emblema - Jugar» está liberado; proyecto, accesos y partidas conservaron sus SHA-256 al terminar el traslado.

**Ajuste incorporado al principal `7b9f5f6` por autorización del creador.** Respaldo `codex/respaldo-animacion-8379106`; 80 controles y arranque correctos en el principal, partidas y accesos conservados. El diagnóstico posterior de carga se realizó en aislada: ver [carga inicial](CARGA_INICIAL_SALBRUMA.md). No se redujo ni sustituyó la geometría de ningún modelo.

## Causa confirmada

`FiguraHabitante._puede_animarse()` comprobaba visibilidad en el árbol y orientación del cuerpo, pero no distancia a la cámara. Los habitantes de los recintos técnicos separados de Junco, Albor y Riscabruna seguían ejecutando reposo, parpadeo, reinicio de huesos y ajuste de patas estando muy lejos del jugador. La escena de prueba registró 45 figuras de habitantes; la mayoría estaban a más de 120 m.

Se contrastó el mismo escenario cambiando exclusivamente el cálculo de las animaciones, sin quitar NPC, colisiones, modelos o encargos. La comparación sin ventanas dio 46–53 ms de mediana por cuadro frente a 16,7 ms al suspender las animaciones de habitantes. Esa prueba tiene un límite de 60 FPS: no cuantifica el rendimiento gráfico.

Con render real se hizo A/B/A, sin modificar las mallas:

| Condición | Mediana por cuadro | P95 por cuadro | GPU mediana | Primitivas medianas |
|---|---:|---:|---:|---:|
| Sin límite visual, inicio | 67,61 ms | 88,04 ms | 13,80 ms | 6.605.956 |
| Alcance visual de 120 m | 25,49 ms | 34,25 ms | 15,63 ms | 6.519.778 |
| Sin límite visual, restaurado | 53,65 ms | 70,74 ms | 16,26 ms | 6.519.304 |

La comparación con el control restaurado arroja aproximadamente **52 % menos tiempo mediano por cuadro** en esta vista. La geometría dibujada es prácticamente la misma; la pequeña variación corresponde a la escena dinámica. El coste de física permaneció alrededor de 4 ms y el de GPU alrededor de 14–16 ms. La mejora confirmada procede del cálculo visual de CPU. No es una garantía de FPS en todas las regiones.

## Ajuste preparado

- `personajes/figura_habitante.gd`: alcance máximo de animación editable, 120 m por defecto. Cero recupera el comportamiento sin límite para comparar. Se inicializa al menos una pose; los posados manuales con delta cero siempre funcionan.
- Fuera de alcance se conserva la última pose válida; no se reinicia a pose T. No se oculta, elimina ni simplifica el NPC.
- La cámara activa decide el alcance. Al acercarse, la figura retoma inmediatamente sus gestos o marcha usando el movimiento actual.
- `personajes/figura_humanoide_meshy.gd`: usa el mismo criterio para clips recibidos, incluidos Bardo y Veterano. El laúd conserva su montaje.
- Física, seguimiento, interacciones, diálogos, misiones y guardado permanecen activos. No se cambió el protagonista ni las animaciones de fauna.

Los 25 archivos del paquete costero —incluidos los cinco modelos nativos usados, texturas y perfiles— se comprobaron por SHA-256 tanto en principal como en aislada. Siguen idénticos al paquete aprobado. Los únicos cambios de producción para rendimiento son los dos scripts anteriores.

## Validación y límites

- **80 controles** sobre diez figuras: ocho habitantes aprobados, Bardo y Veterano. Se comprueban animación cercana, última pose a distancia, física activa, posado manual, comparación sin límite y reanudación con huesos finitos.
- **107 controles** de regresión de Albor: servicios, viviendas, accesos, ribera, cierres y migración/guardado. Correctos después del ajuste.
- Comparación gráfica A/B/A y contraste sin ventanas terminados sin errores del motor. Perfiles temporales, sin usar la partida habitual.
- El primer ensayo del comprobador de diagnóstico tuvo una dependencia de carga de clase previa a los autoloads; se descartó y corrigió consultando el grupo de criaturas en tiempo de ejecución. Sus datos no se usan como resultado final.
- El comprobador antiguo `prueba_habitantes_animados.gd` no pudo registrar la piel para hornear la malla en el backend sin ventanas; sus resultados no se aceptaron. Se utilizó la comprobación de poses de diez figuras y la regresión de mundo, sin cambiar ese comprobador ni los modelos.
- Las llamadas manuales de microperfilado con delta cero fuerzan una pose incluso a distancia. Su suma no representa el coste habitual por cuadro; la conclusión utiliza las mediciones A/B/A.

La preparación inicial del mundo tomó unos 52 s en esa ejecución. No se atribuye ese tiempo al mismo problema sin medir por separado lectura de recursos, construcción y preparación de rigs. También queda margen para revisar el apoyo de fauna y otros costes de actualización: el ajuste no pretende resolver todos los picos de carga.

## Reproducir

- `herramientas/diagnostico_cuadros_salbruma.gd`, perfil temporal, `--salida=... --id=alcance`: A/B/A de alcance 0/120/0. La modalidad gráfica requiere autorización vigente. `--id=vecinos` permite el contraste sin ventanas.
- `herramientas/prueba_animacion_distante.gd`: marcador `ANIMACION_DISTANTE_FINAL`, 80 controles.
- `herramientas/prueba_ribera_albor.gd`: marcador `REDISTRIBUCION_ALBOR_FINAL`, 107 controles.
- `arte_fuente/rendimiento_salbruma/resumen.json`: datos resumidos.
- Registros completos en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/RendimientoSalbruma`.

Sin publicación remota. El principal conserva la costa y la optimización de animaciones aprobadas. La revisión de carga inicial y sus prioridades están en CARGA_INICIAL_SALBRUMA.md.
