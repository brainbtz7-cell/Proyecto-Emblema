"""Escenas editables del plano. No abre Godot ni modifica la aventura."""
import json
from pathlib import Path

RAIZ=Path(__file__).resolve().parents[2]

def generar():
    datos=json.loads((RAIZ/'mundo/riscabruna_ciudad/distribucion.json').read_text(encoding='utf8'))
    destino=RAIZ/'mundo/riscabruna_ciudad/solares'
    destino.mkdir(parents=True,exist_ok=True)
    for letra,nombre in [('A','carga_y_oficios'),('B','canteros_y_anclajes')]:
        filas=[e for e in datos['edificios'] if e['id'].startswith(letra)]
        lineas=['[gd_scene load_steps=16 format=3]',
                '[ext_resource type="Script" path="res://mundo/riscabruna_ciudad/edificio_urbano.gd" id="edificio"]']
        for e in filas:lineas.append(f'[ext_resource type="PackedScene" path="{e["modelo"]}" id="{e["id"]}"]')
        lineas.append('[node name="Edificios" type="Node3D"]')
        for e in filas:
            x,z,w,d=e['rect'];clave=e['id']
            lineas.extend([f'[node name="{clave}" type="Node3D" parent="."]',
                f'position = Vector3({x+w/2},1.25,{z+d/2})',f'rotation = Vector3(0,{e["giro"]},0)',
                'script = ExtResource("edificio")','ficha = '+json.dumps(e,ensure_ascii=False),
                f'[node name="ModeloIndividual" parent="{clave}" instance=ExtResource("{clave}")]'])
        (destino/(nombre+'.tscn')).write_text('\n\n'.join(lineas)+'\n',encoding='utf8')
    print('SOLARES_EDITABLES: 28 edificios en dos escenas')

if __name__=='__main__':generar()
