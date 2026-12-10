# Riscabruna · Ciudad integrada en la aventura

**Actualización posterior · 10/12/2026:** Riscabruna ya integra catorce encargos, M7 y el constructor/La Voz; el HUD, reacciones y presentación también se ajustaron. Estado vigente, migración, datos editables y límites en [COHERENCIA_Y_RISCABRUNA_14.md](COHERENCIA_Y_RISCABRUNA_14.md). Los apartados siguientes conservan sus auditorías históricas; las indicaciones de siete encargos o distritos siempre abiertos ceden ante esta integración. Cumbre/Serrabeak/Tableta y capacidades propias del constructor siguen pendientes.

09/12/2026. Por pedido del creador: construir la ciudad sobre el plano aceptado, revisando cada edificio en lugar de distribuir solo las tres fachadas de muestra. Arquitectura romana adaptada, acabado 3D actual y cuatro revoques coherentes.

## Abrir y recorrer

Doble clic en **Probar_Riscabruna_Ciudad.cmd**, en la carpeta Emblema. Abre la construcción independiente con perfil propio en `Codex/CiudadRiscabruna/perfil`; no lee ni sobrescribe la partida habitual. No abre el editor o depurador.

- WASD: caminar; Shift: correr; Espacio: salto habitual; ratón/rueda: cámara existente.
- E: conversar, examinar los accesos reservados o descansar en la taberna.
- F6: alternar vista de conjunto del distrito y cámara de juego. La vista de conjunto pausa el movimiento.
- F7: regresar a la entrada del primer distrito.
- El pasaje cubierto une ambas mitades con el mismo fundido y puntos de retorno del juego.

**La ciudad nueva ya forma parte de la aventura habitual.** Abrir `Jugar_Proyecto_Emblema.cmd` en Emblema y usar **Continuar** o la nueva partida habitual. Acceso desde el Paso o el fondo de la Gruta tras entregar los siete encargos de Albor, como antes. No hace falta usar el lanzador de muestra ni reiniciar la partida.

Se trasladan las siete identidades existentes: minero al almacén A01, jefe al registro A02, tabernera a A03, mercader a A05, herrero/yunque a A06, artesano a A07 y aldeana junto a A11. Se conserva su interacción, lista de encargos y recompensas. La segunda mitad tiene sus edificios e interiores recorribles, pero los nuevos protagonistas/servicios y catorce encargos todavía no están implementados. Ambos distritos quedan abiertos hasta conectar el guion nuevo; no se inventa un requisito intermedio.

El ramal sur de Carga y Oficios conecta con Canteras antes de atravesar la ciudad alta. Esta también tiene acceso bidireccional a la primera terraza: al volver desde allí puede usarse la salida este hacia el distrito bajo o el paso lateral señalizado hacia el alto. El regreso a Paso y Gruta conserva su fundido y rótulo; el pasaje interno no muestra texto en el suelo.

La revisión geográfica 6 adapta las partidas de los cuatro sectores urbanos anteriores a puntos seguros. Conserva inventario, equipo, clase, habilidades, EXP, PV, encargos y estados mineros; reúne al Bardo si ya acompaña. Canteras, Galerías, Remanente y Nidal conservan rutas persistentes y coordenadas. No se modifica la partida personal al hacer las pruebas.

## Construcción actual

- Dos distritos continuos internamente: Carga y Oficios / Canteros y Anclajes. Catorce solares cada uno, siguiendo el [plano aprobado](PLANO_RISCABRUNA.md).
- 28 modelos individuales, con su ficha de revisión. Se comparten técnicas y materiales; cambian plantas, altura, ventanas, acceso, cubierta, galerías y elementos de oficio. Dieciocho usos arquitectónicos en la configuración, no 28 estilos desconectados.
- Viviendas de una o dos plantas, naves de carga, lucarna de almacén, taberna con galería de madera, herrería con chimenea, sala pública abierta sobre columnas y edificios cívicos con arcos. Cubiertas a dos o cuatro aguas; marfil, ocre, terracota y gris salvia.
- Diez interiores accesibles: A01, A03–07, B01, B02, B04 y B06. La galería pública B03 también se atraviesa bajo techo, sin convertirse en otra vivienda cerrada.
- Mobiliario por uso, taberna con mostrador, mesas/taburetes, estantes y servicio de curación existente. Mercader/herrero y otros habitantes ofrecen conversación ambiental; no se inventan precios, forja o recompensas.
- Calzada, plazas, cisterna, bancos, acopios, vegetación contenida, contenciones y riscos. Una sola cuadrícula de adoquines para calles/plazas evita caras duplicadas en sus cruces.

