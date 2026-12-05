"""Pasa a pixel art las texturas exportadas con Material Maker (uno de los repos del reel).

Material Maker exporta texturas grandes y realistas; acá se reducen a 64 x 64 píxeles
con pocos colores para que combinen con el mundo pixelado. Uso, desde la raíz:

    python3 herramientas/pixelar_texturas.py <carpeta_exportada_por_material_maker>

Exportar antes con Material Maker 1.8 (ejemplos rock y grass_with_flowers):
    "Material Maker" --export-material --target Godot -o <carpeta> <ruta>/rock.ptex <ruta>/grass_with_flowers.ptex
"""

import sys
from pathlib import Path

from PIL import Image, ImageEnhance

SALIDA = Path("mundo/praderas/texturas")
# archivo, saturación, cantidad de colores y tono del juego con el que se mezcla.
TEXTURAS = {
    "pradera": ("grass_with_flowers_albedo.png", 0.65, 10, (125, 150, 82)),
    "piedra": ("rock_albedo.png", 0.9, 8, (150, 140, 122)),
}


def pixelar(origen: Path, saturacion: float, colores: int, tono: tuple) -> Image.Image:
    imagen = Image.open(origen).convert("RGB")
    imagen = imagen.resize((64, 64), Image.BOX)
    imagen = ImageEnhance.Color(imagen).enhance(saturacion)
    # Se acerca a la paleta del juego (pasto y roca de Salbruma).
    imagen = Image.blend(imagen, Image.new("RGB", imagen.size, tono), 0.35)
    return imagen.quantize(colors=colores, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")


def main() -> None:
    carpeta = Path(sys.argv[1])
    SALIDA.mkdir(parents=True, exist_ok=True)
    for nombre, (archivo, saturacion, colores, tono) in TEXTURAS.items():
        pixelar(carpeta / archivo, saturacion, colores, tono).save(SALIDA / f"{nombre}.png")
        print(f"{SALIDA / nombre}.png")


if __name__ == "__main__":
    main()
