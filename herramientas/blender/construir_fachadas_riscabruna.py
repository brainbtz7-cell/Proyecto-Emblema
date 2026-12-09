"""Familias de fachadas originales de estudio. Blender --background --python este_archivo.

Metros, frente -Y en Blender / +Z en Godot. No modifica la ciudad de aventura.
Las proporciones son de muestra: se ajustarán a las huellas del plano aprobado.
"""
import bpy
import bmesh
import math
import random
import json
import struct
import zlib
from pathlib import Path
from mathutils import Vector

RAIZ = Path(__file__).resolve().parents[2]
FUENTE = RAIZ / 'arte_fuente/riscabruna_romana'
SALIDA = RAIZ / 'mundo/riscabruna_muestra/modelos'
FUENTE.mkdir(parents=True, exist_ok=True)
SALIDA.mkdir(parents=True, exist_ok=True)
AZAR = random.Random(9122026)
CONFIGURACION = {
    'ViviendaCantera': {'familia':'vivienda','color':'marfil','ancho':8.4,'fondo':6.6,'muro':4.25,'subida_techo':2.0},
    'TallerDePiedra': {'familia':'taller','color':'marfil','ancho':11.2,'fondo':8.0,'muro':4.1,'subida_techo':1.9},
    'CasaCivica': {'familia':'civico','color':'marfil','ancho':14.0,'fondo':9.0,'muro':5.35,'subida_techo':2.3},
    'ViviendaDeDosPlantas': {'familia':'vivienda','color':'ocre','pisos':2,'ancho':7.4,'fondo':7.0,'muro':6.6,'subida_techo':1.85},
    'TallerBajo': {'familia':'taller','color':'terracota','ancho':12.6,'fondo':7.2,'muro':3.55,'subida_techo':1.35,'radio_puerta':1.4,'arranque_puerta':1.72},
    'ArchivoDeTerraza': {'familia':'civico','color':'salvia','pisos':2,'ancho':10.4,'fondo':8.5,'muro':7.4,'subida_techo':1.65},
}
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)


def lineal(c):
    return c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4


def textura(nombre, hexcolor, tipo):
    base = [int(hexcolor[i:i+2], 16) / 255 for i in (0, 2, 4)]
    lado = 256
    pixeles = bytearray()
    for y in range(lado):
        pixeles.append(0)
        for x in range(lado):
            v = .004 * math.sin(x*.13 + math.sin(y*.07)*2) + .003 * math.cos(y*.16)
            v += AZAR.uniform(-.008, .008)
            if tipo == 'madera':
                v += .025 * math.sin(x*.4 + math.sin(y*.032)*1.6)
            elif tipo == 'piedra':
                v += .004 * math.sin(x*.035+y*.055)
            elif tipo == 'teja':
                v += .006 * math.sin(x*.22+y*.08)
            pixeles.extend([round(max(0,min(1,c+v))*255) for c in base]+[255])
    # PNG sRGB explícito: evita una segunda conversión de color al exportar el GLB.
    def bloque(tipo, datos):
        return struct.pack('>I',len(datos))+tipo+datos+struct.pack('>I',zlib.crc32(tipo+datos)&0xffffffff)
    ruta = FUENTE / f'{nombre}.png'
    ruta.write_bytes(b'\x89PNG\r\n\x1a\n'+bloque(b'IHDR',struct.pack('>IIBBBBB',lado,lado,8,6,0,0,0))+
                     bloque(b'sRGB',b'\x00')+bloque(b'IDAT',zlib.compress(pixeles,9))+bloque(b'IEND',b''))
    imagen = bpy.data.images.load(str(ruta),check_existing=False)
    imagen.pack()
    return imagen


MATERIALES = []


def material(nombre, color, tipo=None, metal=0):
    m = bpy.data.materials.new(nombre)
    m.use_nodes = True
    n = m.node_tree.nodes.get('Principled BSDF')
    c = [lineal(int(color[i:i+2], 16)/255) for i in (0, 2, 4)]
    m.diffuse_color = (*c, 1)
    n.inputs['Base Color'].default_value = m.diffuse_color
    n.inputs['Roughness'].default_value = .88 if not metal else .65
    n.inputs['Metallic'].default_value = metal
    if tipo:
        t = m.node_tree.nodes.new('ShaderNodeTexImage')
        t.image = textura(nombre, color, tipo)
        m.node_tree.links.new(t.outputs['Color'], n.inputs['Base Color'])
    MATERIALES.append(m)
    return len(MATERIALES)-1


