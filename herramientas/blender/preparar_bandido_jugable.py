"""Deriva el robusto aprobado usando el preparador compartido de Klaimyr."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from rig_klaimyr import preparar, RAIZ

if __name__ == '__main__':
    preparar(RAIZ/'arte_fuente/estudios_klaimyr/bandido_robusto_estudio.blend',
             RAIZ/'arte_fuente/estudios_klaimyr/bandido_robusto_jugable.blend',
             RAIZ/'personajes/modelos/klaimyr/bandido_robusto_jugable.glb',
             'BandidoRobusto_Estudio', 'Bandido Robusto')
