# Prólogo ampliado · revisión visual autorizada

La revisión está completada en la **copia aislada**. Se abrió el juego por autorización expresa de este turno, usando perfiles nuevos y distintos tanto del principal como del perfil jugable aislado. Las ventanas quedaron cerradas. El principal continúa limpio en `d677ed4`; no se integró ni publicó este bloque.

[Galería de 13 capturas originales](arte_fuente/revision_prologo_ampliado/index.html) · [Alternativas de marca y contexto](arte_diseno/kharzun/marcas_v2/LEEME.md).

## Qué se comprobó en el juego real

- Habitación, presentación del Veterano y salida hacia Kharzun.
- Motivación, recorrido del Veterano, espera y llegada junto a la forja con el jugador cerca.
- Solicitud del forjador, ayuda del trabajador y revisión del equipo en el banco.
- Dos aspirantes y Veterano en el coliseo, con las figuras reales, animaciones y retorno de combate; reconocimiento y pausa posterior. El Domador conserva N1 y suma 80 EXP antes de partir.
- Advertencia por E en la cueva, cancelación y aceptación del viaje; cinco viñetas con intervención entre paneles, entramado al final y llegada al vestíbulo con apoyo físico.
- Diálogo del Desconocido, tres rondas, salvación y aviso del Veterano en la posada; denuncia, huida y llegada a Salbruma real en nivel 2.
- Rescate del Whiskerwolf, combate, acercamiento, incorporación única, marcha y reposo. La cacería del Uscita conserva el desbloqueo del ataque coordinado. El guardado confirma el reclutamiento y la fase del evento.

El pase visual se hizo con **Explorador · Domador**. Las otras variantes se verifican por datos en los controles ligeros, no mediante otra pasada gráfica de todas sus animaciones.

## Correcciones realizadas a partir de las capturas

1. **Fachada de la forja:** podía cubrir completamente la imagen aunque el personaje estuviera dentro del frustum. La recuperación de espacio de cámara ahora se aplica también en el exterior de Kharzun cuando una pared acorta demasiado el brazo. Se contrastó el resultado renderizado, no solo coordenadas. Umbral editable `espacio_minimo_camara_exterior`; zoom cercano conserva un umbral proporcional. No se ocultan fachadas.
2. **Conversaciones:** protagonista e interlocutor se miran durante las nuevas interacciones. Los rótulos de los puestos son más contenidos y se ocultan durante diálogo/secuencia, conservando la despedida del Veterano.
3. **Banco de preparación:** el mango del látigo se acompaña de cuerda recogida como detalle estático. Es mobiliario provisional; no modifica el arma equipada, el agarre o su simulación.
4. **Viaje:** focos reajustados para mostrar la cabeza en vez de recortar el torso sin rostro. Cartelas superiores en los dos planos de la cueva; la última se coloca a un costado del protagonista. Altura y tamaño máximo de fuente evitan que se corte la frase en ventana 4:3. Se preservan atlas, disposición y textos aprobados.
5. **Rescate:** emplazamiento cercano al camino desplazado para separar el evento de los troncos. No se elimina fauna normal; puede cruzar cerca del encuentro.
6. **Acercamiento al Whiskerwolf:** encuadre lateral y mirada hacia el animal para que el protagonista no lo tape. Se amplía temporalmente la ventana visual del follaje y se restaura al terminar, junto con la órbita previa si el jugador no la cambió. Caminar, nado y animaciones importadas no se modifican.

El agua parda y el recorrido de Kharzun/cueva se conservan. Las marcas y el título no se alteran.

## Comprobaciones y evidencia

| Pase | Controles | Alcance |
|---|---:|---|
| Recorrido gráfico completo V3 | 97 | ciudad, actividades, combates, viaje, salvación, cierre y rescate reales |
| Lectura final del viaje | 15 | cartelas completas y marco en 1280×720, 1024×768 y 1920×1080; recortes finales |
| Rescate final | 19 | emplazamiento despejado, cámara sin actor/árbol obstruyendo al animal, incorporación y seguimiento |
| Regresión sin ventanas | 138 | 71 de ampliación, 36 de cierre y 31 de salvación; guardado, reintentos y recarga |

Arranque final correcto. Registros sin errores de scripts, del motor, Vulkan o limpieza de recursos; solo se permite el aviso conocido del almacén de certificados de Windows cuando aparece. [Marcadores y huellas](arte_fuente/revision_prologo_ampliado/verificacion.json). Los controles gráficos incluyen la escritura correcta de las capturas; no representan 131 simulaciones de combate.

Las primeras pasadas no se consideran aprobación: mostraron una cámara tapada y encuadres inadecuados. El reloj del comprobador también se ajustó para que pudiera terminar de observar el entramado si la ventana perdía el foco; el lector jugable sigue pausando al perderlo. El caso de la fachada se volvió a verificar mediante captura porque una posición calculada válida no garantizaba imagen visible. Después de V3 se revisaron de forma enfocada la última cartela y el encuadre del rescate.

## Límites del recorrido de revisión

No es un registro cronometrado de una partida manual completa. Se usaron controles de movimiento en los tramos observados y posicionamientos explícitos entre sectores para agilizar la revisión. Las interacciones de los NPC disparan su señal real; las puertas y la advertencia se probaron por la acción de interactuar. Los dados se fijaron a 12 en d20 y la mitad superior en daño para poder inspeccionar animaciones/continuidad; este pase no mide dificultad.

El menú y la primera visión no cambiaron en este bloque. El punto inicial preparado fue la habitación tras esa visión. La segunda visión y Antico conservaron su guion; se preparó explícitamente su final para revisar el viaje. El rescate final vuelve a preparar un Domador N2 sin compañero para comprobar solo ese evento. Todos esos datos son de perfiles temporales.

Los figurantes y el mobiliario siguen siendo provisionales. Las alternativas Umbral, Vínculo y Aliento son propuestas sin aplicar; el encaje en el título se revisará después de elegir una.
