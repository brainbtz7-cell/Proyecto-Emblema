"""Ajuste facial localizado compartido por los estudios y las copias articuladas."""
import json
from pathlib import Path
from mathutils import Vector

RAIZ = Path(__file__).resolve().parents[2]
CONFIGURACION = RAIZ/'arte_fuente/estudios_klaimyr/ajustes_hocicos.json'
PROPIEDAD = 'ajuste_hocico_salbruma'


def suave(a,b,v):
    t=max(0,min(1,(v-a)/(b-a)))
    return t*t*(3-2*t)


def configuracion(direccion):
    datos=json.loads(CONFIGURACION.read_text(encoding='utf-8'))
    ajustes={k:v for k,v in datos.items() if k not in ['descripcion','por_modelo']}
    ajustes.update(datos.get('por_modelo',{}).get(direccion.p.get('id','bandido_robusto'),{}))
    if not 0 < ajustes['factor_proyeccion'] <= 1:
        raise ValueError('factor_proyeccion debe ser mayor que 0 y menor o igual a 1')
    return ajustes


def altura_original(z,direccion):
    p=direccion.p
    piernas=p.get('piernas',1)
    torso=p.get('torso',1)
    cara=p.get('rostro',[1,1,1])[2]
    base=1.78*piernas
    cuello=base+1.52*torso
    if z<=base:return z/piernas
    if z<=cuello:return 1.78+(z-base)/torso
    return 3.30+(z-cuello)/cara


def transformar(p,direccion,ajustes,invertir=False):
    q=Vector(p)
    z=altura_original(q.z,direccion)
    peso=suave(ajustes['inicio_cuello_z'],ajustes['base_hocico_z'],z)
    peso*=1-suave(ajustes['inicio_orbita_z'],ajustes['fin_orbita_z'],z)
    ancla=direccion.punto(Vector((0,ajustes['raiz_hocico_y'],z))).y
    if q.y>=ancla or peso==0:return q
    escala=1-peso*(1-ajustes['factor_proyeccion'])
    proyeccion=q.y-ancla
    q.y=ancla+(proyeccion/escala if invertir else proyeccion*escala)
    return q


def aplicar(piezas,direccion,raiz=None):
    ajustes=configuracion(direccion)
    modificados=0
    for objeto in piezas:
        if objeto.type!='MESH' or objeto.name.startswith(('Ojo_','Iris_','Pupila_')):continue
        previo=json.loads(objeto.get(PROPIEDAD,'null'))
        if previo==ajustes:continue
        matriz=objeto.matrix_world if raiz is None else raiz.matrix_world.inverted()@objeto.matrix_world
        inversa=matriz.inverted()
        cambios=0
        for vertice in objeto.data.vertices:
            p=matriz@vertice.co
            original=transformar(p,direccion,previo,True) if previo else p
            nuevo=transformar(original,direccion,ajustes)
            if (nuevo-p).length>1e-7:
                vertice.co=inversa@nuevo
                cambios+=1
        objeto.data.update()
        objeto[PROPIEDAD]=json.dumps(ajustes,sort_keys=True)
        modificados+=cambios
    return modificados
