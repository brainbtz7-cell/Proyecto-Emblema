# Whiskerwolf · corrección de carrera y ataques

**Revisión visual de Domador y Whiskerwolf · 15/12/2026:** salida circular continua del látigo y recuperación; portado largo adelantado y bajo; compañero con reposo animado, apoyo dinámico y seguimiento gradual. Caminar/nado fuente conservados. 329 controles aprobados y revisión gráfica expresamente autorizada, en perfil aislado; video de 38,8 s incluido. [Cambios, parámetros y límites](REVISION_DOMADOR_WHISKERWOLF_20261215.md). Sustituye la elevación fija de 9 cm y el reposo congelado de la integración inicial. Reiniciar sin nueva partida; sin cambios de reglas, modelos o créditos.

Entrega local: `Codex/Entregas/Whiskerwolf_Corregido_20261215`, junto al proyecto. Contiene `Whiskerwolf_corregido.fbx`, `.glb`, `.blend`, texturas originales y los informes de verificación. El ZIP recibido permanece intacto. **El GLB corregido ya está integrado al juego como compañero del Domador**, conservando el paquete editable externo. No se gastaron créditos.

La aclaración del creador determina el alcance: **caminar funciona como referencia; el cuerpo debe hundirse al nadar y sólo asomar la cabeza**. Ambas acciones se conservan. Se corrigen únicamente carrera y tres ataques. No se bajaron hombros ni se alteraron los huesos de enlace, la geometría, los pesos o las texturas para compensar un problema que depende de la animación.

| Acción de la entrega | Tratamiento |
|---|---|
| `dog_walk` | Original preservada |
| `horse_Swim_Forward` | Original preservada, incluido el hundimiento |
| `dog_run` | Corrección de apoyos |
| `leopard_skill2` | Corrección de apoyos y de interpolaciones rápidas |
| `leopard_skill_feipu` | Conserva el salto; corrige los contactos |
| `leopard_skill_shuaiwei` | Corrección de apoyos y de interpolaciones rápidas |

## Qué se corrigió

Los contactos de las patas se calculan sobre su piel deformada. Sólo cuando cruzan el plano de apoyo, una resolución de las cadenas de las extremidades ajusta la pose conservando sus longitudes. Se conserva la orientación de la pata y de los dedos. También se corrigieron penetraciones secundarias de patas traseras en esas cuatro acciones. No se levanta globalmente al animal para ocultar el problema.

Las claves intermedias son necesarias: los fotogramas originales podían respetar el suelo y el movimiento entre ellos volver a atravesarlo. La resolución adaptativa añade claves sólo en los intervalos problemáticos. El margen técnico de apoyo es de 8 mm en la escala recibida; no cambia estadísticas ni es una definición del tamaño final del compañero.

El `.blend` conserva el reloj original de 30 FPS, con claves fraccionarias para las correcciones. FBX exporta esas muestras; GLB utiliza un muestreo denso de 240 muestras por segundo. **Las velocidades y duraciones originales se conservan**. Este muestreo evita perder las correcciones entre fotogramas; no implica que el juego deba ejecutarse a 240 FPS.

## Verificación realizada

Se comprobaron 3.988 posiciones temporales de las acciones corregidas por archivo, con 16 subdivisiones de cada fotograma original, tanto en Blender como después de reimportar el FBX exportado. No se detectaron penetraciones de las regiones de apoyo contra Z = 0 en esas muestras. Altura mínima observada: aproximadamente 2,18 mm. Es una verificación muestreada, no una garantía matemática para cualquier transformación o terreno futuro.

El muestreador lineal se contrastó con el modificador completo de piel de Blender; el error observado fue inferior a una micra. La malla mantiene 99.575 vértices y 100.358 caras; el esqueleto, 35 huesos. Los hashes de vértices, topología, pesos y enlace coinciden. Las curvas de caminar y nadar son idénticas en el `.blend`; sus trayectorias reimportadas del FBX difieren menos de una micra de las originales. Sus alturas no se evalúan como errores de apoyo: se preservan como pidió el creador.

