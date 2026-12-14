# Nuevo protagonista Klaimyr de Meshy
Fecha: 14/12/2026.

## Decisión del creador
Usar el modelo incluido como nuevo protagonista, no limitarse a retargetear sus animaciones al modelo anterior. Confirmación recibida durante la revisión del paquete. Esta decisión sustituye el modelo visual, sin modificar raza, clase, estadísticas, cámara, colisiones, progresión o reglas de combate.

## Paquete inspeccionado
Original intacto: `C:/Users/Emi/Desktop/Emblema/Meshy_AI_Emberclaw_Guardian_20261214_animated_mixamo_60fps_All_animation.zip`.
La ruta facilitada corresponde a este ZIP, no a una carpeta existente.

Inspección estática del FBX binario mediante biblioteca estándar de Python, sin Blender/Godot, ventanas, render, importaciones del motor o partida guardada. Resultado reproducible y herramienta en `arte_fuente/meshy_guardian_20261214/`, excluidos de importación por el .gdignore de arte_fuente. No se evaluó visualmente la deformación, el estilo del ataque ni la calidad del agarre.

- FBX 7400 con un modelo de malla, un material y 28 nodos LimbNode.
- 9.918 vértices y 9.920 polígonos según la estructura FBX. No confundir polígonos con triángulos.
- Cuatro mapas PNG de 4096 × 4096: color, normal, metallic y roughness.
- 12 AnimationStack; sus 3.132 curvas presentan muestreo inicial de 60 FPS, coincidente con la configuración global del archivo.
- Armature y objeto de malla incluyen rotación de -90° en X y escala 100. Normalizar al importar y medir la altura antes de elegir la escala del contenedor; no copiar estos valores al jugador ni modificar su cápsula.
- Esqueleto humanoide Mixamo con manos/pies y nodos terminales. No hay cadena de huesos de cola ni articulación completa independiente de dedos.

## Clips y asignación inicial propuesta
Los destinos son candidatos por el nombre del clip, no validación visual de su contenido. No reutilizar cortes como estocadas.

| Clip FBX | Duración | Uso candidato |
| --- | ---: | --- |
| Running | 0,633 s | Carrera de exploración |
| Walking | 1,033 s | Marcha de exploración |
| Attack | 2,800 s | Ataque pendiente de identificar visualmente |
| Axe_Breathe_and_Look_Around | 11,267 s | Reposo armado con hacha |
| Axe_Spin_Attack | 2,500 s | Giro de hacha, sin cambiar efectos del combate |
| Axe_Stance | 6,100 s | Entrada a guardia de hacha; no asumir bucle |
| Cautious_Crouch_Walk_Forward | 1,133 s | Marcha agachada, con compensación de desplazamiento |
| Charged_Slash | 2,200 s | Corte cargado, confirmar arma y empuñadura |
| Charged_Upward_Slash | 3,167 s | Corte ascendente, confirmar arma y empuñadura |
| Dead | 2,967 s | Derrota/muerte visual; no repetir |
| Double_Blade_Spin | 5,667 s | Giro de dos hojas; no asignar a lanza |
| Draw_and_Shoot_from_Back | 7,833 s | Preparación/disparo de arco; revisar división de fases |

La traslación local inicial y final de Hips prácticamente coincide en Running y Walking. Hay desplazamientos netos en otros clips, especialmente marcha agachada, Axe_Stance y Double_Blade_Spin; neutralizarlos donde el controlador de juego deba conservar el desplazamiento. Estas medidas son del espacio local FBX, no metros del juego. No usar todos los clips como bucles ni inferir continuidad de rotación solamente por las posiciones de Hips.

## Adaptación requerida sobre el juego
El modelo actual usa `jugador/modelos/portavoz_jugable.tscn` y `FiguraPortavoz`. Sus huesos españoles, el reinicio de poses por código y las mallas de armadura dependen del esqueleto anterior. No basta con sustituir el GLB por este FBX.

1. Importar solo este paquete en un proyecto temporal mínimo, sin autoloads o escenas del juego; verificar recursos/nodos/animaciones/transformaciones, sin dibujar ni abrir ventanas. Las cuatro texturas 4K hacen que esta operación pueda consumir CPU y memoria; requiere consultar antes al creador.
2. Preparar un adaptador visual que conserve el contrato FiguraKlaimyr/FiguraPortavoz para exploración, arena y copia del inventario. El AnimationPlayer será dueño de los huesos animados; el código anterior no debe sobrescribirlos cada cuadro.
3. Ajustar marcha/carrera y transiciones según velocidad real sin tocar la física/cámara. Conservar el control del movimiento en Jugador; no sumar el avance del clip a la física.
4. Reubicar armas separadas en las manos; mantener los efectos/tiempos de impacto existentes. Reajustar la segunda mano cuando corresponda. Los clips no definen estadísticas, turnos o daño.
5. Adaptar equipo visible a las nuevas proporciones y rig: la Skin del equipo anterior no es directamente compatible. Preservar ranuras, inventario y bonificaciones; no esconder el fallo de montaje ni dar por ajustadas las piezas sin revisarlas.
6. Cola y dedos: revisar los pesos actuales al importar. El paquete no contiene huesos dedicados de cola; para una cola flexible hará falta una cadena adicional y pesos. No prometer flexibilidad por el mero cambio de malla.
7. Saltar/nadar/reacción al daño/defensa/reposo neutral/estocadas no cuentan con clips independientes identificados. Mantener un recurso visual provisional explícito cuando falte animación; no desactivar esas acciones jugables ni sustituirlas por un ataque inadecuado.
8. Cuando el adaptador y el recurso estén verificados, activar el nuevo protagonista a través de la escena compartida por exploración/combate/inventario, conservando el modelo anterior para volver atrás.

## Estado de esta entrega
Auditoría completada y nuevo modelo confirmado por el creador. Importación y reemplazo jugable pendientes de autorización para la operación puntual de importación; no se abrió debugger, editor, juego ni se hicieron pruebas pesadas. No se importó el ZIP automáticamente dentro de una carpeta de assets para evitar que un editor abierto dispare una importación involuntaria. Sin cambios a archivos de juego o publicación remota.
