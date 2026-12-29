# Cueva, Kharzun y portada · acabado en copia aislada

## Revisión vigente en el juego principal

- Se abre un tramo de la muralla norte para prolongar la bóveda con los módulos de pared recibidos. El lecho de la boca alcanza la calle, el fondo oscuro queda en profundidad y el límite técnico del distrito queda detrás del macizo.
- Vestíbulo, pasaje y santuario usan las mismas piezas y texturas de roca. El revestimiento refuerza la forma del recinto y deja el plano físico original para el personaje. La muestra anterior de Blender queda disponible como referencia.
- La iluminación exterior cede a focos locales en el interior y en la arena. El Marcado lleva su espada durante el diálogo y el combate, unida a su mano derecha. El plano y los hitos de salvación se conservan.
- La revisión de recursos, geometría fuente y rutas se realiza sin abrir Godot. Contrastar el encuadre, el agarre, las sombras y el contraste en movimiento durante la revisión visual de la copia aislada.

## Antecedente de la muestra de Blender

El creador pidió retomar la muestra de Blender, corregir su visibilidad y extender la revisión gráfica a Kharzun. También pidió corrientes intermitentes, tres respiraderos de burbujas y un título menor en la portada. Todo permanece en la copia aislada `codex/ajustes-companeros-20261217`, sobre `0b97fc9`. El juego habitual conserva `a6a5373`; no se cambiaron sus archivos, lanzador o partida. Tampoco se alteró el perfil jugable aislado.

## Resultado y alcance

- **Cámara final:** roca con relieve modelado, bóveda irregular, arena con mapas PBR, masas laterales, grava y algas animadas. Agua/niebla `46392a` y densidad `.017` conservadas. Piso visual a 9 mm del piso físico existente; el contorno, la altura de paso y los puntos de combate no cambian. La decoración ocupa los bordes. Dos fisuras tienen burbujeo tenue.
- **Visibilidad corregida:** el SSAO agregado a la muestra volvía casi negras las superficies en la revisión Vulkan/Forward+ de la RX 580. Se desactivó ese efecto local; no se cambió el perfil pardo del agua ni se alteró la calidad general de otras regiones.
- **Kharzun:** detalle mineral compartido en piedra, arcilla, calzadas, fachadas, gradas e interiores, más aristas modeladas en Blender en los volúmenes principales. Se sustituyen solo las mallas visuales; cuerpos físicos, posiciones, puertas, tamaño de la capital, recorrido, misiones y agua siguen iguales. No hay redistribución urbana.
- **Portada:** corriente de 2,4 segundos, con entrada/salida suave, cada 5 segundos; fuera de esa ventana se detiene la distorsión. La cueva y la oclusión del título usan las mismas coordenadas. Tres grupos de cinco burbujas, en zonas independientes de pantalla, se disparan cada 5, 7 y 8 segundos y se desvanecen. No dependen ya de la máscara de roca. El título usa 700 en lugar de 900 de ancho base, opacidad `.52` y una atenuación cromática para integrarlo al fondo. PNG aprobado íntegro. Menús, nombre y viñetas conservados.
- **Cierre limpio:** un primer montaje con mallas hijas y capas originales desactivadas produjo avisos del renderizador al liberar luces/geometría. Se sustituyó por mallas biseladas en los nodos originales, compartidas por tamaño. La última ejecución gráfica cerró sin esos avisos ni errores.

Es una primera mejora del acabado, no una sustitución completa de los edificios por recursos artísticos definitivos. No se agregó fauna, música, narrativa o contenido de misiones.

## Cómo probar y ajustar

Abrir `C:/Users/Emi/Desktop/Emblema/Probar_Kharzun_Aislado.cmd`. El menú muestra la corriente a partir del segundo 5 y las burbujas a partir de los segundos 5, 7 y 8; la animación pausa al perder foco. Para ver la cueva jugable, continuar el prólogo hasta aceptar el encargo de Antico y usar el acceso E indicado por la brújula. La revisión automatizada prepara ese punto de la historia, sin presentar los duelos anteriores como rejugados.

- `interfaz/menu/ajustes_cueva.gd`: `intervalo_corriente`, `duracion_corriente`, `intervalos_burbujas`, `focos_burbujas`, `burbujas_por_grupo`, `duracion_grupo_burbujas`, `ancho_logo`, `opacidad_logo`.
- `mundo/kharzun/ajustes_kharzun.gd`: `acabado_definido` permite desactivar biseles y mapas de detalle de la capital.
- `mundo/kharzun/cueva/ajustes_cueva.gd`: `muestra_blender` permite desactivar la muestra y recuperar la geometría base visible. No cambia el guardado.
- Fuentes: [cámara final editable](arte_fuente/cueva_muestra_blender/Camara_Final_Cueva.blend) y [bloque de aristas editable](arte_fuente/kharzun_acabado_blender/Bloque_Biselado.blend). Texturas incluidas en Blender.

La cámara final usa unas 20.600 caras triangulares visibles y una colisión simplificada adicional para el borde; el suelo mantiene su colisión aprobada. Seis mapas originales 1024 × 1024 compartidos entre dos familias PBR. El recurso nativo evita una importación global al lanzar. No se hicieron benchmarks de FPS ni se promete una tasa determinada.

## Verificación

[Galería de cámaras reales](arte_fuente/cueva_muestra_blender/revision/index.html) · [evidencia, registros y SHA-256](arte_fuente/cueva_muestra_blender/revision/evidencia.json).

**46 controles gráficos:** portada, corrientes/burbujas, forja exterior e interior, posada, coliseo, desplazamiento físico desde el pasaje a la cámara, lente dentro del recinto, interacción E con El Marcado, tres rondas en el combate actual, resplandor y despertar en la posada. Vida previa, clase, EXP y objetos conservados; movimiento recuperado y guardado real confirmado. Sin errores ni avisos del motor en la ejecución final `visual_v2`; los intentos anteriores se conservan como diagnóstico externo.

**287 controles ligeros, todos sin fallos:** 20 de intervalos/materiales/volúmenes; 82 de portada; 98 de selección, composición, fundidos y recuperación de carga; 58 de geometría y reglas del encuentro; 29 de salvación y recuperación real de guardado. Cada ejecución tuvo perfil temporal y marcador final; no bastó con el código de salida.

## Meshy y pendientes

[Siete prompts de 338–348 caracteres](PROMPTS_MESHY_KHARZUN_Y_CUEVA.md), uno por objeto: pared, bóveda, fachada, pórtico, grada, horno y yunque. Son propuestas para reemplazar formas provisionales, no generaciones realizadas. No se gastaron créditos, no se publicó en GitHub y no se trasladó esta revisión al juego habitual.

**Qué es provisional:** detalle artístico de la cámara y capital, valores de acabado y respiraderos, arquitectura existente y figura geométrica de El Marcado. El personaje definitivo del Marcado, la denuncia de Antico y las viñetas de huida siguen pendientes y no se completaron en este pase.
