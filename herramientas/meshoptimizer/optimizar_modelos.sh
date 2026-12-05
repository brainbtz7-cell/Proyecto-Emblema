#!/bin/sh
# Optimiza los modelos exportados con gltfpack (meshoptimizer, uno de los repos del reel).
# Desde la raíz del proyecto (macOS). Deja una copia más liviana en arte_fuente/personajes/optimizados/:
# reordena vértices para la GPU y simplifica la malla a la mitad (estilo low-poly),
# sin compresión, para que Godot la importe directo.
set -e
ORIGEN=arte_fuente/personajes/exportaciones
DESTINO=arte_fuente/personajes/optimizados
mkdir -p "$DESTINO"
for modelo in "$ORIGEN"/*.glb; do
	nombre=$(basename "$modelo")
	herramientas/meshoptimizer/gltfpack -i "$modelo" -o "$DESTINO/$nombre" -si 0.5 -kn -km -v | tail -2
done