REVOQUE = material('Revoque_marfil', 'd9cdb4', 'revoque')
PIEDRA = material('Caliza_calida', 'afa48d', 'piedra')
CLARA = material('Piedra_tallada', 'c7baa0', 'piedra')
OSCURA = material('Piedra_de_cimiento', '787870', 'piedra')
MADERA = material('Madera_oscura', '62513c', 'madera')
MADERA_CLARA = material('Madera_cortada', '8e7150', 'madera')
TEJA = material('Teja_terracota', 'a3684d', 'teja')
TEJA_CLARA = material('Teja_luz', 'aa7053')
TEJA_OSCURA = material('Teja_sombra', '9c634a')
HIERRO = material('Hierro', '414440', metal=.5)
SOMBRA = material('Sombra_interior', '373b37')
LINO = material('Lino_crudo', 'd3c2a0')
TELA = material('Tela_verde_mineral', '5a6a5e')
CERAMICA = material('Ceramica', 'a57c59')
PALETA_REVOQUES = {
    'marfil': REVOQUE,
    'ocre': material('Revoque_ocre_suave','c8a66d','revoque'),
    'terracota': material('Revoque_terracota_apagado','b8826c','revoque'),
    'salvia': material('Revoque_gris_salvia','9cae9e','revoque'),
}


class Malla:
    def __init__(self):
        self.vertices, self.caras, self.materiales = [], [], []

    def cara(self, puntos, mat):
        inicio = len(self.vertices)
        self.vertices.extend(puntos)
        self.caras.append(tuple(range(inicio, inicio+len(puntos))))
        self.materiales.append(mat)

    def prisma(self, contorno, y, fondo, mat):
        a = [(x,y-fondo/2,z) for x,z in contorno]
        b = [(x,y+fondo/2,z) for x,z in contorno]
        self.cara(list(reversed(a)),mat)
        self.cara(b,mat)
        for i in range(len(a)):
            j = (i+1)%len(a)
            self.cara([a[i],b[i],b[j],a[j]],mat)

    def caja(self, centro, tamano, mat):
        x,y,z = centro
        a,b,c = [v/2 for v in tamano]
        self.prisma([(x-a,z-c),(x+a,z-c),(x+a,z+c),(x-a,z+c)],y,2*b,mat)

    def palo(self, a, b, radio, mat, r2=None, lados=12):
        a,b = Vector(a),Vector(b)
        eje = (b-a).normalized()
        u = eje.cross(Vector((0,1,0)))
        if u.length < .01: u = eje.cross(Vector((1,0,0)))
        u.normalize()
        v = eje.cross(u)
        anillos = [[p+(u*math.cos(i*math.tau/lados)+v*math.sin(i*math.tau/lados))*r
                    for i in range(lados)] for p,r in [(a,radio),(b,radio if r2 is None else r2)]]
        for i in range(lados):
            j = (i+1)%lados
            self.cara([anillos[0][i],anillos[0][j],anillos[1][j],anillos[1][i]],mat)
        self.cara(list(reversed(anillos[0])),mat)
        self.cara(anillos[1],mat)

    def objeto(self, nombre, padre, bisel=0):
        mesh = bpy.data.meshes.new(nombre)
        mesh.from_pydata(self.vertices, [], self.caras)
        mesh.update()
        for m in MATERIALES: mesh.materials.append(m)
        for i,p in enumerate(mesh.polygons): p.material_index = self.materiales[i]
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        bm.to_mesh(mesh)
        bm.free()
        uv = mesh.uv_layers.new(name='UVMap')
        for p in mesh.polygons:
            normal = p.normal
            ejes = (0,2) if abs(normal.y)>.7 else ((1,2) if abs(normal.x)>.7 else (0,1))
            for indice in p.loop_indices:
                co = mesh.vertices[mesh.loops[indice].vertex_index].co
                uv.data[indice].uv = (co[ejes[0]]*.65,co[ejes[1]]*.65)
        o = bpy.data.objects.new(nombre, mesh)
        bpy.context.collection.objects.link(o)
        o.parent = padre
        if bisel:
            mod = o.modifiers.new('Cantos_suaves', 'BEVEL')
            mod.width = bisel
            mod.segments = 2
            mod.limit_method = 'ANGLE'
            mod.angle_limit = .7
        return o


def raiz(nombre):
    o = bpy.data.objects.new(nombre,None)
    bpy.context.collection.objects.link(o)
    return o


