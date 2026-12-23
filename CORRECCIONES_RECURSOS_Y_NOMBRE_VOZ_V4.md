# Correcciones de recursos y nombre de la presencia · V4

> Decisión posterior del creador: [«Voz en la cueva» desde el primer llamado, bordes y nueva entrada](VINETAS_BORDES_Y_ENTRADA.md). Sustituye los dos «...» descritos abajo; revelación por el Bardo y persistencia conservadas.

> Seguimiento: el creador autorizó la reparación de Overwolf, pero está lejos de la PC. Falta la confirmación local de administrador; el intento terminó sin modificar las dos entradas. Ver [continuidad y punto de reanudación](KHARZUN_REVISION_DE_CONTINUIDAD.md).

Trabajo sobre `761efcc`, exclusivamente en `codex/ajustes-companeros-20261217`. La revisión gráfica estaba autorizada. Versión habitual `a0edef3`, partida real y lanzador habitual conservados. Sin unión de ramas, publicación remota, imágenes nuevas ni créditos.

## Resultado narrativo

La presencia no se presenta como La Voz. En la primera página, los tres llamados (viñetas 1, 3 y 5) llevan **«...» / «...» / «Voz en la cueva»**. Las respuestas del protagonista siguen negras y personalizadas. Despertar y visión posterior conservan «Voz en la cueva». Se mantienen encuadre, aumento de luz, lectura manual, once viñetas y habitación.

El Bardo explica el nombre **al aceptar su compañía**, después de su presentación existente. La explicación es un texto editable en `personajes/encuentro_bardo.gd`; no cambia los hitos de sus apariciones. Rechazarlo no revela el nombre. Tras leer su explicación, diálogos y diario pueden mostrar «La Voz».

`nucleo/conocimiento_de_la_voz.gd` centraliza la presentación del nombre sin cambiar la identidad interna, el carácter privado de sus intervenciones o sus identificadores de misión. La revelación persiste en el guardado. Una nueva partida la reinicia; una escritura fallida restaura el estado anterior. Las partidas anteriores con el Bardo ya unido conservan ese conocimiento. No cambia la versión del archivo de partida.

## Recursos retenidos al cerrar: corregido

La reproducción mínima cargaba Kharzun como recurso, sin construir el mundo, y dejaba **11 instancias retenidas** con la precarga interna anterior. Un trabajador único con carga normal y cierre explícito terminó limpio. El mismo caso mínimo y el recorrido gráfico completo ahora cierran sin ese aviso.

`interfaz/menu/preparacion_de_escena.gd` conserva la carga en segundo plano mediante un único `Thread`, espera su finalización al recoger o descartar la solicitud y evita una referencia circular usando una función estática. La escena se instancia en el hilo principal. Se evita además abrir una precarga de Salbruma al mostrar el menú cuando el destino todavía puede ser Kharzun. El mensaje de espera deja de inventar un porcentaje intermedio.

Referencia técnica: [Godot, uso de hilos](https://docs.godotengine.org/en/stable/tutorials/performance/thread_safe_apis.html). La causa se aisló con pruebas locales; no se da por corregido el motor Godot.

## Vulkan: causa externa localizada, reparación pendiente

La ejecución normal completó **44 comprobaciones gráficas y cerró con salida de errores vacía**, manteniendo Forward+/Vulkan en Radeon RX 580. Sin embargo, al activar el diagnóstico detallado siguen apareciendo referencias a estos archivos ausentes:

- `D:\overwolf\0.282.0.9\ow-vulkan-overlay64.json`
- `D:\overwolf\0.282.0.9\ow-graphics-vulkan64.json`

Ambas siguen habilitadas como DWORD 0 en `HKLM\SOFTWARE\Khronos\Vulkan\ImplicitLayers`. La biblioteca de Windows consultada informa versión 1.3.250.0. Se ensayaron variables locales de búsqueda de capas y desactivación de capas implícitas: **no resolvieron las referencias ausentes en esta instalación**. Se retiraron del lanzador; no se oculta el diagnóstico ni se modifica Windows.

Se preparó `herramientas/revisar_referencias_vulkan.ps1`. Sin argumentos solo consulta, como ya se comprobó. La opción `-Aplicar` queda **pendiente de autorización expresa**, porque modifica una configuración compartida de Windows: comprueba las dos rutas exactas, su ausencia y DWORD 0, respalda los valores y un archivo de restauración, y cambia únicamente esos dos valores a DWORD 1 para desactivarlos. No borra claves, no modifica otras capas y no actualiza controladores. Requiere permiso de administrador. Si los datos ya no coinciden, no aplica nada.

Referencia: [Khronos, descubrimiento de capas en Windows](https://github.com/KhronosGroup/Vulkan-Loader/blob/main/docs/LoaderLayerInterface.md#windows-layer-discovery). También quedan avisos detallados de conversión automática RGB8 de texturas importadas existentes; no se alteraron paquetes o materiales ajenos para silenciarlos. El cierre normal limpio no se presenta como un diagnóstico Vulkan detallado sin avisos.

## Verificación y evidencia

**154 controles sin ventanas aprobados:** identidad y persistencia 21; precarga real/cancelación 6; menú 68; cómic 51; enlace menú/visión 8. Perfiles temporales independientes. El verificador ahora rechaza también `WARNING:` y exige el marcador final: un control deliberado con aviso y código de salida cero fue rechazado correctamente.

**44 controles gráficos aprobados, 22 capturas reales**, 1280×720: selección/nombre, once paneles, luz creciente y respuestas negras, cámara en la habitación y tres bordes, marcha física hasta la puerta, salida E, retorno y calle hasta la forja seca. La prueba abrevia solo las pausas del comprobador; los tiempos jugables no cambian. El recorrido reutiliza el comprobador anterior mediante herencia, sin duplicarlo. Ventanas cerradas al terminar.

[Galería y registros](arte_fuente/correcciones_recursos_voz_v4/index.html). Los registros distinguen el caso anterior con fuga, la precarga corregida, la pasada gráfica normal limpia y el diagnóstico externo todavía pendiente. Las capturas de bordes colocan al jugador en los puntos de prueba; puerta y calles usan movimiento físico real.

La habitación y el mobiliario siguen siendo de prueba. Antico y el siguiente tramo del prólogo permanecen pendientes. No se amplió el alcance narrativo ni el mapa.

## Probar

Usar `C:\Users\Emi\Desktop\Emblema\Probar_Kharzun_Aislado.cmd`. Nueva partida permite revisar los rótulos iniciales. El encuentro del Bardo se comprueba en su tramo de compañía ya existente de Salbruma; no se adelantó a Kharzun. El acceso aislado usa su propia partida.