GLB: comprobados estructura, seis animaciones, duraciones e imágenes embebidas. Los originales de alta resolución se conservan; una futura optimización para el juego debe tratarse por separado.

**Revisión visual en movimiento completada con autorización expresa.** Se ejecutó un visor gráfico aislado en Godot 4.7.2, comparando las animaciones originales y corregidas sobre dos copias de la misma geometría. Se revisaron carrera y tres ataques a velocidad reducida, incluidos despegue, contacto y recuperación, desde tres cuartos y con capturas laterales bajas. No se observaron patas atravesando el plano en la versión corregida. Caminar y nado mantienen sus poses originales; el cuerpo continúa sumergido al nadar. Se grabó una comparación de 24,9 segundos y se inspeccionaron secuencias de sus contactos. No se utilizó el panel Debugger del editor ni la partida habitual. El visor terminó y sus procesos quedaron cerrados.

El chequeo adicional del motor, a 120 muestras temporales por segundo sobre una selección de vértices de las patas, pasa las seis acciones. Mínimos corregidos de carrera/ataques: entre 4,14 y 5,25 mm sobre el plano. La diferencia máxima de posición de articulaciones para caminar/nado es inferior a una micra. Caminar se muestra con el piso a -0,09 m para respetar su apoyo original; no se corrigió su altura. El agua del visor está a 0 m y permite comparar el hundimiento, sin redefinir el nado.

La prueba es sobre un plano, sin cambios de animación entre acciones ni locomoción sobre desniveles. No verifica todavía el controlador del compañero dentro de la aventura. No aparecieron errores de script; Godot informa el aviso conocido del almacén de certificados de Windows.

## Importación necesaria en Godot

**Conservar `animation/fps=240` al importar este GLB.** El valor predeterminado de 30 vuelve a muestrear las curvas y pierde parte de las correcciones intermedias: en este motor se reprodujeron penetraciones de hasta unos 38 mm con ese ajuste. Cambiarlo a 240 en el visor y reimportar únicamente los dos GLB resolvió esas penetraciones. No cambia la velocidad de las animaciones ni exige ejecutar el juego a 240 FPS.

En Godot: seleccionar el GLB → pestaña **Importar** → **Animation / FPS: 240** → **Reimportar**. El visor aislado ya conserva ese ajuste en ambos archivos `.glb.import`. No copiar sus rutas de caché o UID a otro proyecto; aplicar allí el mismo valor cuando se integre el modelo. La entrega incluye `Importacion_Godot.txt` con estas instrucciones.

Video: `Codex/Entregas/Whiskerwolf_Corregido_20261215/Revision_animaciones.mp4`. Proyecto del visor, capturas y registros: `Codex/Revisiones/Whiskerwolf_Visual_20261215`. Evidencia versionada: `arte_fuente/companero_whiskerwolf_20261215/revision_visual_godot.json`. Los FBX/GLB/Blender entregados no se reescribieron en esa revisión. El chequeo del visor precedió a la integración descrita a continuación.

## Incorporación al Domador · 15/12/2026

El creador autorizó incorporar el modelo revisado. `fauna/companeros/whiskerwolf/whiskerwolf.glb` es una copia idéntica del GLB corregido (SHA-256 `9853e77c9cfcaa2e88b1b4298cf78cf7451e73dec83031e6d5f76f76b22370d2`). Materiales PBR y texturas extraídas conservados; su `.glb.import` incluye `animation/fps=240`. Se importó únicamente esta carpeta en un proyecto aislado y se transfirió su caché local, sin importar globalmente la aventura.

Nueva partida → Explorador → Domador de bestias, o continuar una partida de esa variante, crea un único Whiskerwolf. Sigue los puntos recorridos por el jugador, se apoya en el terreno y utiliza el nado original al entrar en agua profunda. El origen del animal se coloca en la superficie: el clip ya sumerge su cuerpo, sin añadir la inmersión de los pies del protagonista. En la integración inicial se usó un ajuste externo fijo de 9 cm; la revisión visual posterior lo sustituye por apoyo dinámico de la piel deformada sobre el terreno. Ninguna curva de caminar/nado se reescribe o retima.