def arco(m, x, y, arranque, radio, espesor=.23, fondo=.36, mat=CLARA):
    for i in range(13):
        a,b = i*math.pi/13+.008,(i+1)*math.pi/13-.008
        puntos = [(x+r*math.cos(t),arranque+r*math.sin(t))
                  for r,t in [(radio,a),(radio,b),(radio+espesor,b),(radio+espesor,a)]]
        m.prisma(puntos,y,fondo,mat)


def muro_puerta(m, ancho, y, alto, radio, arranque):
    base=.36
    lateral = ancho/2-radio
    for s in [-1,1]:
        m.caja((s*(radio+lateral/2),y,(alto+base)/2),(lateral,.34,alto-base),REVOQUE)
    for i in range(24):
        a,b = -radio+2*radio*i/24,-radio+2*radio*(i+1)/24
        za = arranque+math.sqrt(max(0,radio**2-a*a))
        zb = arranque+math.sqrt(max(0,radio**2-b*b))
        m.prisma([(a,za),(b,zb),(b,alto),(a,alto)],y,.34,REVOQUE)


def puerta(m,x,y,ancho,alto):
    # Hoja detrás del hueco real; herrajes fuera del plano de madera.
    for i in range(8):
        u = x-ancho/2+(i+.5)*ancho/8
        m.caja((u,y,alto/2+.36),(ancho/8-.015,.12,alto),MADERA if i%2 else MADERA_CLARA)
    for z in [.7,alto*.68]:m.caja((x,y-.08,z),(ancho*.94,.055,.10),HIERRO)
    for u in [-.15,.15]:m.palo((x+u,y-.12,1.3),(x+u,y-.12,1.48),.027,HIERRO,lados=8)


def ventana(m,x,y,z,ancho=1.25):
    m.caja((x,y-.027,z),(ancho,.04,1.25),SOMBRA)
    for s in [-1,1]:
        m.caja((x+s*(ancho/2+.055),y-.095,z),(.13,.22,1.52),CLARA)
        m.caja((x+s*(ancho/4+.03),y-.16,z),(ancho/2-.045,.10,1.13),MADERA)
        for dz in [-.33,.33]:m.caja((x+s*ancho/4,y-.23,z+dz),(ancho/2-.10,.05,.055),MADERA_CLARA)
    m.caja((x,y-.12,z+.69),(ancho+.3,.29,.13),CLARA)
    m.caja((x,y-.15,z-.69),(ancho+.4,.38,.15),CLARA)


def cimentar(m,w,d):
    m.caja((0,0,.15),(w+.45,d+.45,.30),OSCURA)
    for y in [-d/2,d/2]:
        for i in range(math.ceil(w/.85)):
            n=math.ceil(w/.85)
            m.caja((-w/2+(i+.5)*w/n,y,.45),(w/n-.025,.40,.34),PIEDRA)
    for x in [-w/2,w/2]:
        for i in range(math.ceil(d/.85)):
            n=math.ceil(d/.85)
            m.caja((x,-d/2+(i+.5)*d/n,.45),(.40,d/n-.025,.34),PIEDRA)


def esquinas(m,w,d,h):
    for x in [-w/2,w/2]:
        for y in [-d/2,d/2]:
            for i in range(int((h-.6)/.40)):
                m.caja((x,y,.78+i*.4),(.46,.46,.37),PIEDRA if i%3 else CLARA)
    for y in [-d/2,d/2]:m.caja((0,y,h-.06),(w+.38,.48,.22),CLARA)


