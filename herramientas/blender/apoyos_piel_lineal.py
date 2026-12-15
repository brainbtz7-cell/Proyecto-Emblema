"""Muestreo de suelas mediante los mismos pesos lineales del modificador de armadura."""
import numpy as np

class MuestreadorApoyos:
    def __init__(self,rig,malla,regiones):
        assert all(m.type=='ARMATURE' for m in malla.modifiers), 'El muestreo requiere sólo armadura'
        assert not any(m.use_deform_preserve_volume for m in malla.modifiers), 'No admite piel dual quaternion'
        self.rig=rig;self.malla=malla;self.regiones={}
        self.huesos={g.index:rig.data.bones.get(g.name) for g in malla.vertex_groups}
        for nombre,indices in regiones.items():
            puntos=np.array([list(malla.data.vertices[i].co)+[1.] for i in indices],dtype=np.float64)
            pesos={}
            total=np.zeros(len(indices))
            for fila,indice in enumerate(indices):
                for grupo in malla.data.vertices[indice].groups:
                    if self.huesos.get(grupo.group) is None:continue
                    if grupo.group not in pesos:pesos[grupo.group]=np.zeros(len(indices))
                    pesos[grupo.group][fila]=grupo.weight
                    total[fila]+=grupo.weight
            for grupo in pesos:pesos[grupo]/=np.maximum(total,.000001)
            self.regiones[nombre]=(puntos,pesos)
        self.inversas={i:b.matrix_local.inverted() for i,b in self.huesos.items() if b is not None}

    def alturas(self):
        base=self.rig.matrix_world.inverted()@self.malla.matrix_world
        filas={i:np.array((self.rig.matrix_world@self.rig.pose.bones[self.huesos[i].name].matrix@inversa@base)[2],dtype=np.float64)
               for i,inversa in self.inversas.items()}
        salida={}
        for nombre,(puntos,pesos) in self.regiones.items():
            z=np.zeros(len(puntos))
            for grupo,peso in pesos.items():z+=np.sum(puntos*filas[grupo],axis=1)*peso
            salida[nombre]=float(np.min(z))
        return salida
