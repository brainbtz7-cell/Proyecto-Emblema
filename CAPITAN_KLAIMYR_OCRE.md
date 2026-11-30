# Capitán Klaimyr · jefe ocre 11

30/11/2026. Elección explícita del creador: **el jefe ocre** para el capitán de La última marea. Se usa la referencia 11, `Jefe reptiliano con tridente.png`, y su estudio existente; no se reconstruye como otro robusto ni se cambia su rol narrativo.

## Integración

La copia jugable conserva anatomía bípeda, cola, rostro, piel ocre moteada y vientre crema, chaleco oscuro, cinturón, pantalones, hombrera y tridente del estudio. Incluye 24 huesos corporales y uno del arma. La piel utiliza difusión de pesos; ojos/crestas/garras, ropa y hombrera tienen asignaciones propias. El pantalón sigue las piernas y la pelvis, sin heredar el movimiento de la cola. Las cinco partes del tridente se asignan rígidamente al hueso Arma; este hueso se excluye de la difusión corporal para que no arrastre piel.

Se reutilizan marcha, apoyo de pies, respiración, cola, reacciones, derrota y tiempos del robusto mediante herencia. El capitán reemplaza solo las poses de torso/brazos: asta vertical en reposo, presentación con dos manos, anticipación y estocada con recuperación. El arma guía las manos por IK; no ejecuta un puñetazo con un tridente pegado a la mano. Reutiliza también el protocolo de GestosDeCombate y su contacto único. Animaciones procedurales en Godot, sin clips horneados.

El prefab de capitán selecciona el nuevo visual por el campo existente `modelo_visual`. Se eliminan únicamente las placas/cresta del marcador anterior de ese prefab. No se cambia su cápsula, detección, movimiento ni el generador del encuentro. No se modifica la escena grande de Salbruma ni project.godot.

**Conservados:** 22 PV, daño 7, estilo legacy CAPITAN, límite de 15 turnos, requisitos y ubicación de La última marea, clave única Capitan, EXP incluida en hito, baja tras victoria, regreso automático y persistencia. No se añade una ficha humana v2, una recompensa ni una habilidad nueva. El jefe único no se repone con el descanso de enemigos comunes.

## Probar

Abrir el acceso habitual y elegir Continuar. Completar/entregar la cadena de Junco hasta **Rescata al jefe pesquero**, aceptar **La última marea** en el tablón y acercarse a la ribera al norte del pueblo. Allí aparece el capitán; si ya fue derrotado en esa partida, permanece ausente. No borrar la partida para ver el cambio.

Para examinarlo sin alterar progreso: ejecutar Godot con `--path . -s herramientas/prueba_capitan_ocre.gd -- ../CapitanOcre`. La herramienta usa su propio archivo en .godot, prepara requisitos en memoria, prueba el encuentro y elimina sus archivos temporales. Las primeras capturas son acercamientos de inspección desde la cámara orbital; `07_combate_capitan.png` muestra el encuentro real. La cámara de producción no se reconfigura por estas capturas.

## Editar y reproducir

| Archivo | Función |
| --- | --- |
| `arte_fuente/estudios_klaimyr/catalogo/jefe_ocre/jefe_ocre.blend` | Estudio fuente intacto, con imagen de referencia. |
| `arte_fuente/estudios_klaimyr/jefe_ocre_jugable.blend` | Copia con rig y pesos editables. |
| `arte_fuente/estudios_klaimyr/jefe_ocre_jugable.json` | Procedencia, SHA-256 de fuente, densidad y conteo de pesos. |
| `personajes/modelos/klaimyr/jefe_ocre_jugable.glb` | Mallas, pigmentos, piel y 25 huesos. |
| `personajes/modelos/klaimyr/jefe_ocre_jugable.glb.import` | Reutiliza el importador de colores de Blender existente. |
| `personajes/modelos/klaimyr/jefe_ocre_jugable.tscn` | Orientación y presentación visual, independiente de la cápsula. |
| `personajes/figura_capitan_ocre.gd` | Agarre, inclinación, avance y separación de manos editables en Inspector. |
| `personajes/figura_bandido_robusto.gd` | Marcha y estados compartidos; poses de torso/brazos sustituibles. |
| `herramientas/blender/rig_klaimyr.py` | Preparador común extraído del robusto; aplica proporciones del perfil al esqueleto del capitán. |
| `herramientas/blender/preparar_capitan_ocre.py` | Genera únicamente la copia articulada del jefe ocre. |
| `herramientas/blender/preparar_bandido_jugable.py` | Punto de entrada anterior del robusto, ahora sobre el módulo común. |
| `herramientas/prueba_capitan_ocre.gd` | Rig, materiales, agarres, poses y ciclo real de misión/guardado/descanso. |

Ejecutar Blender en segundo plano con `--python herramientas/blender/preparar_capitan_ocre.py`. Regenerar sobrescribe solo la copia jugable, su JSON y GLB: guardar aparte cualquier retoque manual antes de hacerlo. Las fuentes/GLB estáticos y referencias no se regeneran. No ejecutar el generador del robusto para actualizar al capitán.

Referencia exacta SHA-256: `ad11913ffd7a10d33ccd063c7ce6d314dbe313eaaa0e559cd884edc187d3488e`. Fuente nativa SHA-256: `4960cac8b2cb743c5a4034dec77f4b4635d09409ca5c6a3a9ce68fbfe0fc70a1`.

## Estado y verificación

Integración visual de prueba, no aprobación de arte final. Conserva la malla de estudio reducida para esta copia (225.703 caras de Blender); quedan retopología/UV finales, pulido de dedos/agarres/pesos y revisión del movimiento por el creador. No se inventa una altura canónica ni un comportamiento de IA nuevo. Sin assets externos, instalaciones o publicación remota. Partida personal intacta.

Registros/capturas en `../CapitanOcre`. La prueba acelera únicamente el último golpe del encuentro para comprobar victoria, baja, EXP y retorno de forma determinista; también ejecuta un turno rival con el flujo real. Las comprobaciones de poses finitas se complementan con inspección gráfica de reposo, guardia, estocada, marcha, derrota y combate.

Resultados del rig y ciclo real: **36/36** en GPU, con error de agarre inferior a 0,02 m (medido menor de 0,00002 m en guardia/estocada). Regresión del robusto **27/27** en GPU y desbloqueos **369/369**. La prueba headless anterior de misiones conserva su advertencia heredada de cuatro ObjectDB al cerrar; no aparece en la prueba gráfica nueva del capitán. Importación sin ERROR/WARNING y acceso habitual `/comprobar` correcto. Hashes de fuente y referencia comprobados.

Movimiento/cámara/agua y encargo Uscita con ocho encuentros y entrega completados en GPU, ambos con salida 0 y sin errores.

## Hocico acortado · 30/11/2026

El nuevo pedido del creador para todos los Klaimyr incluye al capitán. Actualizados el estudio ocre y su copia articulada sin regenerar el rig ni los pesos del tridente/manos. La referencia de imagen permanece intacta; el hash de fuente citado arriba corresponde a la versión previa a este pedido. La ficha JSON jugable contiene ahora el hash de la fuente actual. Ver **HOCICOS_KLAIMYR.md**.

## Animador de armas compartido · 30/11/2026

La ampliación de variantes extrae los gestos a FiguraKlaimyrArmado. FiguraCapitanOcre conserva su identidad, tridente, agarre anterior y reglas, y queda excluido del reparto común. Los otros jefes están solo preparados en la galería. Fuente y GLB del capitán no se regeneran. Ver **VARIANTES_KLAIMYR_ANIMADAS.md**.
