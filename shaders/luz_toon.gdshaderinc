// Cuatro bandas conservan el acabado pintado y describen mejor los volúmenes.
const float UMBRAL_MEDIA_LUZ = 0.03;
const float UMBRAL_LUZ_PLENA = 0.48;
const float UMBRAL_BRILLO = 0.92;

void light() {
	float incidencia = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float banda = 0.40 * step(UMBRAL_MEDIA_LUZ, incidencia)
		+ 0.33 * step(UMBRAL_LUZ_PLENA, incidencia) + 0.27 * step(UMBRAL_BRILLO, incidencia);
	DIFFUSE_LIGHT += banda * LIGHT_COLOR / PI;
}
