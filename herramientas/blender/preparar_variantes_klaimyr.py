"""Prepara las diez variantes restantes desde sus estudios; no reconstruye las ya jugables."""
import sys,json
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from rig_klaimyr import preparar,RAIZ

def ejecutar():
    catalogo=json.loads((RAIZ/'personajes/modelos/klaimyr/catalogo/catalogo.json').read_text(encoding='utf-8'))
    destino=RAIZ/'arte_fuente/estudios_klaimyr/variantes_jugables'
    modelos=RAIZ/'personajes/modelos/klaimyr/variantes_jugables'
    destino.mkdir(exist_ok=True);modelos.mkdir(exist_ok=True)
    seleccion=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    for dato in catalogo:
        ident=dato['id']
        if ident in ['bandido_robusto','jefe_ocre','portavoz_klaimyr']:continue
        if seleccion and ident not in seleccion:continue
        perfil=json.loads((RAIZ/dato['perfil'].removeprefix('res://')).read_text(encoding='utf-8'))
        preparar(RAIZ/dato['nativo'].removeprefix('res://'),destino/(ident+'.blend'),
            modelos/(ident+'.glb'),ident,dato['nombre'],perfil)
    print('VARIANTES_KLAIMYR_PREPARADAS',flush=True)

if __name__=='__main__':ejecutar()
