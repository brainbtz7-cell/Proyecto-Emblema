"""Galería y entrega de las vistas ya separadas; no genera ni modifica ilustraciones."""
from pathlib import Path
import hashlib
import html
import json
import struct
import zipfile

base = Path(__file__).resolve().parent
entregas = base.parents[3] / 'Entregas'
entregas.mkdir(parents=True, exist_ok=True)
archivos = json.loads((base / 'archivos.json').read_text(encoding='utf-8-sig'))
titulos = {'uscita': 'Uscita', 'escarion': 'Escarión', 'krabchio': 'Krabchio',
           'desgarracarnes': 'Desgarracarnes', 'serrabeak': 'Serrabeak · alas hacia atrás',
           'escarion_profundidades': 'Escarión de las Profundidades · adicional'}
assert len(archivos) == 24
for registro in archivos:
    p = base / registro['archivo']
    contenido = p.read_bytes()
    assert contenido[:8] == b'\x89PNG\r\n\x1a\n'
    assert struct.unpack('>II', contenido[16:24]) == (2048, 2048)
    assert hashlib.sha256(contenido).hexdigest() == registro['sha256']
    if registro['especie'] == 'serrabeak':
        assert '_v3' in registro['origen']

secciones = []
for especie, titulo in titulos.items():
    vistas = [r for r in archivos if r['especie'] == especie]
    assert len(vistas) == 4
    figuras = ''.join(f'<figure><a href="{r["archivo"]}" target="_blank"><img loading="lazy" src="{r["archivo"]}" alt="{html.escape(titulo)}: {r["vista"]}"></a><figcaption>{r["vista"].capitalize()} · <a href="{r["archivo"]}" download>PNG individual</a></figcaption></figure>' for r in vistas)
    secciones.append(f'<section id="{especie}"><h2>{html.escape(titulo)}</h2><div class="vistas">{figuras}</div></section>')
navegacion = ' · '.join(f'<a href="#{k}">{html.escape(v)}</a>' for k, v in titulos.items())
galeria = '''<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Salbruma · Fauna para Meshy</title><style>body{font:17px/1.6 system-ui,sans-serif;background:#152128;color:#e8e5db;margin:0;padding:32px}main{max-width:1500px;margin:auto}a{color:#b9dce2}header{max-width:1000px}h1{font-size:34px}section{margin:50px 0}.vistas{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:12px}figure{margin:0;background:#fff;color:#18252a;border-radius:8px;overflow:hidden}img{display:block;width:100%;height:auto}figcaption{padding:12px;font-size:14px}figcaption a{color:#244e64}@media(max-width:900px){.vistas{grid-template-columns:repeat(2,minmax(0,1fr))}}@media(max-width:480px){.vistas{grid-template-columns:1fr}}</style>
<main><header><h1>Fauna de Salbruma</h1><p>24 PNG individuales · 6 criaturas · frente, izquierda, espalda y derecha.</p><p>Prioridad del creador: Uscita → Escarión → Krabchio → Desgarracarnes → Serrabeak. Escarión de las Profundidades queda adicional.</p><p>Cargá las cuatro imágenes de una misma especie. No subas esta galería ni las láminas comparativas a Meshy. Serrabeak conserva sus alas recogidas hacia atrás en todas las vistas. Las imágenes nuevas son adaptaciones para modelado, pendientes de tu revisión final.</p><nav>''' + navegacion + '</nav></header>' + ''.join(secciones) + '</main></html>'
(base / 'galeria.html').write_text(galeria, encoding='utf-8')

fuentes = []
for p in sorted((base / 'fuentes').glob('*.png')):
    fuentes.append({'archivo': str(p.relative_to(base)).replace('\\', '/'), 'sha256': hashlib.sha256(p.read_bytes()).hexdigest()})
procedencia = {'fecha': '2026-12-15', 'herramienta': 'image_gen integrada + separación/encuadre local de láminas',
    'fuentes': fuentes, 'imagenes_entregadas': 24, 'especies': list(titulos),
    'vistas': ['frente', 'izquierda', 'espalda', 'derecha'], 'resolucion_lienzo': [2048,2048],
    'prioridad_creador': ['uscita','escarion','krabchio','desgarracarnes','serrabeak'],
    'generadas_elegidas': 14, 'recortes_elegidos': 10,
    'serrabeak_pose_vigente': 'v3: alas recogidas hacia atrás por instrucción expresa; v1/v2 descartadas',
    'revision_visual': 'Comprobadas las seis comparativas y las imágenes nuevas; identidad y concordancia general, sin garantía de proyección geométrica exacta',
    'modelo_3d_generado': False, 'creditos_meshy_gastados': 0,
    'originales_modificados': False, 'pendiente': 'Valoración del creador y revisión de malla/rig al producir el 3D',
    'guia_meshy': 'https://help.meshy.ai/en/articles/16102789-meshy-multi-view-best-practices-angles-and-images'}
(base / 'procedencia.json').write_text(json.dumps(procedencia, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')

principal = entregas / 'Fauna_Salbruma_Para_Meshy_20261215.zip'
with zipfile.ZipFile(principal, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as z:
    for r in archivos:
        z.write(base / r['archivo'], r['archivo'])
    for nombre in ['LEEME.md', 'galeria.html', 'archivos.json', 'procedencia.json']:
        z.write(base / nombre, nombre)
    for especie in titulos:
        z.write(base / 'revision' / (especie + '.png'), 'revision/' + especie + '.png')
    for origen in sorted({r['origen'] for r in archivos if r['origen'].startswith('generadas/')}):
        nombre = Path(origen).stem + '.txt'
        z.write(base / 'prompts' / nombre, 'prompts/' + nombre)
with zipfile.ZipFile(principal) as z:
    assert z.testzip() is None
    assert len([n for n in z.namelist() if n.startswith('vistas/') and n.endswith('.png')]) == 24

for especie in titulos:
    destino = entregas / ('Fauna_' + especie + '_Meshy_20261215.zip')
    with zipfile.ZipFile(destino, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for r in archivos:
            if r['especie'] == especie:
                z.write(base / r['archivo'], Path(r['archivo']).name)
        z.writestr('LEEME.txt', f'{titulos[especie]}\nCargar solamente los cuatro PNG en una misma generación Multi-View: frente, izquierda, espalda, derecha.\nNo mezclar especies. Fondo blanco, pose neutra. Referencias para revisar antes del rig.\n')
    with zipfile.ZipFile(destino) as z:
        assert z.testzip() is None
        assert len([n for n in z.namelist() if n.endswith('.png')]) == 4
print(json.dumps({'imagenes_verificadas': 24, 'paquete': str(principal), 'bytes': principal.stat().st_size, 'zips_individuales': 6}, ensure_ascii=False))
