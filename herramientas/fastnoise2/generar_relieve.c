/*
 * Genera el relieve de Praderas de Piedra con FastNoise2 (uno de los repos del reel).
 *
 * Praderas suaves (fractal FBm sobre SuperSimplex, deformado) con afloramientos de
 * piedra escalonados (fractal Ridged + Terrace). Escribe un mapa de alturas de
 * 32 bits (valores de 0 a 1) que Godot carga y le pasa a Terrain3D.
 *
 * Compilar y ejecutar desde la raíz del proyecto (macOS):
 *     sh herramientas/fastnoise2/compilar.sh
 *
 * PROVISIONAL: la forma del relieve es una propuesta; el documento solo dice que
 * Praderas de Piedra tiene 3 etapas y fauna de lagartos acorazados y aves rapaces.
 */
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "FastNoise/FastNoise_C.h"

#define LADO 512
#define SEMILLA 1337

static int buscar_nodo(const char *nombre) {
	for (int i = 0; i < fnGetMetadataCount(); i++)
		if (strcmp(fnGetMetadataName(i), nombre) == 0) return i;
	fprintf(stderr, "No existe el nodo %s\n", nombre);
	exit(1);
}

static void *nodo(const char *nombre) {
	return fnNewFromMetadata(buscar_nodo(nombre), ~0u);
}

static int indice(int (*contar)(int), const char *(*nombre)(int, int), void *n, const char *buscado) {
	int id = fnGetMetadataID(n);
	for (int i = 0; i < contar(id); i++)
		if (strcmp(nombre(id, i), buscado) == 0) return i;
	fprintf(stderr, "El nodo %s no tiene %s\n", fnGetMetadataName(id), buscado);
	exit(1);
}

/* Cada variable es de punto flotante o entera según el nodo: se usa el setter que corresponde. */
static void variable(void *n, const char *nombre, float valor) {
	int i = indice(fnGetMetadataVariableCount, fnGetMetadataVariableName, n, nombre);
	bool flotante = fnGetMetadataVariableType(fnGetMetadataID(n), i) == 0;
	bool hecho = flotante ? fnSetVariableFloat(n, i, valor) : fnSetVariableIntEnum(n, i, (int)valor);
	if (!hecho) { fprintf(stderr, "No se pudo fijar %s\n", nombre); exit(1); }
}

static void fuente(void *n, const char *nombre, void *origen) {
	fnSetNodeLookup(n, indice(fnGetMetadataNodeLookupCount, fnGetMetadataNodeLookupName, n, nombre), origen);
}

static void hibrido(void *n, const char *nombre, float valor) {
	fnSetHybridFloat(n, indice(fnGetMetadataHybridCount, fnGetMetadataHybridName, n, nombre), valor);
}

static void hibrido_nodo(void *n, const char *nombre, void *origen) {
	fnSetHybridNodeLookup(n, indice(fnGetMetadataHybridCount, fnGetMetadataHybridName, n, nombre), origen);
}

int main(int argc, char **argv) {
	const char *salida = argc > 1 ? argv[1] : "mundo/praderas/relieve.r32";

	/* Praderas: ondulaciones amplias y suaves. */
	void *suave = nodo("SuperSimplex");
	variable(suave, "Feature Scale", 140.0f);
	void *praderas = nodo("FractalFBm");
	fuente(praderas, "Source", suave);
	variable(praderas, "Octaves", 4);
	hibrido(praderas, "Gain", 0.45f);
	void *deformada = nodo("DomainWarpGradient");
	fuente(deformada, "Source", praderas);
	variable(deformada, "Feature Scale", 90.0f);
	hibrido(deformada, "Warp Amplitude", 18.0f);

	/* Piedra: crestas que se escalonan en mesetas, solo donde sobresalen. */
	void *base_piedra = nodo("Simplex");
	variable(base_piedra, "Feature Scale", 120.0f);
	variable(base_piedra, "Seed Offset", 7.0f);
	void *crestas = nodo("FractalRidged");
	fuente(crestas, "Source", base_piedra);
	variable(crestas, "Octaves", 3);
	void *solo_altas = nodo("Remap");
	fuente(solo_altas, "Source", crestas);
	hibrido(solo_altas, "From Min", 0.72f);
	hibrido(solo_altas, "From Max", 1.0f);
	hibrido(solo_altas, "To Min", 0.0f);
	hibrido(solo_altas, "To Max", 1.0f);
	variable(solo_altas, "Clamp Output", 1);
	void *mesetas = nodo("Terrace");
	fuente(mesetas, "Source", solo_altas);
	variable(mesetas, "Step Count", 4);
	hibrido(mesetas, "Smoothness", 0.25f);

	/* Altura = praderas * 0,35 + mesetas * 0,7. */
	void *praderas_bajas = nodo("Multiply");
	fuente(praderas_bajas, "LHS", deformada);
	hibrido(praderas_bajas, "RHS", 0.35f);
	void *piedra_alta = nodo("Multiply");
	fuente(piedra_alta, "LHS", mesetas);
	hibrido(piedra_alta, "RHS", 0.7f);
	void *relieve = nodo("Add");
	fuente(relieve, "LHS", praderas_bajas);
	hibrido_nodo(relieve, "RHS", piedra_alta);

	float *alturas = malloc(sizeof(float) * LADO * LADO);
	float extremos[2];
	fnGenUniformGrid2D(relieve, alturas, 0.0f, 0.0f, LADO, LADO, 1.0f, 1.0f, SEMILLA, NULL);
	extremos[0] = extremos[1] = alturas[0];
	for (int i = 1; i < LADO * LADO; i++) {
		if (alturas[i] < extremos[0]) extremos[0] = alturas[i];
		if (alturas[i] > extremos[1]) extremos[1] = alturas[i];
	}

	/* Normaliza a 0..1 y guarda; también una vista previa en PGM. */
	float rango = extremos[1] - extremos[0];
	for (int i = 0; i < LADO * LADO; i++) alturas[i] = (alturas[i] - extremos[0]) / rango;
	FILE *archivo = fopen(salida, "wb");
	if (!archivo) { fprintf(stderr, "No se pudo escribir %s\n", salida); return 1; }
	fwrite(alturas, sizeof(float), LADO * LADO, archivo);
	fclose(archivo);

	char vista[512];
	snprintf(vista, sizeof vista, "%s.pgm", salida);
	FILE *previa = fopen(vista, "wb");
	fprintf(previa, "P5 %d %d 255\n", LADO, LADO);
	for (int i = 0; i < LADO * LADO; i++) fputc((int)(alturas[i] * 255.0f), previa);
	fclose(previa);

	printf("Relieve %dx%d en %s (FastNoise2, valores originales %.3f a %.3f)\n", LADO, LADO, salida, extremos[0], extremos[1]);
	free(alturas);
	return 0;
}
