"""Dirección por referencia para los estudios Klaimyr; no contiene reglas de combate."""
import bpy,math
from mathutils import Vector


def rgb(hexadecimal):
    valores=[int(hexadecimal[i:i+2],16)/255 for i in (0,2,4)]
    return tuple(v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4 for v in valores)


class Direccion:
    def __init__(self,perfil):
        self.p=perfil
        self.activa=bool(perfil)
    def color(self,clave,defecto):
        return rgb(self.p[clave]) if clave in self.p else defecto
    def material(self,nombre,defecto):
        tabla={'Piel arena':'piel','Vientre y membranas':'vientre','Chaleco de cuero':'cuero','Faja granate':'tela','Crestas oseas':'sombra','Membrana':'aleta','Placas de armadura':'armadura'}
        return self.color(tabla.get(nombre,''),defecto)
    def masa(self,nombre,pos,dim,unir):
        if self.p.get('acabado_portavoz'):
            if nombre in ['Orbita','Ojo_-1','Ojo_1','Iris_-1','Iris_1','Pupila_-1','Pupila_1']:
                dim=(dim[0],dim[1],dim[2]*self.p.get('ojo_apertura',.72))
            rasgos={'Mejilla':((math.copysign(.39,pos[0]),-.27,3.90),(.30,.48,.44)),
                    'Pomulo':((math.copysign(.37,pos[0]),-.40,3.98),(.32,.40,.20)),
                    'Hocico':((0,-.58,3.87),(.88,.67,.32)),
                    'Mandibula':((0,-.44,3.65),(.80,.73,.26)),
                    'Menton':((0,-.53,3.55),(.52,.49,.18))}
            if unir and nombre in rasgos:pos,dim=rasgos[nombre]
        if not self.activa or not unir:return pos,dim
        pos=list(pos);dim=list(dim)
        tipo=self.p['cuerpo']
        tablas={
          'atletico':{'Torax':((0,-.015,2.94),(1.58,1.00,1.13)),'Abdomen':((0,-.08,2.37),(1.15,.83,1.40)),'Vientre':((0,-.15,2.27),(1.02,.71,1.18)),'Pelvis':((0,.025,1.78),(1.22,.86,.83)),'Espalda':((0,.13,2.88),(1.47,.86,1.10)),'Cuello':((0,.015,3.37),(.75,.69,.80))},
          'medio':{'Torax':((0,-.015,2.91),(1.28,.82,1.13)),'Abdomen':((0,-.08,2.37),(1.00,.70,1.40)),'Vientre':((0,-.15,2.25),(.90,.62,1.15)),'Pelvis':((0,.02,1.78),(1.08,.78,.83)),'Espalda':((0,.10,2.86),(1.20,.74,1.07)),'Cuello':((0,.015,3.37),(.67,.62,.80))},
          'delgado':{'Torax':((0,-.005,2.91),(.84,.57,1.13)),'Abdomen':((0,-.03,2.37),(.59,.45,1.40)),'Vientre':((0,-.07,2.25),(.56,.43,1.15)),'Pelvis':((0,.02,1.78),(.78,.61,.83)),'Espalda':((0,.08,2.86),(.82,.53,1.07)),'Cuello':((0,.015,3.37),(.48,.48,.80))},
          'femenino':{'Torax':((0,-.005,2.91),(1.00,.64,1.13)),'Abdomen':((0,-.03,2.37),(.67,.50,1.40)),'Vientre':((0,-.08,2.25),(.65,.48,1.15)),'Pelvis':((0,.02,1.78),(1.10,.72,.83)),'Espalda':((0,.08,2.86),(.95,.59,1.07)),'Cuello':((0,.015,3.37),(.51,.49,.80))},
          'femenino_fino':{'Torax':((0,-.005,2.91),(.90,.57,1.13)),'Abdomen':((0,-.03,2.37),(.59,.46,1.40)),'Vientre':((0,-.07,2.25),(.58,.43,1.15)),'Pelvis':((0,.02,1.78),(1.03,.68,.83)),'Espalda':((0,.08,2.86),(.87,.54,1.07)),'Cuello':((0,.015,3.37),(.47,.47,.80))},
          'pesado':{'Torax':((0,-.04,2.88),(1.70,1.14,1.05)),'Abdomen':((0,-.20,2.35),(1.92,1.43,1.45)),'Vientre':((0,-.40,2.26),(1.73,1.19,1.28)),'Pelvis':((0,.025,1.78),(1.55,1.02,.83)),'Espalda':((0,.17,2.82),(1.55,1.02,1.05))},
          'fornido':{'Torax':((0,-.025,2.93),(1.81,1.12,1.13)),'Abdomen':((0,-.11,2.37),(1.60,1.13,1.43)),'Vientre':((0,-.28,2.26),(1.44,.99,1.24)),'Pelvis':((0,.025,1.78),(1.51,1.00,.83)),'Espalda':((0,.17,2.85),(1.64,1.04,1.08)),'Cuello':((0,.015,3.37),(1.00,.88,.80))}}
        if nombre in tablas.get(tipo,{}):pos,dim=tablas[tipo][nombre]
        elif nombre in ['Hombro','Brazo','Codo','Antebrazo','Muneca','Palma']:
            pos[0]*=self.p['brazos_pos']
            dim[0]*=self.p['brazos_grosor'];dim[1]*=self.p['brazos_grosor']
            if nombre=='Hombro':dim[0]*=1.15
        elif nombre in ['Muslo','Rodilla','Pantorrilla','Tobillo','Pie','Dedo del pie']:
            pos[0]*=self.p['piernas_sep']
            dim[0]*=self.p['piernas_grosor'];dim[1]*=self.p['piernas_grosor']
            if nombre in ['Pie','Dedo del pie']:
                pos[1]*=.85 if self.p['piernas_grosor']<.8 else 1
                dim[1]*=.9 if self.p['piernas_grosor']<.8 else 1
        return pos,dim
    def cola(self,punto):
        p=Vector(punto);l=self.p.get('cola_largo',1)
        p.x*=l;p.y=.30+(p.y-.30)*l
        return p
    def trayecto(self,nombre,puntos,radios,unir):
        if not self.activa:return puntos,radios
        puntos=[Vector(p) for p in puntos];radios=list(radios)
        mano=nombre in ['Dedo','Pulgar','Garra de mano','Garra de pulgar']
        if mano:
            if puntos[0].x<0 and self.p['arma']!='ninguna':
                centro=-1.18
                if 'pulgar' in nombre.lower():
                    puntos=[Vector((centro+.14,-.18,1.85)),Vector((centro+.04,-.34,1.84)),Vector((centro-.05,-.35,1.80))]
                else:
                    dedo=max(-1,min(1,round((abs(puntos[0].x)-1.18)/.115)))
                    z=1.70-dedo*.10
                    puntos=[Vector((centro-.11,-.15,z)),Vector((centro-.10,-.33,z)),Vector((centro+.025,-.37,z-.025))]
                if 'Garra' in nombre:
                    extremo=puntos[-1]
                    puntos=[extremo,extremo+Vector((.04,.035,-.018)),extremo+Vector((.055,.07,-.035))]
            for p in puntos:p.x*=self.p['brazos_pos']
            radios=[r*self.p['brazos_grosor'] for r in radios]
        elif nombre=='Garra del pie':
            for p in puntos:
                p.x*=self.p['piernas_sep']
                if self.p['piernas_grosor']<.8:p.y*=.85
            radios=[r*self.p['piernas_grosor'] for r in radios]
        elif nombre in ['Cola posterior','Lamina dorsal de cola']:
            puntos=[self.cola(p) for p in puntos]
            radios=[r*self.p.get('cola_grosor',1) for r in radios]
        return puntos,radios
    def aleta(self,nombre,raiz,contorno):
        if not self.activa:return raiz,contorno
        raiz=Vector(raiz);contorno=[Vector(p) for p in contorno]
        if nombre.startswith('Aleta de antebrazo'):
            if self.p.get('acabado_portavoz'):
                raiz.z-=self.p.get('aleta_descenso',0)
                for p in contorno:p.z-=self.p.get('aleta_descenso',0)
            origen=raiz.copy();factor=self.p['aleta_brazo']
            raiz.x*=self.p['brazos_pos']
            contorno=[raiz+(p-origen)*factor for p in contorno]
        elif nombre=='Aleta caudal':
            origen=raiz.copy();raiz=self.cola(raiz)
            contorno=[raiz+(self.cola(p)-raiz)*self.p['aleta_escala'] for p in contorno]
        return raiz,contorno
    def extras_piel(self,ctx):
        if not self.activa:return
        if self.p['cuerpo'] in ['medio','delgado','femenino','femenino_fino']:
            for lado in [-1,1]:
                x=lado*.81*self.p['brazos_pos']
                ctx['tubo']('Union escapular',[(lado*.23,0,3.15),(x*.77,0,3.10),(x,0,3.03)],[.17,.17,.16],ctx['PIEL'],12,4,True)
        if self.p['cuerpo'] in ['atletico','fornido']:
            for lado in [-1,1]:
                ctx['ovalo']('Pectoral',(lado*.32,-.40,2.98),(.68,.26,.40),ctx['PIEL'],True)
                if self.p['cuerpo']=='atletico':
                    for z in [2.33,2.55,2.77]:ctx['ovalo']('Abdominal',(lado*.17,-.43,z),(.33,.20,.23),ctx['PIEL'],True)
    def alto(self,z):
        if z<=1.78:return z*self.p.get('piernas',1)
        base=1.78*self.p.get('piernas',1)
        if z<=3.30:return base+(z-1.78)*self.p.get('torso',1)
        return base+1.52*self.p.get('torso',1)+(z-3.30)*self.p.get('rostro',[1,1,1])[2]
    def punto(self,punto,anatomia=False):
        p=Vector(punto)
        t=max(0,min(1,(p.z-3.28)/.34));t=t*t*(3-2*t)
        ancho,largo,_=self.p.get('rostro',[1,1,1])
        p.x*=1+(ancho-1)*t
        # Ajuste facial independiente: no estrecha armas, ropa ni el cuerpo.
        if anatomia:
            p.x*=1+(self.p.get('ancho_cara',1)-1)*t
            mandibula=max(0,min(1,(4.08-punto.z)/.58))*t
            p.x*=1-self.p.get('triangulo_cara',0)*mandibula
            # Afinar el frente del hocico sin juntar ojos ni comprimir el cráneo.
            frente=max(0,min(1,(-punto.y-.52)/.40))
            frente=frente*frente*(3-2*frente)
            p.x*=1+(self.p.get('ancho_hocico',1)-1)*frente*t
        if p.y<-.35:
            p.y+=((p.y+.35)*(largo-1))*t
            p.x*=1-self.p.get('punta_hocico',0)*t*max(0,min(1,(-p.y-.55)/.55))
        p.z=self.alto(p.z)
        return p
    def finalizar(self,ctx):
        if not self.activa:return
        anatomia,ropa=ctx['ANATOMIA'],ctx['ROPA']
        # La forma de la cresta responde a la referencia; no se recolorean los tres cuernos robustos.
        if self.p['cresta']!='corta':
            for o in list(anatomia):
                if o.name.startswith('Cresta craneal'):
                    anatomia.remove(o);bpy.data.objects.remove(o,do_unlink=True)
            largo=.95 if self.p['cresta']=='larga' else .65
            if self.p['cresta']=='corona':
                for i in range(9):
                    a=-math.pi*.52+i*math.pi*1.04/8
                    raiz=Vector((math.sin(a)*.32,.015,4.03+math.cos(a)*.26))
                    punta=Vector((math.sin(a)*.61,.25,4.03+math.cos(a)*.63))
                    o=ctx['tubo']('Corona cefalica',[raiz,raiz.lerp(punta,.6)+Vector((0,-.02,.03)),punta],[.11,.075,.002],ctx['material']('Corona osea',self.color('piel',(.5,.2,.05)),.75),12,5)
                    anatomia.append(o)
                largo=.48
            for lado in [-1,1]:
                for i in range(4):
                    raiz=Vector((lado*(.18+i*.025),.12+i*.08,4.30-i*.19))
                    objeto=ctx['tubo']('Cresta barrida',[raiz,raiz+Vector((lado*.09,.25,.14)),raiz+Vector((lado*.12,largo,.22-i*.035))],[.115,.09,.003],ctx['CRESTA'],12,6)
                    for v in objeto.data.vertices:v.co.x=raiz.x+(v.co.x-raiz.x)*.48
                    anatomia.append(objeto)
        self.equipo(ctx)
        # Morfología por regiones: piernas, torso y rostro conservan transiciones continuas.
        for o in anatomia+ropa:
            matriz=o.matrix_world.copy();inversa=matriz.inverted()
            for v in o.data.vertices:v.co=inversa@self.punto(matriz@v.co,o in anatomia)
            o.data.update()
    def equipo(self,ctx):
        ropa=ctx['ROPA'];cuero,tela,metal=ctx['CUERO'],ctx['TELA'],ctx['METAL']
        armadura=ctx['material']('Placas de armadura',(.17,.16,.14),.65,.35)
        acero=ctx['material']('Acero de arma',(.30,.34,.36),.38,.75)
        bvh=ctx['bvh'];apoyo=ctx['apoyo'];sup=ctx['superficie'];curva=ctx['curva'];tubo=ctx['tubo']
        tipo=self.p['ropa']
        if tipo in ['tirante','jefe','banda']:
            for o in list(ropa):
                if 'chaleco' in o.name.lower():ropa.remove(o);bpy.data.objects.remove(o,do_unlink=True)
            if tipo in ['tirante','jefe']:
                vertices=[]
                for j in range(19):
                    t=j/18;z=2.20+t*1.10;x=(-.48+t*1.05)*self.p.get('lado_tirante',1)
                    for dx in [-.09,.09]:
                        p,n,_,_=bvh.ray_cast(Vector((x+dx,-2,z)),Vector((0,1,0)),4)
                        vertices.append(tuple(p+n*.055 if p is not None else Vector((x+dx,-.5,z))))
                ropa.append(sup('Tahalí diagonal',vertices,[(j*2,j*2+1,j*2+3,j*2+2) for j in range(18)],cuero,.035,1))
                x=.40*self.p.get('lado_tirante',1)
                p,n,_,_=bvh.ray_cast(Vector((x,-2,3.12)),Vector((0,1,0)),4)
                p=p+n*.09 if p is not None else Vector((x,-.5,3.12))
                ropa.append(curva('Hebilla tahalí',[p+Vector((-.09,0,-.08)),p+Vector((.09,0,-.08)),p+Vector((.09,0,.08)),p+Vector((-.09,0,.08)),p+Vector((-.09,0,-.08))],.015,metal))
            else:
                cuerpo=ctx['cuerpo'];vertices=[];caras=[];usados={}
                limite=.48 if self.p['cuerpo']=='femenino' else .44
                for cara in cuerpo.data.polygons:
                    x,y,z=cara.center
                    if not (2.88<z<3.14 and abs(x)<limite):continue
                    indices=[]
                    for indice in cara.vertices:
                        if indice not in usados:
                            v=cuerpo.data.vertices[indice];usados[indice]=len(vertices);vertices.append(tuple(v.co+v.normal*.045))
                        indices.append(usados[indice])
                    caras.append(tuple(indices))
                ropa.append(sup('Banda pectoral',vertices,caras,cuero,.03,1))
                for lado in [-1,1]:
                    vertices=[]
                    for j in range(7):
                        z=3.08+j*.035;x=lado*(.27+j*.013)
                        for dx in [-.026,.026]:
                            p,n,_,_=bvh.ray_cast(Vector((x+dx,-2,z)),Vector((0,1,0)),4)
                            vertices.append(tuple(p+n*.045 if p is not None else Vector((x+dx,-.3,z))))
                    ropa.append(sup('Tirante pectoral',vertices,[(j*2,j*2+1,j*2+3,j*2+2) for j in range(6)],cuero,.02,1))
        if self.p['hombrera']:
            cuerpo=ctx['cuerpo'];limite=.53*self.p['brazos_pos']
            for fila,(bajo,alto) in enumerate([(3.03,3.39),(2.88,3.18),(2.71,3.01)]):
                vertices=[];caras=[];usados={}
                for cara in cuerpo.data.polygons:
                    x,y,z=cara.center
                    if not (x>limite and bajo<z<alto):continue
                    indices=[]
                    for indice in cara.vertices:
                        if indice not in usados:
                            v=cuerpo.data.vertices[indice];usados[indice]=len(vertices)
                            vertices.append(tuple(v.co+v.normal*(.065+fila*.02)))
                        indices.append(usados[indice])
                    caras.append(tuple(indices))
                ropa.append(sup('Hombrera laminada',vertices,caras,armadura,.04,1))
        if self.p['prenda_inferior']=='pantalon':
            for o in list(ropa):
                if o.name=='Pano frontal':ropa.remove(o);bpy.data.objects.remove(o,do_unlink=True)
            for lado in [-1,1]:
                vertices=[];cx=lado*.56*self.p['piernas_sep']
                for j in range(9):
                    z=1.94-j*.125
                    for i in range(25):
                        a=math.tau*i/24;d=Vector((math.sin(a),-math.cos(a),0))
                        origen=Vector((cx,.02,z));p,n,_,_=bvh.ray_cast(origen,d,1.2)
                        p=(p+n*.05) if p is not None else origen+d*.32
                        vertices.append(tuple(p))
                caras=[]
                for j in range(8):
                    for i in range(24):
                        n=j*25+i;caras.append((n,n+1,n+26,n+25))
                ropa.append(sup('Pantalon rasgado',vertices,caras,tela,.025,1))
        if tipo=='jefe':
            vertices=[]
            for z in [3.17,3.34]:
                for i in range(33):vertices.append(tuple(apoyo(math.tau*i/32,z,.06)))
            ropa.append(sup('Pañuelo rojo de cuello',vertices,[(i,i+1,i+34,i+33) for i in range(32)],ctx['material']('Pañuelo rojo',(.22,.025,.03)),.02,1))
        if self.p['tipo']=='portavoz':
            for lado in [-1,1]:
                for j in range(3):
                    z=1.89+j*.062;r=(.17+j*.012)*self.p['brazos_grosor'];x=lado*1.17*self.p['brazos_pos']
                    puntos=[(x+r*math.cos(math.tau*i/24),-.14+r*math.sin(math.tau*i/24),z) for i in range(25)]
                    ropa.append(curva('Venda de muneca',puntos,.022,ctx['CREMA']))
                    z=.38+j*.085;r=(.20+j*.014)*self.p['piernas_grosor'];x=lado*.68*self.p['piernas_sep']
                    puntos=[(x+r*math.cos(math.tau*i/24),-.02+r*math.sin(math.tau*i/24),z) for i in range(25)]
                    ropa.append(curva('Venda de tobillo',puntos,.025,ctx['CREMA']))
        arma=self.p['arma']
        if arma=='ninguna':return
        x=-1.18*self.p['brazos_pos'];y=-.29
        madera=ctx['material']('Asta de madera',(.065,.038,.019),.85)
        if arma=='tridente':
            ropa.append(tubo('Asta del tridente',[(x,y,.07),(x,y,2.3),(x,y,4.02)],[.035,.035,.03],madera,12,2))
            ropa.append(tubo('Cruz del tridente',[(x-.25,y,3.97),(x,y,3.91),(x+.25,y,3.97)],[.034,.04,.034],acero,12,3))
            for i in [-1,0,1]:
                a=x+i*.23
                ropa.append(tubo('Diente del tridente',[(a,y,3.94),(a+i*.04,y,4.25),(a+i*.06,y,4.58+(.12 if i==0 else 0))],[.040,.045,.001],acero,12,4))
        else:
            ropa.append(tubo('Agarre de espada',[(x,y,1.98),(x,y,1.49)],[.045,.045],madera,12,3))
            ropa.append(tubo('Guarda de espada',[(x-.22,y,1.50),(x,y,1.48),(x+.22,y,1.50)],[.025,.035,.025],acero,12,3))
            a=Vector((x,y,1.45));b=Vector((x-.40,y-.08,.16));e=(b-a).normalized();ancho=Vector((e.z,0,-e.x));fondo=Vector((0,.025,0))
            puntos=[]
            for t,w in [(0,.105),(.7,.077),(1,.001)]:
                c=a.lerp(b,t)
                puntos.extend([tuple(c+ancho*w),tuple(c+fondo),tuple(c-ancho*w),tuple(c-fondo)])
            caras=[]
            for j in range(2):
                for i in range(4):caras.append((j*4+i,j*4+(i+1)%4,(j+1)*4+(i+1)%4,(j+1)*4+i))
            caras.extend([(3,2,1,0),(8,9,10,11)])
            ropa.append(sup('Hoja de espada',puntos,caras,acero,0,0))