La cápsula consulta el mundo pero tiene capa física cero: no bloquea al protagonista, no activa interacciones ni encuentros y no es un objetivo hostil. Se reúne al teletransportar al jugador; una separación excesiva o atasco prolongado también permite reunirse. No agrega estado a la partida, premios, estadísticas, Salud ni turnos. Clase y cacerías existentes bastan para restaurarlo, incluyendo partidas anteriores.

En combate aparece junto al Domador. Antes de Vínculo sigue siendo pasivo. Al desbloquearlo, el evento Acoso existente provoca aproximación, ataque corregido y regreso a su sitio; muestra una sola vez el daño ya calculado por el motor. Las órdenes usan los mismos eventos, inmunidades, efectos y requisitos Rastreado/Vínculo de antes. La copia de exploración se oculta durante el duelo y la de arena se elimina al terminar. El estado aparece en el HUD y en Tab → Compañeros.

### Ajustes técnicos provisionales

- `fauna/companeros/acompanante_del_domador.gd`: distancia de seguimiento/reencuentro, velocidad máxima y escalón.
- `fauna/companeros/figura_whiskerwolf.gd`: escala, orientación, alineación del apoyo, clips por orden y fracciones de contacto. El reposo congelado inicial queda sustituido por `Reposo_Whiskerwolf`, generado en el motor; no se recibió un clip idle fuente. Los bucles se configuran en copias de los recursos importados.
- `interfaz/arena_de_combate.gd`: desplazamiento del compañero junto al protagonista.
- Acoso/Impacto: `leopard_skill_feipu`; Cegadora: `leopard_skill2`; Desgarro: `leopard_skill_shuaiwei`. Esta asignación es de presentación, editable; no define ataques nuevos ni cambia la duración fuente de los clips.
- Sólo se recibió esta forma 3D. Las evoluciones visuales N4/N7/N10 quedan para sus modelos futuros; no se simulan con escalados ni bonos inventados.

Verificación de integración sin ventanas: **38 controles aprobados**, usando jugador, arena, gesto Acoso, ficha Tab y restauración reales sobre un terreno y una poza mínimos. Se comprobaron seguimiento, apoyo, nado sin doble inmersión, transición, limpieza, desbloqueo de Vínculo, clases ajenas y continuidad de partida. Sin errores de script/materiales/UID observados; permanece el aviso de certificados de Windows. Informe: `arte_fuente/companero_whiskerwolf_20261215/integracion_godot.json`; prueba: `herramientas/prueba_whiskerwolf_integrado.gd`. No se repitió una revisión gráfica ni se probó todo el Acto: el recorrido por decoración y desniveles concretos queda para la prueba del creador. Perfil habitual intacto, sin procesos abiertos ni publicación remota.

## Ajustes y reproducción

- Parámetros editables: `arte_fuente/companero_whiskerwolf_20261215/correccion.json`.
- Corrección: `herramientas/blender/corregir_apoyo_whiskerwolf.py`.
- Exportación: `herramientas/blender/exportar_whiskerwolf.py`.
- Verificación: `herramientas/blender/verificar_apoyo_whiskerwolf.py`.
- Muestreo: `herramientas/blender/apoyos_piel_lineal.py`.
- Registros, copia importada y originales extraídos: `Codex/Revisiones/Whiskerwolf_20261215`.
- IDs de acciones, archivos, hashes y resultados: `arte_fuente/companero_whiskerwolf_20261215`.

El corrector recibe `--trabajo` (carpeta que contiene `fuente_importada.blend` y `original`) y `--salida` (otra carpeta). El verificador recibe `--archivo`, `--referencia`, `--salida` y `--pasos=16`. Son herramientas para este esqueleto concreto; no constituyen un retarget universal para cualquier cuadrúpedo. Las futuras animaciones de Meshy pueden procesarse desde sus originales sin sobrescribir esta copia.
