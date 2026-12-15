# Whiskerwolf · corrección de carrera y ataques

Entrega local: `Codex/Entregas/Whiskerwolf_Corregido_20261215`, junto al proyecto. Contiene `Whiskerwolf_corregido.fbx`, `.glb`, `.blend`, texturas originales y los informes de verificación. El ZIP recibido permanece intacto. No se gastaron créditos ni se modificó el juego: el paquete queda preparado para revisar el compañero antes de integrarlo.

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

GLB: comprobados estructura, seis animaciones, duraciones e imágenes embebidas. No se hizo una importación global de Godot ni una simulación de la aventura. Los originales de alta resolución se conservan; una futura optimización para el juego debe tratarse por separado.

**Revisión visual en movimiento pendiente.** No se abrió juego, editor, debugger o visor, ni se hicieron capturas o renders. Las verificaciones y exportaciones se ejecutaron sin ventanas, con recursos limitados.

## Ajustes y reproducción

- Parámetros editables: `arte_fuente/companero_whiskerwolf_20261215/correccion.json`.
- Corrección: `herramientas/blender/corregir_apoyo_whiskerwolf.py`.
- Exportación: `herramientas/blender/exportar_whiskerwolf.py`.
- Verificación: `herramientas/blender/verificar_apoyo_whiskerwolf.py`.
- Muestreo: `herramientas/blender/apoyos_piel_lineal.py`.
- Registros, copia importada y originales extraídos: `Codex/Revisiones/Whiskerwolf_20261215`.
- IDs de acciones, archivos, hashes y resultados: `arte_fuente/companero_whiskerwolf_20261215`.

El corrector recibe `--trabajo` (carpeta que contiene `fuente_importada.blend` y `original`) y `--salida` (otra carpeta). El verificador recibe `--archivo`, `--referencia`, `--salida` y `--pasos=16`. Son herramientas para este esqueleto concreto; no constituyen un retarget universal para cualquier cuadrúpedo. Las futuras animaciones de Meshy pueden procesarse desde sus originales sin sobrescribir esta copia.