def techo(m,w,d,h,subida):
    w+=.85;d+=.85
    for s in [-1,1]:
        faldon(m,-w/2,w/2,0,s*d/2,h+subida-.035,h-.035,MADERA)
        # Faldones con tejas planas y cobijas curvas modeladas, reunidas en una malla.
        ncol=math.ceil(w/.42);nfil=math.ceil((d/2)/.48)
        for fila in range(nfil):
            v0=fila/nfil;v1=min(1,(fila+1.1)/nfil)
            y0=s*v0*d/2;y1=s*v1*d/2
            z0=h+subida*(1-v0)+fila*.003;z1=h+subida*(1-v1)+fila*.003
            for col in range(ncol):
                x0=-w/2+col*w/ncol;x1=x0+w/ncol-.012
                mat=AZAR.choice([TEJA]*12+[TEJA_CLARA,TEJA_OSCURA])
                m.cara([(x0,y0,z0),(x1,y0,z0),(x1,y1,z1),(x0,y1,z1)],mat)
                for j in range(6):
                    a=j*math.pi/6;b=(j+1)*math.pi/6
                    r=.065
                    m.cara([(x0+r*math.cos(a),y0,z0+r*math.sin(a)+.018),
                            (x0+r*math.cos(b),y0,z0+r*math.sin(b)+.018),
                            (x0+r*math.cos(b),y1,z1+r*math.sin(b)+.018),
                            (x0+r*math.cos(a),y1,z1+r*math.sin(a)+.018)],mat)
        for x in [-w/2,w/2]:
            m.cara([(x,0,h+subida-.06),(x,s*d/2,h-.06),(x,s*d/2,h-.23),(x,0,h+subida-.23)],MADERA)
        m.caja((0,s*d/2,h-.10),(w,.16,.18),MADERA)
    # Frontones macizos cierran los extremos de la cubierta.
    for x in [-w/2+.35,w/2-.35]:
        m.cara([(x,-d/2+.25,h-.03),(x,d/2-.25,h-.03),(x,0,h+subida-.12)],REVOQUE)
    for i in range(math.ceil(w/.50)):
        x0=-w/2+i*.50;x1=min(w/2,x0+.52)
        for j in range(8):
            a=j*math.pi/8;b=(j+1)*math.pi/8
            r=.13
            m.cara([(x0,r*math.cos(a),h+subida+r*math.sin(a)+.03),
                    (x1,r*math.cos(a),h+subida+r*math.sin(a)+.03),
                    (x1,r*math.cos(b),h+subida+r*math.sin(b)+.03),
                    (x0,r*math.cos(b),h+subida+r*math.sin(b)+.03)],TEJA_CLARA)


def vasija(m,p,r=.28):
    x,y,z=p
    perfiles=[(.02,.50),(.10,.85),(.35,1),(.58,.7),(.65,.45),(.70,.50)]
    for (a,ra),(b,rb) in zip(perfiles,perfiles[1:]):m.palo((x,y,z+a),(x,y,z+b),r*ra,CERAMICA,r*rb,16)
    m.palo((x,y,z+.705),(x,y,z+.714),r*.37,SOMBRA,lados=16)


def faldon(m,x0,x1,y0,y1,z0,z1,mat):
    # Soporte continuo: las juntas de tejas no dejan pasar puntos de luz al edificio.
    a=[(x0,y0,z0),(x1,y0,z0),(x1,y1,z1),(x0,y1,z1)]
    b=[(x,y,z-.07) for x,y,z in a]
    m.cara(a,mat);m.cara(list(reversed(b)),mat)
    for i in range(4):
        j=(i+1)%4
        m.cara([a[i],a[j],b[j],b[i]],mat)


def banco(m,x,y):
    m.caja((x,y,.61),(2.0,.52,.14),MADERA_CLARA)
    for s in [-1,1]:m.caja((x+s*.7,y,.30),(.20,.48,.60),PIEDRA)


