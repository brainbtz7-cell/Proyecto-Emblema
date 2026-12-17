"""Seis patas, pinzas independientes y marcha calibrada para los tres Krabchio."""
import importlib.util,sys,json,hashlib
from pathlib import Path
repo=Path(__file__).resolve().parents[2]
base=repo/'arte_fuente/bardo_profeta_krabchio_20261217'
trabajo=base/'informes_fauna';trabajo.mkdir(exist_ok=True)
sys.argv.append('--trabajo='+str(trabajo))
spec=importlib.util.spec_from_file_location('lote',Path(__file__).with_name('animar_lote_fauna_meshy.py'))
lote=importlib.util.module_from_spec(spec);spec.loader.exec_module(lote)
lote.destino=base/'exportaciones';lote.destino.mkdir(exist_ok=True)
lote.CONFIG.update({
 'krabchio_especial':dict(fuente='Krabchio especial.glb',altura=1.0,especie=2,cabeza='004',cola=None,
    patas=[['032','031','030','029'],['036','035','034','033'],['016','015','014','013'],['028','027','026','025'],['024','023','022','021'],['020','019','018','017']],
    pinzas=['008','012','039'],dedos=['044','045']),
 'krabchio_anomalo':dict(fuente='Krabchio anomalo.glb',altura=1.0,especie=2,cabeza='059',cola=None,
    patas=[['038','037','036','035','034','033','032','031'],['046','045','044','043','042','041','040','039'],['016','015','014','013','012','011','010'],['009','008','007','006','005','004','003'],['030','029','028','027','026','025','024'],['023','022','021','020','019','018','017']],
    pinzas=['052','058'],dedos=['049','055']),
})
for id in ['krabchio','krabchio_especial','krabchio_anomalo']:
    lote.CONFIG[id].update(paso_marcha_relativo=.35,paso_carrera_relativo=.45,usar_cadena_completa=True)
    lote.preparar(id)
    ruta=trabajo/(id+'.json');datos=json.loads(ruta.read_text(encoding='utf-8'))
    datos['velocidad_marcha_referencia']=.35/(.64*datos['clips']['Caminar']['duracion'])
    datos['velocidad_carrera_referencia']=.45/(.48*datos['clips']['Correr']['duracion'])
    datos['maximo_ritmo']=3.2
    datos['zancadas_juego']={'Caminar':.35,'Correr':.45,'apoyo_marcha':.64,'apoyo_carrera':.48}
    ruta.write_text(json.dumps(datos,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
normal=repo/'arte_fuente/lote_fauna_meshy_20261216/informes/krabchio.json'
anterior=json.loads(normal.read_text(encoding='utf-8'))
fuente=repo.parents[1]/'Krabchio.glb'
assert hashlib.file_digest(fuente.open('rb'),'sha256').hexdigest()==anterior['sha256_fuente']
actual=json.loads((trabajo/'krabchio.json').read_text(encoding='utf-8'))
assert anterior['huesos_reposo']==actual['huesos_reposo'],'El rig normal debe conservarse'
print('KRABCHIO_NORMAL_FUENTE_IDENTICA_RIG_CORREGIDO_CONSERVADO',flush=True)
print('KRABCHIO_VARIANTES_FINAL 3',flush=True)
