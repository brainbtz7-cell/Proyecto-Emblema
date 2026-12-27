# Instrucción, marcha y cámara del prólogo

**Estado vigente: integrado al principal.** Mismo acceso «Proyecto Emblema - Jugar». Arranque y86 controles en esa carpeta, además de231 en la copia aislada. Partidas, respaldos y accesos intactos por SHA-256. Base anterior3e80fce conservada en `codex/respaldo-instruccion-marcha-3e80fce`. Las referencias posteriores al traslado pendiente describen la preparación previa.

Revisión solicitada por el creador y preparada en la copia aislada. El principal sigue disponible mientras se verifica el lote; esperar a que esté cerrado para trasladarlo.

## Cambios

| Encuentro N1 | PV anteriores | PV actuales | Daño del arma |
|---|---:|---:|---|
| Primer aspirante | 22 | 14 | d4, sin cambio |
| Segundo aspirante | 24 | 16 | d4, sin cambio |
| Veterano | 28 | 22 | d6+1 → d4+1 |

Valores en recursos editables, sin modificar niveles, recompensas, EXP ni los demás enemigos. Al comenzar cada prueba sigue restaurándose la salud; las derrotas de instrucción conservan el reintento.

El Veterano añade cuatro intervenciones **después de las trece líneas originales de la habitación**, antes de despedirse. Explica turnos/Iniciativa, ataque/defensa, probabilidades al pasar el cursor y habilidades por experiencia. Persistencia por línea: admite las nuevas líneas 13–16 y conserva los índices originales. El límite se deriva del archivo de diálogo. Los guardados que ya completaron la introducción no la repiten.

Superficie del agua de Kharzun a **23 m**, antes 18 m. Misma agua parda, geometría y recorrido; sin mover el nivel físico de la ciudad ni la nítida cámara seca de la forja.

## Marcha y cámara

La medición del clip normalizado da aproximadamente **1,67 m/s al caminar** y **5,1 m/s al correr** a velocidad de reproducción 1. El controlador antiguo caminaba a 5,5 m/s con el clip a 1x, origen del deslizamiento. El creador eligió la marcha natural de **3 m/s**, con el reloj acompasado a la zancada. Carrera terrestre conservada en **7,81 m/s**; nado de superficie 3,2 y nado sumergido de Kharzun 7,8 m/s, sin cambios. La fase y mezcla entre caminar/correr siguen funcionando. No se escalan extremidades para alargar pasos.

La cámara puede recibir un ancla visual opcional. Kharzun conecta la figura real: al nadar sigue la **Pelvis del esqueleto**, incluyendo su desplazamiento horizontal al inclinarse; al regresar a pie recupera suavemente la altura habitual. Las demás cámaras conservan el encuadre anterior. No se mueve el cuerpo físico ni se alteran cuello, extremidades o pose de nado.

## Verificación

Arranque y **231 controles sin ventanas**, perfiles temporales, sin cargar el mundo completo: 26 de ajustes/tutorial/cámara/apoyo, 24 de locomoción, 18 de nado, 31 de reglas del prólogo, 36 de cierre/guardado, 71 de prólogo ampliado y 25 de salto. La medición independiente de pies confirma una diferencia inferior al 10 % entre velocidad de apoyo y desplazamiento del controlador en ambos clips; se comprueban cuatro ángulos de órbita y el regreso a pie. Sin errores de scripts o del juego. Registros en `arte_fuente/ajustes_origen_y_marcha/`.

**Límite:** esta revisión no abre ventanas ni reemplaza una inspección visual en movimiento. Los intentos iniciales del nuevo comprobador tuvieron errores de declaración/carga de tipos; se corrigió el comprobador antes de estas pasadas finales, no la lógica del juego para ocultarlos.

## Guardia y ataques: siguiente entrega

Se revisó el enlace actual. `PerfilAnimacionesMeshy` expone `corte_hacha=Attack` y `corte_mandoble=Charged_Slash`, con impacto/carga/recuperación; el asta y otros estilos conservan sus gestos existentes. **No se declara mejorada la guardia o los ataques con esta revisión.** El creador buscará los nuevos clips para trabajar su postura y animación. Al recibirlos se revisarán compatibilidad de rig, hombros/codos/muñecas, contacto de manos, trayectoria del arma y vuelta a guardia, manteniendo el momento del daño. No se necesitan nuevos modelos o generación de créditos para este ajuste.