La planta superior de los edificios altos aporta silueta y ventanas. Solo la planta baja de los diez interiores es transitable en este pase; no se simulan escaleras o habitaciones superiores inexistentes. Los demás edificios permanecen cerrados con colisión coherente.

## Revisión edificio por edificio

Cada solar tiene modelo, dimensiones, oficio y revisión particulares en [la ficha de los 28 solares](REVISION_EDIFICIOS_RISCABRUNA.md). La fuente conserva los parámetros y una huella del archivo exportado por edificio. No se trata de escalar uniformemente los tres modelos iniciales.

![Lámina de los 28 edificios](arte_diseno/riscabruna/ciudad/Revision_28_edificios.png)

Las imágenes individuales de esta lámina son renders de los modelos reales en Godot sobre fondo neutro, para evitar que los vecinos oculten detalles. Las siguientes son vistas de la ciudad construida:

- [Conjunto de Carga y Oficios](arte_diseno/riscabruna/ciudad/01_Carga_y_Oficios_conjunto.png).
- [Conjunto de Canteros y Anclajes](arte_diseno/riscabruna/ciudad/02_Canteros_y_Anclajes_conjunto.png).
- [Taberna y oficios: encuadre arquitectónico](arte_diseno/riscabruna/ciudad/08_Taberna_y_oficios_arquitectura.png).
- [Plaza alta: encuadre arquitectónico](arte_diseno/riscabruna/ciudad/09_Plaza_alta_arquitectura.png).
- [Interior de taberna: cámara de juego](arte_diseno/riscabruna/ciudad/05_Taberna_interior.png).

## Circulación, cámara y límites

Las rampas tienen rellano antes del canto del piso: la cápsula entra caminando, sin salto. Los muebles conservan libre el eje puerta–interior. Las colisiones exteriores incluyen galerías, acopios y roca visible, con barrera técnica alta detrás de los límites para impedir escapar mediante doble salto.

La fachada permanece completa al acercarse por fuera. Al cruzar el umbral se retiran de forma conjunta cubierta y piezas altas del edificio ocupado, aparecen los muros bajos y se utiliza el contrato de cámara interior existente. Al salir se restituyen. La galería abierta conserva sus columnas; solo retira su techo al recorrerla. No se aplican desapariciones por distancia a edificios vecinos.

En la muestra los recintos están separados técnicamente por 500 m y 6 m de cota; en la aventura, por 720 m y 6 m; esas coordenadas no son una distancia regional caminable. El pasaje tiene un recodo cubierto y fundido; desde una mitad no se ve la geometría jugable de la otra. El paso interno no tiene rótulo de destino sobre el suelo.

En esta revisión ambos distritos están abiertos para evaluar arquitectura. `cadena_para_distrito_alto`, en la raíz, reutiliza el requisito por entregas del sistema existente y queda preparado para la futura misión 7. No está conectado todavía a una misión nueva: no se cambia el orden actual ni se marca progreso ficticio para abrir la maqueta.

## Edición en Godot

Abrir `mundo/riscabruna_ciudad/solares/carga_y_oficios.tscn` o `canteros_y_anclajes.tscn`. Cada A01–A14 / B01–B14 es un nodo seleccionable con su modelo visible en el editor, transformación y ficha. Se puede recolocar sin entrar al depurador o editar una escena grande de aventura. La raíz jugable está en `mundo/riscabruna_ciudad/ciudad_riscabruna.tscn`.

Para modificar la geometría, usar el generador original `herramientas/blender/construir_ciudad_riscabruna.py`: tabla de revisiones por solar, alturas, revoques, cubierta y detalles. La fuente combinada está en `arte_fuente/riscabruna_ciudad/Ciudad_Riscabruna.blend`, con texturas empaquetadas. El generador comparte herramientas con las fachadas; importarlo no reconstruye ni sobrescribe sus seis modelos de muestra.

`distribucion.json` contiene el programa del plano y sus fichas. `herramientas/diseno/generar_solares_riscabruna.py` vuelve a crear las dos escenas editables a partir de esos datos. Esa regeneración reemplaza sus transformaciones: si se recoloca manualmente un edificio y se quiere conservar el cambio en la fuente, actualizar también sus coordenadas antes de regenerar. Cambiar solo una cifra de ficha no remodela automáticamente el GLB.

