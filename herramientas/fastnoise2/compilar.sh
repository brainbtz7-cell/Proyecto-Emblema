#!/bin/sh
# Compila y ejecuta el generador de relieve con FastNoise2 (macOS). Desde la raíz del proyecto.
set -e
SDK=herramientas/fastnoise2/sdk
mkdir -p herramientas/fastnoise2/bin
clang -std=c11 -O2 -I"$SDK/include" herramientas/fastnoise2/generar_relieve.c \
	-L"$SDK/lib" -lFastNoise -Wl,-rpath,"@executable_path/../sdk/lib" -o herramientas/fastnoise2/bin/generar_relieve
herramientas/fastnoise2/bin/generar_relieve mundo/praderas/relieve.r32
rm -f mundo/praderas/relieve.r32.pgm.import
