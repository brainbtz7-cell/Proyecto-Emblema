"""Extrae copias de trabajo de la entrega; no toca los ZIP ni los GLB originales."""
from pathlib import Path
import zipfile,json,hashlib,shutil
repo=Path(__file__).resolve().parents[1]
originales=repo.parents[1]
base=repo/'arte_fuente/bardo_profeta_krabchio_20261217'
base.mkdir(exist_ok=True)
lista=[]
for nombre,id,carpeta in [('Bardo movimientos.zip','bardo','bardo'),('Laúd remesh.zip','laud','laud_remesh'),('Falso Profeta.zip','profeta','profeta')]:
    ruta=originales/nombre;destino=base/'fuentes'/carpeta;destino.mkdir(parents=True,exist_ok=True)
    vistos=set()
    with zipfile.ZipFile(ruta) as z:
        for entrada in z.infolist():
            if entrada.is_dir():continue
            # Nombres planos: evita superar el límite de rutas de Windows.
            corto=Path(entrada.filename.replace('\\','/')).name
            assert corto not in vistos,('Nombre duplicado en el ZIP',corto)
            vistos.add(corto)
            with z.open(entrada) as f,(destino/corto).open('wb') as g:shutil.copyfileobj(f,g)
    lista.append({'id':id,'archivo':str(ruta),'carpeta_extraida':carpeta,'bytes':ruta.stat().st_size,'sha256':hashlib.file_digest(ruta.open('rb'),'sha256').hexdigest()})
for nombre,id in [('Krabchio.glb','krabchio'),('Krabchio especial.glb','krabchio_especial'),('Krabchio anomalo.glb','krabchio_anomalo'),('Laúd.zip','laud_anterior_referencia')]:
    ruta=originales/nombre
    if not ruta.exists():continue
    lista.append({'id':id,'archivo':str(ruta),'bytes':ruta.stat().st_size,'sha256':hashlib.file_digest(ruta.open('rb'),'sha256').hexdigest()})
(base/'fuentes.json').write_text(json.dumps(lista,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('BPK_FUENTES_PREPARADAS',len(lista))