Geometría y texturas originales; habitantes, rocas, vegetación y mesas proceden de la biblioteca ya presente. Sin paquetes o assets externos nuevos. Las fuentes canónicas, clases, anatomía y combate siguen intactos. El guardado de aventura incorpora únicamente la migración geográfica descrita arriba.

## Pruebas y límites

Integración verificada con 298 comprobaciones sin fallos:

- 80: ciudad en Salbruma, 28 solares sin ocupantes de muestra duplicados, siete habitantes originales, caminos persistentes de la mina, migración de cuatro regiones, viajes a Canteras por ambos distritos y carga real de archivo antiguo con inventario/equipo/clase/EXP/PV/Bardo conservados.
- 75: admisión tras Albor, Gruta, pasaje urbano bidireccional, taberna y descanso reales, guardado actual y canciones del Bardo en exploración/combate.
- 58: encargos físicos de derrumbes, minerales, cinco combates de Desgarracarnes, rescate, recompensas únicas, fauna y carga.
- 33: investigación del remanente, indicios, decisiones y continuidad de los siete encargos hacia la cumbre.
- 47: regresión de la muestra urbana independiente, incluidos los diez interiores, recortes/cámara/restauración, límites con doble salto y descanso.
- 5: recorrido a pie completo de ambas calzadas principales, circuito de oficios y ramal sur, sin salto ni nado obligatorio.

Importación final y capturas de la aventura sin errores/advertencias del motor. Plano y brújula representan las calles reales; el plano limita sus trazos al panel. Regresiones obligatorias de movimiento/cámara/agua y encargo del pescador completadas con salida 0 y `ENCARGO_V2_FINAL: true`; conservan el aviso histórico QA-03 de cuatro instancias ObjectDB al cerrar, ajeno a esta integración.

Capturas de la aventura: [Carga y Oficios](arte_diseno/riscabruna/integrada/01_Carga_y_Oficios_aventura.png), [Canteros y Anclajes](arte_diseno/riscabruna/integrada/02_Canteros_y_Anclajes_aventura.png), [taberna](arte_diseno/riscabruna/integrada/03_Taberna_y_servicio_original.png) y [plano](arte_diseno/riscabruna/integrada/04_Plano_y_servicios.png). Generadas desde Salbruma, con perfil de ensayo, sin abrir depurador/editor ni leer la partida habitual.

Antecedente de construcción: 47 comprobaciones físicas sin fallos en `herramientas/prueba_ciudad_riscabruna.gd`: arranque apoyado, dos distritos/28 edificios, guardado desactivado, entrada caminando a diez interiores, cámara/corte/restauración, ambos fundidos sin bucles, ausencia de rótulos internos, casas cerradas, límites con doble salto, curación real en taberna y misiones sin alteraciones.

Revisión de envolventes visuales de los 28 modelos: cero pares superpuestos. Es una comprobación conservadora de geometría/exportación, no sustituye la revisión artística. Capturados nueve encuadres de ciudad y 28 vistas individuales mediante Godot Forward+, sin editor o depurador visible; importación, prueba urbana y render final sin errores/advertencias del motor.

Regresiones existentes de movimiento/cámara/agua y encargo del pescador completadas con salida 0 y `ENCARGO_V2_FINAL: true`. Esos dos ensayos históricos conservan el aviso conocido QA-03 de cuatro instancias ObjectDB al cerrar; no se declara corregido por esta tarea. No aparece en la prueba urbana nueva.

Pendientes del siguiente pase: distribución fina de actividad y decoración, acabado de interiores, asignación definitiva de algunos vecinos, cadena de catorce encargos con escenas del compañero/La Voz. No se da por terminada la narrativa, el compañero o el Acto 1 por haber construido sus espacios.

## Reproducir capturas

`herramientas/captura_ciudad_riscabruna.gd`, con carpeta de salida como argumento, genera los nueve encuadres y las 28 vistas. `herramientas/diseno/lamina_edificios_riscabruna.ps1` arma la lámina con sus nombres. Los originales y registros están en `Codex/CiudadRiscabruna`; los PNG de revisión elegidos están en `arte_diseno/riscabruna/ciudad`, excluidos de la importación del juego.

La captura de aventura se reproduce con `herramientas/captura_riscabruna_integrada.gd`; las pruebas específicas son `herramientas/prueba_integracion_riscabruna.gd` y `herramientas/prueba_rutas_riscabruna.gd`. Registros de esta integración en `Codex/IntegracionRiscabruna`.
