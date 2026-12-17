# Albor · módulos Meshy incorporados

La distribución aprobada de Albor ya utiliza las cuatro piezas del lote autorizado. Se pueden revisar en la [galería de modelos](arte_fuente/albor_meshy_20261217/revision/galeria.html). Son vistas de los archivos adaptados, **no capturas de la aventura**. El [mapa de distribución](arte_diseno/albor/mapa_actual_20261217/albor_distribucion_actual.png) sigue vigente.

## Incorporación

| Pieza | Uso en la aventura | Dimensiones del módulo fuente X/Y/Z | Triángulos adaptados |
|---|---|---|---:|
| Fachada cívica | Exterior completo del ayuntamiento, orientado al portón actual | 14 / 5,4 / 10 m | 23.664 |
| Vivienda de pescadores | Sustituye las fachadas de las cinco viviendas existentes | 9 / 4,7 / 6 m | 12.553 |
| Cobertizo de trabajo | Orilla junto al muelle, con plataforma, rampa y red reparada | 6 / 3,4 / 4 m | 10.046 |
| Roca y talud | Seis instancias pequeñas junto al ramal hacia Praderas/Riscabruna | 8 / 3 / 3 m | 6.884 |

Los edificios se adaptan al ancho, profundidad, altura y orientación de sus solares actuales. El catálogo separa cuerpo, porche y aleros para conservar el encaje con las colisiones. No se agranda el pueblo ni se agregan viviendas por introducir estos modelos. La taberna mantiene su edificio visitable y su tabernera; las viviendas sin habitantes interiores siguen siendo exteriores. El interior cívico, sus actores, portón e investigación se conservan.

La vista del pueblo desde la exploración utiliza los mismos modelos. Al entrar al ayuntamiento se oculta el exterior completo y se muestran los muros y el pavimento interiores existentes; al salir se restaura el exterior. Esto evita mezclar ambos suelos. El muelle, los barcos, los servicios, las siete misiones, la acusación y el ramal con guardia siguen en sus lugares aprobados.

## Generación y gasto

Autorización del creador: lote de cuatro piezas por **84 créditos**, T3 Preview + Meshy 7 PBR 2K + ajuste de tamaño. Saldo consultado al comenzar: **270**; saldo comprobado al terminar: **186**. No se repitieron generaciones ni se usaron créditos para las correcciones locales.

Cada pieza consumió 10 de geometría, 10 de textura y 1 de tamaño. Los identificadores, solicitudes, parámetros y archivos originales se conservan en [resultados](arte_fuente/albor_meshy_20261217/resultados_meshy.json) y [plan](arte_fuente/albor_meshy_20261217/plan.json). Se preparó una referencia limpia por pieza a partir de las láminas aprobadas; los prompts quedan en `referencias/prompts.json`. El lote no incluye al Falso Profeta.

## Adaptación local

- Originales descargados intactos en `arte_fuente/albor_meshy_20261217/modelos/`; versiones adaptadas separadas en `adaptados/`.
- Materiales PBR de 2048 × 2048, con metal desactivado en madera, paja y piedra. Se conservan color, normales y rugosidad.
- Pivote inferior y frente +Z. Proporciones corregidas localmente porque el lado mayor devuelto por Meshy no coincidía siempre con el ancho previsto.
- Hueco real en la entrada cívica y espacio despejado en el cobertizo: Meshy había rellenado parte de ambos. Cortes de malla, sin otra generación pagada.
- Capa inferior original que sigue el techo para reducir huecos entre los paños de paja sin extenderse fuera del alero. El cobertizo usa además la red reparada de la biblioteca propia de Junco.
- Rampa de madera en el cobertizo, ajustada al desnivel real del solar para subir a la plataforma sin saltar.
- Escenas nativas preparadas en `mundo/albor/modelos/preparados/*.scn`. No se necesita importar toda la biblioteca de fuentes al arrancar. Mallas y materiales compartidos entre instancias; colisiones jugables simples conservadas.

Son interpretaciones generativas de las referencias: detalles de la parte trasera y de la paja pueden requerir ajustes artísticos posteriores. No se midieron FPS ni se hizo una revisión gráfica de la aventura en esta sesión; las vistas de modelos se revisaron mediante Blender en segundo plano. El gasto de memoria de las texturas 2K sigue siendo un aspecto a vigilar al ampliar la biblioteca.

## Reutilización y ajustes

El catálogo `mundo/albor/modelos/catalogo_meshy.gd` ofrece `crear(id)` para instanciar el módulo fuente y `edificio(id, planta, altura, piso, porche)` para ajustarlo a un solar. Los cuatro identificadores son `fachada_civica`, `vivienda_pescadores`, `cobertizo_trabajo` y `roca_talud`. Las referencias de paredes/plataformas están en `MEDIDAS`; no confundir las estimaciones del informe automático con esas referencias corregidas.

En el nodo Albor, `solar_cobertizo` y `escala_taludes` se editan desde el Inspector. La distribución principal permanece en `mundo/albor/distribucion_espacial.tres`. Los módulos fuente tienen origen inferior; las plataformas se deben alinear al suelo antes de reutilizarlos. Las escenas visuales no incluyen colisiones automáticas de alta densidad.

Para reconstruir los archivos locales, primero ejecutar Blender en segundo plano con `herramientas/blender/preparar_modulos_albor.py -- <raíz del proyecto>` y luego Godot sin ventanas con `--script herramientas/preparar_modulos_albor.gd`, usando un perfil aislado. Es una preparación de recursos, no una tarea del arranque del juego. No realiza llamadas a Meshy.

## Verificación y prueba manual

**102 controles aprobados, cero fallos:** 56 de distribución, módulos y recorridos reales sin salto (incluido el cobertizo), más 46 de Maestro, veto, permisos, combate de la leyenda y guardado/carga. [Resultados y límites](arte_fuente/albor_meshy_20261217/verificacion.json), con los registros finales en `pruebas/`. Sin errores de script en las ejecuciones finales; persiste el aviso conocido del almacén de certificados de Windows. Las pruebas usan un perfil temporal y nunca la partida habitual. También se comprobaron las 17 huellas de fuentes/escenas/referencias y la integridad de los PNG.

Para probarlo, cerrar la partida abierta, iniciar el juego con el acceso habitual y elegir **Continuar**. No hace falta Nueva partida. Visitar Albor, revisar la llegada oeste, sus cinco viviendas, el ayuntamiento, la taberna, el cobertizo y la salida norte. El acceso a cada servicio conserva sus requisitos de misión.

## Archivos cambiados

- Integración: `mundo/albor/albor.gd`, `mundo/albor/ayuntamiento.gd`, catálogo nuevo y cuatro escenas nativas en `mundo/albor/modelos/`.
- Preparación y pruebas: dos herramientas Blender, `herramientas/preparar_modulos_albor.gd` y ampliación de `herramientas/prueba_redistribucion_albor.gd`.
- Fuentes, referencias limpias, resultados, huellas y evidencia en `arte_fuente/albor_meshy_20261217/`.
- Documentación de estado y enlaces históricos actualizados. Sin modificar `project.godot`, la escena grande de Salbruma ni el formato del guardado. Commit local; sin publicación remota.

Los originales y adaptaciones permanecen dentro del proyecto autorizado. No se creó un paquete público de recursos ni se alteraron los términos aplicables de la cuenta de Meshy.
