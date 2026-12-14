"""Resonancia original y breve para la presencia del menú; solo biblioteca estándar."""
import array
import math
from pathlib import Path
import sys
import wave

FRECUENCIA = 22050
DURACION = 3.2
PARCIALES = ((73.416, .42), (110.124, .24), (146.832, .13), (293.664, .035))


def suavizar(inicio, fin, valor):
    t = min(1.0, max(0.0, (valor - inicio) / (fin - inicio)))
    return t * t * (3.0 - 2.0 * t)


def tono(t, canal):
    if t < 0 or t >= DURACION:
        return 0.0
    envolvente = suavizar(0, .48, t) * math.exp(-.62 * t)
    envolvente *= 1 - suavizar(2.3, DURACION, t)
    senal = sum(peso * math.sin(math.tau * hz * (1 + canal * .0008) * t)
                for hz, peso in PARCIALES)
    return senal * envolvente


def generar(destino):
    muestras = array.array("h")
    for i in range(round(FRECUENCIA * DURACION)):
        t = i / FRECUENCIA
        for canal in (-1, 1):
            valor = tono(t, canal)
            valor += .22 * tono(t - .23 - canal * .004, -canal)
            valor += .10 * tono(t - .41 + canal * .004, canal)
            valor *= 1 - suavizar(DURACION - .30, DURACION, t)
            muestras.append(round(max(-1.0, min(1.0, valor * .55)) * 32767))
    if sys.byteorder != "little":
        muestras.byteswap()
    destino.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(destino), "wb") as archivo:
        archivo.setnchannels(2)
        archivo.setsampwidth(2)
        archivo.setframerate(FRECUENCIA)
        archivo.writeframes(muestras.tobytes())
    print(f"Resonancia original: {destino} · {DURACION} s · sin bucle")


if __name__ == "__main__":
    generar(Path(__file__).resolve().parent.parent / "sonido/voz/resonancia_presencia.wav")