def construir(nombre,cfg):
    root=raiz(nombre)
    w,d,h,subida=[cfg[k] for k in ['ancho','fondo','muro','subida_techo']]
    cimiento,muros,detalle,cubierta,portico,utiles,hojas=[Malla() for _ in range(7)]
    cimentar(cimiento,w,d)
    es_civico=cfg['familia']=='civico';es_taller=cfg['familia']=='taller'
    radio=cfg.get('radio_puerta',1.65 if es_taller else (1.35 if es_civico else .85))
    arranque=cfg.get('arranque_puerta',1.9 if es_taller else (2.0 if es_civico else 2.1))
    muro_puerta(muros,w,-d/2,h,radio,arranque)
    for x in [-w/2,w/2]:muros.caja((x,0,(h+.36)/2),(.34,d,h-.36),REVOQUE)
    muros.caja((0,d/2,(h+.36)/2),(w,.34,h-.36),REVOQUE)
    muros.caja((0,0,.31),(w,d,.14),PIEDRA)
    esquinas(detalle,w,d,h)
    arco(detalle,0,-d/2-.07,arranque,radio,.22,.48)
    for s in [-1,1]:detalle.caja((s*(radio+.11),-d/2-.07,(arranque+.36)/2),(.22,.48,arranque-.36),CLARA)
    puerta(hojas if cfg.get('puertas_separadas') else detalle,0,-d/2+.18,radio*2-.12,arranque+radio-.38)
    for x in [-w*.34,w*.34]:ventana(detalle,x,-d/2-.17,2.30,1.4 if es_civico else 1.14)
    techo(cubierta,w,d,h,subida)
    # Peldaños de muestra; la futura entrada jugable usará rampa de colisión compartida.
    frente=-d/2
    if es_civico:
        f=frente-2.7
        vanos=3 if w>=13 else 2
        ancho_galeria=vanos*4.2+.8
        portico.caja((0,frente-1.5,.20),(w+.5,3.6,.4),PIEDRA)
        for x in [(i-vanos/2)*4.2 for i in range(vanos+1)]:
            portico.caja((x,f,.53),(.88,.88,.26),CLARA)
            portico.palo((x,f,.65),(x,f,2.73),.27,CLARA,.23,16)
            portico.caja((x,f,2.78),(.76,.76,.20),CLARA)
        for x in [(i-(vanos-1)/2)*4.2 for i in range(vanos)]:
            arco(portico,x,f,2.85,1.73,.25,.48)
            for i in range(18):
                a=-1.73+3.46*i/18;b=-1.73+3.46*(i+1)/18
                za=2.85+math.sqrt(max(0,1.73**2-a*a));zb=2.85+math.sqrt(max(0,1.73**2-b*b))
                portico.prisma([(x+a,za+.06),(x+b,zb+.06),(x+b,4.90),(x+a,4.90)],f,.32,REVOQUE)
        portico.caja((0,f,4.96),(ancho_galeria,.62,.20),CLARA)
        for i in range(3):portico.caja((0,frente-3.5-i*.35,.30-i*.10),(7.3,1.0,.14),PIEDRA)
        # Tejadillo de galería inclinado, sin cruzar la cubierta principal.
        faldon(portico,-ancho_galeria/2,ancho_galeria/2,frente-.05,f-.40,5.24,5.09,MADERA)
        cantidad=math.ceil(ancho_galeria/.54)
        for s in range(cantidad):
            x=-ancho_galeria/2+s*ancho_galeria/cantidad
            dx=ancho_galeria/cantidad-.01
            portico.cara([(x,frente-.05,5.26),(x+dx,frente-.05,5.26),(x+dx,f-.40,5.11),(x,f-.40,5.11)],TEJA)
        for x in [-w*.39,w*.39]:banco(utiles,x,frente-1.0)
        detalle.caja((0,frente-.21,4.62),(2.4,.08,.38),PIEDRA)
        # Relieve geométrico de oficio; sin emblema religioso inventado.
        for s in [-1,1]:detalle.palo((s*.45,frente-.28,4.51),(0,frente-.28,4.78),.045,MADERA_CLARA,lados=6)
    elif es_taller:
        # Pórtico de madera y patio de carga, reservado al costado del portón.
        for x in [-4.8,4.8]:
            portico.palo((x,frente-2.15,.0),(x,frente-2.15,2.95),.14,MADERA)
            portico.palo((x,frente-2.15,2.25),(x,frente-1.45,3.1),.075,MADERA)
        portico.caja((0,frente-2.15,2.96),(10.2,.22,.22),MADERA)
        faldon(portico,-5.1,5.38,frente-.05,frente-2.35,3.43,3.03,MADERA)
        for i in range(14):
            x=-5.1+i*.75
            portico.cara([(x,frente-.05,3.45),(x+.73,frente-.05,3.45),(x+.73,frente-2.35,3.05),(x,frente-2.35,3.05)],LINO)
        for i in range(3):portico.caja((0,frente-.40-i*.30,.24-i*.08),(3.5,.72,.16),PIEDRA)
        cimiento.caja((w/2-.8,.7,3.1),(1.4,1.4,6.2),OSCURA)
        for z in [5.2,6.05,6.3]:detalle.caja((w/2-.8,.7,z),(1.65,1.65,.18),CLARA)
        detalle.caja((w/2-.8,.7,6.44),(1.1,1.1,.12),SOMBRA)
        utiles.caja((-3.2,frente-1.2,.83),(2.2,.8,.15),MADERA)
        for x in [-4,-2.4]:utiles.caja((x,frente-1.2,.4),(.15,.7,.8),MADERA)
        for i in range(5):utiles.caja((2.9+(i%2)*.62,frente-1.2,(i//2)*.35+.18),(.58,.65,.32),PIEDRA)
        for i in range(3):utiles.palo((-3.9+i*.5,frente-1.2,.96),(-3.6+i*.5,frente-1.2,1.04),.05,HIERRO,lados=7)
    else:
        for x in [-2.1,2.1]:
            portico.caja((x,frente-1.7,.28),(.57,.57,.36),PIEDRA)
            portico.palo((x,frente-1.7,.45),(x,frente-1.7,2.92),.11,MADERA)
            portico.palo((x,frente-1.7,2.25),(x*.69,frente-1.7,2.98),.065,MADERA)
        portico.caja((0,frente-1.7,2.97),(4.8,.24,.23),MADERA)
        faldon(portico,-2.5,2.55,frente-.02,frente-1.95,3.26,3.04,MADERA)
        for i in range(11):
            x=-2.5+i*.46
            portico.cara([(x,frente-.02,3.28),(x+.45,frente-.02,3.28),(x+.45,frente-1.95,3.06),(x,frente-1.95,3.06)],TEJA)
        for i in range(3):portico.caja((0,frente-.50-i*.32,.24-i*.08),(2.4,.72,.16),PIEDRA)
        banco(utiles,-3.0,frente-1.0)
        vasija(utiles,(3.0,frente-.65,0))
        vasija(utiles,(3.55,frente-.85,0),.21)
        # Segundo nivel contenido: respiraderos bajo alero y franja de taller textil.
        if cfg.get('pisos',1)==1:
            for x in [-1.8,1.8]:detalle.caja((x,frente-.18,h-.50),(.60,.05,.28),SOMBRA)
        detalle.caja((-2.9,frente-.20,.94),(1.7,.08,.19),TELA)
    if cfg.get('pisos',1)==2:
        # Planta adicional construida: nuevas ventanas y franja entre pisos, sin escalar puertas.
        for x in [-w*.27,w*.27]:ventana(detalle,x,frente-.17,h-.97,1.15)
        for y in [-d/2,d/2]:detalle.caja((0,y,3.62),(w+.26,.42,.20),PIEDRA)
        lateral=Malla()
        for y in [-d*.24,d*.24]:ventana(lateral,y,-.17,h-.97,1.10)
        inicio=len(detalle.vertices)
        detalle.vertices.extend([(w/2-y,x,z) for x,y,z in lateral.vertices])
        detalle.caras.extend([tuple(inicio+i for i in cara) for cara in lateral.caras])
        detalle.materiales.extend(lateral.materiales)
    partes=[('Basamento',cimiento,.018),('Muros',muros,.015),('PiedraYCarpinteria',detalle,.012),
            ('Cubierta',cubierta,0),('Galeria',portico,.012),('Utileria',utiles,.015)]
    if hojas.vertices:partes.append(('Puertas',hojas,.012))
    for n,m,b in partes:
        objeto=m.objeto(n,root,b)
        for poligono in objeto.data.polygons:
            if poligono.material_index==REVOQUE:poligono.material_index=PALETA_REVOQUES[cfg['color']]
    return root


def exportar_muestra():
    modelos=[construir(n,c) for n,c in CONFIGURACION.items()]
    informe=[]
    for root in modelos:
        bpy.ops.object.select_all(action='DESELECT')
        root.select_set(True)
        for o in root.children_recursive:o.select_set(True)
        bpy.context.view_layer.objects.active=root
        bpy.ops.export_scene.gltf(filepath=str(SALIDA/f'{root.name}.glb'),use_selection=True,
            export_format='GLB',export_yup=True,export_apply=True,export_cameras=False,export_lights=False)
        informe.append({'modelo':root.name,'partes':[o.name for o in root.children],
                        'poligonos_fuente':sum(len(o.data.polygons) for o in root.children if o.type=='MESH'),
                        'dimensiones_propuestas':CONFIGURACION[root.name]})
        print('FACHADA_EXPORTADA',root.name,flush=True)
    bpy.context.preferences.filepaths.save_version=0
    bpy.context.preferences.filepaths.file_preview_type='NONE'
    bpy.ops.wm.save_as_mainfile(filepath=str(FUENTE/'Fachadas_Riscabruna.blend'))
    (FUENTE/'procedencia.json').write_text(json.dumps({'autor':'Geometría y texturas originales de Proyecto Emblema',
        'semilla':9122026,'direccion':'Inspiración romana adaptada a ciudad caprina minera, autorizada el 09/12/2026',
        'alcance':'Seis fachadas de estudio aisladas: tres iniciales aprobadas y tres variantes de altura, planta y color. Sin modelos externos, nuevos NPC, misiones o interiores definitivos.',
        'modelos':informe},ensure_ascii=False,indent=2),encoding='utf8')

if __name__=='__main__':exportar_muestra()
