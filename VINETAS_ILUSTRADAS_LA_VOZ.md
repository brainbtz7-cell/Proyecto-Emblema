# La Voz: viñetas ilustradas y revelación jugable

**La Voz · nombre previo y once viñetas en copia aislada:** clase/subclase → nombre sobre el mismo fondo → fundidos → seis llamadas/respuestas (dos por fila) → cinco paneles de despertar, ojos y coliseo. Nombre retirado de las viñetas; control inicial en habitación inundada junto al lecho, salida E hacia la posada/forja. Visión posterior al coliseo conservada. **187 controles sin ventanas aprobados**, con guardado previo recuperable, viaje físico y cámara. [Guía](APERTURA_NOMBRE_Y_ONCE_VINETAS.md) · [galería V2](arte_fuente/apertura_nombre_previo_v2/index.html). Habitación de prueba pendiente de revisión gráfica; juego habitual `a0edef3` y partida intactos. Sin debugger, imágenes nuevas, créditos o publicación remota. Reemplaza el nombre en la tercera viñeta y la primera página anterior; antecedentes conservados.

Implementado en la copia aislada `codex/ajustes-companeros-20261217`, partiendo de `b70531b`. La carpeta jugable habitual permanece en `a0edef3`, sin modificaciones.

## Cómo revisar

- Abrir [la galería](arte_fuente/vinetas_ilustradas/index.html) para ver las ilustraciones de ambas páginas y revelar sus paneles de uno en uno. Es un montaje local, no una captura del juego.
- Para probar el flujo real, usar `C:/Users/Emi/Desktop/Emblema/Probar_Kharzun_Aislado.cmd`. El lanzador abre el menú de la copia aislada y utiliza su propio perfil persistente; no la partida habitual.
- Nueva partida → clase/subclase → fundidos existentes → primer sueño. Clic, Enter o Espacio revelan el siguiente panel después de su aparición y pausa de lectura. No avanza solo.
- En la tercera viñeta se introduce/confirma el nombre; su respuesta permanece dentro de ese panel. Después aparecen el retrato con ojos cerrados y el mismo retrato con ojos abiertos. La última interacción amplía ese panel, funde y continúa automáticamente hacia Kharzun.
- Tras vencer la prueba individual del coliseo se abre la segunda visión. Regresa al mismo lugar al finalizar; no se representa un segundo sueño. Esc puede dejarla pendiente y el veterano permite continuarla. Al recargar una visión pendiente se reanuda; una ya completada no se repite.

## Dirección artística

Siete ilustraciones generadas con la herramienta de imágenes integrada: tres encuadres de la cueva, dos retratos coincidentes (ojos cerrados/abiertos) y dos encuadres del coliseo. Diez paneles utilizan esos recursos; la repetición deliberada de cueva/retrato conserva continuidad.

Referencia de identidad: Portavoz aprobado en pose T frontal. Se conservan escamas naranja, rostro triangular, hocico corto, mandíbula crema y ojos ámbar; el regreso al coliseo utiliza cola corta en punta. Referencia de lugar: captura de la arquitectura construida de Kharzun, con piedra/arcilla y agua parda. La Voz conserva la cueva oscura y su luz reflejada, sin cuerpo, rostro, símbolos ni anticipaciones de la trama.

La disposición aprobada V4 se respeta: primer sueño con doble panel superior, franja diagonal y dos retratos inferiores; segunda visión con panorámicas arriba/abajo, cueva vertical a izquierda y advertencia/reacción a derecha. Bordes compartidos, sin ventanas que se atraviesen. Todos los textos son controles independientes dentro de las viñetas, no letras incorporadas a las imágenes. Los nuevos retratos son ilustraciones para este protagonista Klaimyr; no se crean aquí retratos de otras razas.

## Archivos y ajustes

- `interfaz/narrativa/arte_vinetas/*.png`: siete ilustraciones consumidas por el juego.
- `interfaz/narrativa/paginas_vinetas.json`: polígonos, encuadres/focos y posiciones de cartelas; misma fuente de composición para las láminas.
- `interfaz/narrativa/pagina_de_vinetas.gd`: lector compartido, fundido acumulativo y texto interior. `duracion_aparicion` editable (0,7 s inicial).
- `interfaz/narrativa/primera_vision.gd` y `ajustes_primera_vision.tres`: fases, nombre persistente, tiempos de silencio/lectura/cierre conservados y editables.
- `interfaz/narrativa/segunda_vision.gd`: pausa de lectura 0,9 s y cierre 2,5 s, ambos editables.
- `mundo/kharzun/kharzun.gd` y `estado_bloque.gd`: conexión al coliseo, bloqueo temporal de exploración, reintento y avance confirmado.
- `arte_fuente/vinetas_ilustradas/`: montajes PNG/SVG, galería, generador de composición y procedencia de las imágenes.

Las imágenes originales generadas se conservan además en la carpeta de imágenes de Codex. [Registro de referencias y prompts](arte_fuente/vinetas_ilustradas/generaciones.json): cinco prompts literales y dos resúmenes reconstruidos de los primeros encargos. No se usaron recursos de terceros, Meshy ni créditos de su cuenta.

## Verificación y límites

152 controles sin ventanas: 32 del lector ilustrado (incluyen entrada real de clic/Enter), 44 del bloque de Kharzun, 8 de integración de primera visión/menú y 68 del menú existente. Se verifican pausas sin avance automático, protección ante pulsaciones repetidas, textos interiores a 800×600/1280×720/1920×1080, nombre y confirmación únicos, fallos de guardado/reintentos, continuidad de partidas antiguas y regreso al coliseo. La victoria del comprobador de Kharzun es controlada: verifica la conexión narrativa y persistencia, no el balance aleatorio del duelo.

Perfiles temporales, marcadores finales y ausencia de errores comprobados con `herramientas/verificar_revision.ps1`. Registros en `arte_fuente/vinetas_ilustradas/verificacion/`. No se abrió juego/editor/debugger, ni se tomaron capturas nuevas en ejecución; se inspeccionaron visualmente las ilustraciones y los montajes. La revisión gráfica dentro de Godot y la exportación empaquetada quedan sin comprobar en este pase.

El cierre llega a `mision_antico`, todavía pendiente de construir. No se añadieron diálogos, revelaciones, combates o encargos para ese tramo. Persisten el estado y los puntos de recuperación existentes; no se modificaron el Documento Maestro, el mundo de Salbruma, la partida habitual ni el repositorio remoto.
