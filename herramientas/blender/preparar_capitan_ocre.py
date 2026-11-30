"""Copia articulada del jefe ocre 11 para el capitán, con su tridente original."""
import sys, json
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from rig_klaimyr import preparar, RAIZ

if __name__ == '__main__':
    perfil=json.loads((RAIZ/'arte_fuente/estudios_klaimyr/perfiles/jefe_ocre.json').read_text(encoding='utf-8'))
    preparar(RAIZ/'arte_fuente/estudios_klaimyr/catalogo/jefe_ocre/jefe_ocre.blend',
             RAIZ/'arte_fuente/estudios_klaimyr/jefe_ocre_jugable.blend',
             RAIZ/'personajes/modelos/klaimyr/jefe_ocre_jugable.glb',
             'jefe_ocre', 'Jefe Ocre', perfil)
