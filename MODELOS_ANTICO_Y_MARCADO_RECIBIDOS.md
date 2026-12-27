# Antico y El Marcado recibidos

**Estado vigente: incorporado al juego principal y verificado.** [Guía de integración](INTEGRACION_SEGUNDA_VISION_Y_MODELOS.md). Los estados aislados de las secciones siguientes describen la preparación y revisión previas.

Preparados y comprobados en la copia aislada para su incorporación autorizada al juego principal. Fuentes originales: `Pendientes/Antico.zip` y `Pendientes/El Marcado.zip`, intactas; inventario SHA-256 en `arte_fuente/antico_marcado_recibidos/fuentes.json`.

## Adaptación

- Antico: 166.405 → 59.991 triángulos, altura de reposo 2 m, 56 huesos; Reposo, Caminar y Correr.
- El Marcado: 165.249 → 59.885 triángulos, altura de reposo 2,2 m, 56 huesos; Reposo, Caminar, Correr, Ataque, Giro, Guardia, Conjurar y PasoCombate. Se limpiaron seis caras duplicadas tras la reducción.
- Clips originales de 60 FPS remuestreados a 30 FPS conservando duración. Corrección de apoyo, marcha en sitio y reposición al terminar el ataque. Ocho influencias de huesos conservadas, sin pérdida de peso de vértices. Texturas originales 4K conservadas, con mipmaps y compresión de GPU; escenas nativas autocontenidas, sin importación global.
- Las escenas se conectan mediante los recursos de Antico y la cueva. Conversaciones, misiones, niveles, EXP, duración narrativa y salvación siguen usando los controladores existentes. El Marcado sigue presentado como «Desconocido».
- El Marcado conserva los ojos y la quemadura del pecho incluidos en el modelo recibido. No se duplica la antigua marca provisional del cuello. La figura incorpora una aproximación texturizada de la marca: no se afirma que reproduzca exactamente el glifo vectorial Aliento. El Portavoz no se modifica.

## Verificación y alcance

50 controles de modelos y clips, 19 gráficos de reposo/marcha/carrera/ataque y 18 del encuentro real: Antico, tres rondas contra El Marcado, salvación y despertar con el Veterano. Todos correctos. Regresiones posteriores: 31 de Antico, 31 de salvación y 67 de segunda visión, correctas. La revisión gráfica usa un checkpoint explícito y dados controlados; no es un recorrido completo del prólogo desde cero. Ventanas cerradas normalmente, sin errores ni avisos del motor.

[Galería de capturas reales](C:/Users/Emi/Desktop/Emblema/Codex/Entregas/Antico_y_El_Marcado_Integrados/index.html). Registros en `arte_fuente/antico_marcado_recibidos/`. Preparación reproducible: Blender `herramientas/blender/preparar_antico_marcado_recibidos.py --base=<carpeta de fuentes> --id=antico|marcado`, luego conversor `herramientas/preparar_personajes_kharzun.gd`.

## Qué es provisional

Las cifras de optimización y alturas son ajustables. No se generaron habilidades por los clips adicionales ni animación de muerte que no estuviera en los archivos. Veterano y demás habitantes conservan sus modelos actuales; sus diseños aprobados y nuevas perspectivas siguen disponibles para entregas posteriores. Sin créditos Meshy ni publicación remota.
