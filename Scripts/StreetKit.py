"""Build original metric street modules. Coordinates below are in metres, +X down the street."""
from pathlib import Path
import bpy,sys,math,random,json
from mathutils import Vector
from math import sin,cos,pi
wt=Path(sys.argv[sys.argv.index('--')+1])
src=wt/'SourceAssets'
dest=src/'UE01'
art=dest/'art'
rng=random.Random(1025)
pick=rng.choice
rnd=rng.uniform
finish={}
def solid(name,color,rough=.68,metal=0,**extra):
    finish[name]=dict(base=color,rough=rough,metal=metal,**extra)
for directory in sorted((src/'assets/materials').iterdir()):
    if directory.name=='taiwan':continue
    d=finish[directory.name]={}
    for file in directory.iterdir():
        for section,kind in [('diff','c'),('color','c'),('rough','r'),('normalgl','n'),('nor_gl','n'),('metal','m')]:
            if '_'+section in file.stem:d[kind]=file.relative_to(src).as_posix()
def sign(key,g):
    finish[key]=dict(c='UE01/art/'+key+'.png',glow=g,rough=.38)
for i in range(18):
    sign('h'+str(i),.5 if i<15 else .13)
    if i<12:sign('v'+str(i),1.36)
solid('dark',[.012,.016,.018])
solid('void',[.002,.003,.004])
solid('bronze',[.13,.095,.064],.49,.45)
solid('glass',[.028,.049,.058],.15,.53)
solid('glass2',[.07,.085,.073],.31,.42)
solid('glass3',[.035,.035,.044],.22,.48)
solid('lit',[1,.61,.27],.31,.14,glow=2.3)
solid('lamp',[1,.79,.55],.22,glow=11.)
solid('strip',[.68,.91,1],.26,glow=4.)
solid('green',[.018,.21,.12])
solid('teal',[.021,.25,.28],.55,.17)
solid('orange',[.62,.15,.04])
solid('red',[.46,.038,.018])
solid('blue',[.024,.12,.26])
solid('cream',[.77,.70,.56])
solid('alu',[.38,.39,.37],.52,.45)
solid('steel',[.077,.071,.065],.49,.39)
solid('cable',[.014,.011,.008])
solid('ac',[.55,.51,.43],.64,.13)
solid('plastic',[.8,.64,.34])
solid('card',[.37,.2,.079])
solid('yellow',[.76,.51,.049])
solid('leaf',[.056,.14,.04])
finish['tar']=dict(finish['asphalt_02'],base=[.27,.27,.25])
def scan(folder,ext,opacity=False):
    path=src/'UE02/Road'/folder
    def asset(ch):return next(path.glob('*_'+ch+'.'+ext)).relative_to(src).as_posix()
    png=ext=='png'
    d=dict(c=asset('Color' if png else 'BaseColor'),n=asset('NormalGL' if png else 'Normal'),r=asset('Roughness'))
    if opacity:d['coverage']=asset('Opacity')
    return d
finish['marking']=scan('white_road_line_sfonhmg_2k','jpg',True)
finish['junction']=scan('RoadLines021B_2K-PNG','png',True)
finish['asphalt']=dict(scan('damaged_asphalt_vizcebf_2k','jpg'),base=[.41,.41,.41])
for i,k in enumerate(['tiles136c','square_tiled_wall','paintedplaster014','paintedplaster015','worn_mossy_plasterwall','concrete_wall_007','bricks066','long_white_tiles']):
    finish['wall'+str(i)]=dict(finish[k],base=pick([[.78,.72,.58],[.6,.57,.51],[.6,.69,.62],[.68,.49,.43]]))
manifest={}
def begin():
    global verts,uv,faces,mids,mats
    verts=[];uv=[];faces=[];mids=[];mats={}
def face(mat,vs,w=1,h=1):
    base=len(verts)
    # The Unreal importer flips the right axis. Blender face winding follows that conversion.
    verts.extend((x,-y,z) for x,y,z in vs)
    faces.append([base+i for i in reversed(range(4))])
    uv.extend([(w,h),(0,h),(0,0),(w,0)] if mat[0] in 'hv' and mat[1:].isdigit() else [(0,h),(w,h),(w,0),(0,0)])
    if mat=='road009c':
        # The scan's built-in centre line runs down V. One road width per tile.
        uv[-4:]=[(.5+y/16,x/16) for x,y,z in vs]
    mids.append(mats.setdefault(mat,len(mats)))
def box(mat,x,y,z,w,d,h,t=2,ang=0):
    a=w*.5;b=d*.5
    rot=math.radians(ang)
    u=cos(rot);v=sin(rot)
    q=[(x+u*i-v*j,y+v*i+u*j,z+k) for k in (0,h) for i,j in ((-a,-b),(a,-b),(a,b),(-a,b))]
    for i in range(4):
        j=(i+1)%4
        face(mat,[q[i],q[j],q[j+4],q[i+4]],(d if i%2 else w)/t,h/t)
    face(mat,q[4:],w/t,d/t)
    face(mat,list(reversed(q[:4])),w/t,d/t)
def line(mat,a,b,r,n=6):
    a=Vector(a);b=Vector(b)
    unit=(b-a).normalized()
    u=unit.cross(Vector((1,0,0) if abs(unit.z)>.9 else (0,0,1))).normalized()*r
    v=unit.cross(u)
    for i in range(n):
        c=i*2*pi/n;d=(i+1)*2*pi/n
        p=u*cos(c)+v*sin(c);q=u*cos(d)+v*sin(d)
        face(mat,[a+p,a+q,b+q,b+p],r,(b-a).length)
def panel(mat,x,y,z,w,h,axis='y'):
    # Left-hand shops face +Y. The banner reads left to right from the street.
    if axis=='y':
        face(mat,[(x+w/2,y,z),(x-w/2,y,z),(x-w/2,y,z+h),(x+w/2,y,z+h)])
    if axis=='x':
        face(mat,[(x,y-w/2,z),(x,y+w/2,z),(x,y+w/2,z+h),(x,y-w/2,z+h)])
    if axis=='back':
        face(mat,[(x,y+w/2,z),(x,y-w/2,z),(x,y-w/2,z+h),(x,y+w/2,z+h)])
def export(key,coll=True):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mesh=bpy.data.meshes.new(key)
    mesh.from_pydata(verts,[],faces)
    layer=mesh.uv_layers.new(name='UVMap')
    for i,coord in enumerate(uv):layer.data[i].uv=coord
    ob=bpy.data.objects.new(key,mesh)
    bpy.context.scene.collection.objects.link(ob)
    for i in range(len(mats)):mesh.materials.append(bpy.data.materials.new('Slot%03d'%i))
    mesh.polygons.foreach_set('material_index',mids);mesh.update()
    bpy.ops.export_scene.fbx(filepath=str(dest/(key+'.fbx')),object_types={'MESH'},add_leaf_bones=False,bake_anim=False,axis_forward='-Y',axis_up='Z',mesh_smooth_type='FACE')
    manifest[key]=dict(tris=len(faces)*2,materials=[finish[m] for m in mats],collision=coll)

def frontage(style):
    begin()
    floors=[4,5,4,6,3,5,6,4][style]
    wall='wall'+str(style);crown=4.15+floors*3.08
    trim=pick(['chipped_concrete','paintedplaster014','concrete042c','worn_mossy_plasterwall'])
    skin=pick(['square_tiled_wall','long_white_tiles','tiles136c','granite_tile_04'])
    # Recessed building shell behind the covered footway.
    box(wall,0,-1.9,4.12,9.99,10.35,crown-4.12,2.5)
    box(trim,0,-2,3.77,10,11.1,.42,2.3)
    box('concrete026',0,-3.32,.01,10,7.14,.14)
    box('terrazzo_tiles',0,-3.39,.149,9.98,6.84,.013)
    for a in [-4.86,0,4.86]:
        box(skin,a,-3.38,.14,.28,7.4,3.67,1.28)
        if a<=0:
            box(skin,a,2.89,.14,.45,.52,3.64,1.18)
            box('granite_tile_04',a,2.89,.14,.48,.55,.53)
            box(trim,a,2.89,3.39,.6,.63,.40)
    box('concrete_wall_007',0,-6.85,.14,10,.3,3.65)
    for j,xc in enumerate([-2.43,2.43]):
        ID=(2*style+j)%12
        opened=style in [0,1,2,3,5] and j==0
        half=style in [0,4] and j==1
        if not opened and not half:
            box(pick(['painted_metal_shutter','rusty_metal_shutter','corrugatedsteel009']),xc,.07,.166,4.55,.18,3.1,2.25)
            for it in range(20):box('steel',xc,.168,.24+it*.147,4.55,.016,.013)
        else:
            if half:box('rusty_metal_shutter',xc,.1,1.58,4.55,.14,1.82,2.2)
            box('square_tiles',xc+1.28,-.18,.17,1.84,.74,.91,1)
            box('granite_tile_04',xc+1.28,-.18,1.08,1.91,.78,.055)
            for row in range(4):
                box('alu',xc,-6.16,.49+.46*row,4,.44,.048)
                for p in range(16):
                    box(pick(['green','red','blue','cream','card','teal','orange']),xc-1.83+p*.237,-6.13,.54+.46*row,.195,.23,rnd(.18,.38))
            for x in [-1.5,1.5]:
                box('steel',xc+x,-3.55,.16,.91,1.7,.8)
                box('rough_linen',xc+x,-3.55,.96,.96,1.75,.055)
            panel('h'+str(ID),xc,-6.68,2.5,3.5,.76)
            box('strip',xc,-3.2,3.61,1.46,.11,.08)
        for x in [-2.16,2.16]:box('alu',xc+x,.203,.16,.084,.123,2.96)
        box('dark',xc,3.6,2.94,4.79,.28,1.09)
        panel('h'+str(ID),xc,3.75,2.986,4.68,1.005)
        box('bronze',xc,3.75,4.01,4.84,.36,.065)
        box('strip',xc,1.41,3.68,1.31,.07,.06)
        box('steel',xc,.26,3.2,4.28,.34,.48)
        if j==0 or style%2==0:
            col=pick(['red','blue','green','teal','rough_linen'])
            for p in range(14):
                xx=xc-2.18+.335*p
                f=col if p%4 else 'rough_linen'
                face(f,[(xx,4.4,2.672),(xx+.337,4.4,2.672),(xx+.337,3.36,3.02),(xx,3.36,3.02)])
                box(f,xx+.17,4.39,2.48,.34,.038,.205)
    for i in range(floors):
        z=4.15+i*3.08
        box(trim,0,3.35,z,10,.32,.155)
        for j,x in enumerate([-3.53,-1.18,1.18,3.53]):
            pane=pick(['glass','glass2','glass3','glass','glass2','glass','glass3','lit'])
            box('steel',x,3.32,z+.79,1.96,.15,1.88)
            box(pane,x,3.404,z+.85,1.81,.04,1.75)
            box('alu',x,3.452,z+2.25,1.91,.056,.04)
            for dx in [-.88,0,.88]:box('alu',x+dx,3.448,z+.82,.047,.04,1.8)
            box(trim,x,3.48,z+.725,2.06,.52,.11)
            if (i+style+j)%3!=1:
                box('steel',x,3.7,z+1.48,2,.04,.048)
                box('steel',x,3.7,z+.86,2,.04,.04)
                for q in range(12):box('steel',x-.96+q*.174,3.7,z+.86,.016,.021,.67)
            if rng.random()<.61:
                bx=x+pick([-.5,.5])
                box('ac',bx,3.52,z+.185,.88,.42,.52)
                box('steel',bx-.085,3.74,z+.23,.55,.024,.416)
                for t in range(8):box('alu',bx-.085,3.762,z+.25+t*.052,.56,.015,.014)
                box('bronze',bx,3.5,z+.138,.94,.52,.05)
                line('cable',(bx+.44,3.55,z+.26),(bx+.66,3.32,z+.72),.017)
        for j in range(3):
            for edge in (-1,1):
                box('glass',edge*5.001,-5+j*3.28,z+.76,.06,1.95,1.79)
                box('alu',edge*5.06,-5+j*3.28,z+.71,.21,2.16,.1)
    for x in [-4.68,-.14]:
        line('steel',(x,3.53,4.12),(x,3.53,crown),.063)
        for j in range(floors):box('bronze',x,3.51,5+3.08*j,.19,.2,.085)
    box(trim,0,-1.8,crown,10.14,10.7,.23)
    box('corrugatedsteel009',.8,-2.2,crown+.22,6.9,6,2.15)
    box('worn_corrugated_iron',.8,-2.2,crown+2.36,7.2,6.4,.18)
    for j in range(2):
        xx=3.67-j*6.62; zz=4.6+j*2.4
        if j and style%2:continue
        h=4.25 if style%3 else 3.67;w=h*.25
        box('bronze',xx,4.4,zz,.26,w+.12,h+.1)
        for k in [0,1]:
            panel('v'+str((style*2+j)%12),xx+.136*(-1 if k==0 else 1),4.4,zz+.045,w,h,'back' if k==0 else 'x')
            box('steel',xx,3.8,zz+.34+k*(h-.62),.09,1.36,.092)
    export('Arcade'+str(style))
for i in range(8):frontage(i)

# UV-mapped overlay surfaces use the scan's 8:1 aspect ratio and opacity.
def stripe(x,y,length,width,z=.012,vertical=False):
    a=length/2;b=width/2
    face('marking',[(x-v,y+u,z) if vertical else (x+u,y+v,z)
        for u,v in [(-a,-b),(a,-b),(a,b),(-a,b)]],length/(width*8),1)

begin()
box('road009c',4,0,-.36,142,16,.36,4.2)
box('asphalt',0,0,-.38,14.4,118,.385,3.75)
for side in (-1,1):
    for x in [-34,34]:
        box('brick_pavement_02',x,side*10,-.19,53.4,4.58,.33,1.8)
        box('pavingstones072',x,side*8.09,.14,53.4,.76,.022,1.4)
        box('tactilepaving003',x,side*8.62,.14,53.4,.355,.02,1.1)
        box('granite_tile_04',x,side*7.7,.019,53.4,.24,.145,1.4)
        box('concrete_pavement_02',x,side*7.35,.002,53.4,.46,.014,1.55)
        stripe(x,side*6.67,53.4,.181)
        for dx in [-24,-18,-11,-4,4,9,14,21]:
            box('metal_grate_rusty',x+dx,side*7.36,.022,.93,.39,.015,.91)
        for i in range(10):
            stripe(x-24+i*5.25,side*3.5,2.42,.153)
        for i in range(25):
            box('steel',x-25+i*2.08,side*7.72,.16,.014,.196,.011)
    for j in range(19):
        stripe(side*7.43,-5.85+j*.65,2.23,.526,.015)
        stripe(-5.85+j*.65,side*7.43,2.23,.526,.015,True)
    stripe(side*9.37,side*3.47,6.35,.383,.015,True)
    stripe(-side*3.47,side*9.37,6.35,.383,.015)
    stripe(side*3.65,side*26.5,32,.17,.015,True)
    for i in range(4):
        x=side*(12+i*13)
        box('manholecover008',x,side*2.32,.007,.96,.96,.014,.96)
    for i in range(12):
        stripe(-32+i*1.11,side*5.57,2.12,.096,.011,True)
    stripe(-25.9,side*4.51,12.28,.102,.012)
    box('concrete026',0,side*18,-.44,128,20,.425,3)
face('junction',[(-5,-5,.018),(5,-5,.018),(5,5,.018),(-5,5,.018)])
# Cross-street sidewalks and broad foundations
box('ground110',0,0,-1.19,150,144,1.12,4)
for side in [-1,1]:
    for y in [-26,26]:
        box('pavingstones107',8.88*side,y,-.12,3.02,36,.25,1.6)
        box('chipped_concrete',7.4*side,y,.116,.2,36,.052)
# practice yard immediately behind the player
for j in range(10):
    box('concrete042c',-40-j*.35,-2,.01,.36,3,(j+1)*.167)
box('concrete_wall_007',-45,-2,.005,3.75,3,1.67)
for j,h in enumerate([.74,1.02,1.46,1.72]):
    box('bricks066',-40-j*2.34,2.28,.012,.68,2.0,h)
export('Boulevard')
begin()
for i in range(400):
    x=rnd(-39,44); y=pick([-1,1])*rnd(3.45,7.2)
    box(pick(['steel','concrete026','ground110','bricks066','card']),x,y,.013,rnd(.03,.23),rnd(.036,.13),rnd(.025,.08),.6,rnd(0,180))
for i in range(235):
    x=rnd(-39,39);y=rnd(-7,7)
    box(pick(['rough_linen','paintedplaster015','card','dark','paintedplaster014']),x,y,.022+rnd(0,.01),rnd(.07,.24),rnd(.05,.28),.005,.75,rnd(0,180))
for i in range(18):
    x=rnd(-37,36); y=rnd(-6,6)
    for j in range(9):
        x+=rnd(.12,.32);y+=rnd(-.11,.11)
        box('tar',x,y,.019,.32,rnd(.023,.076),.003,.42,rnd(-24,24))
export('Scatter',False)
begin()
# Elevated rubber-tired metro. Piers leave open pedestrian paths.
for y in [-39,-23,-7,7,23,39]:
    box('concrete_wall_007',28,y,0,1.24,1.33,7.62)
    box('chipped_concrete',28,y,6.88,2.49,1.36,.97)
    box('concrete026',28,y,7.66,5.28,1.4,.52)
    box('yellow',28,y,.21,1.251,1.34,.54)
box('concrete042c',28,0,7.89,5.18,115,.68)
for side in (-1,1):
    box('steel',28+side*.76,0,8.57,.15,115,.12)
    box('concrete_wall_007',28+side*2.46,0,8.49,.33,115,.84)
    for z in [8.87,9.44,9.77]:box('alu',28+side*2.44,0,z,.045,115,.055)
    for y in range(-54,55,3):box('alu',28+side*2.45,y,9.23,.05,.05,.56)
# station canopy and steps in the east arcade
for x in [21.4,25.6]:
    for y in [8.25,11.15]:box('alu',x,y,.135,.18,.18,3.35)
box('teal',23.5,9.66,3.45,4.7,3.37,.32)
box('steel',23.5,8.13,2.73,4.62,.18,.89)
face('h14',[(21.25,8.03,2.76),(25.75,8.03,2.76),(25.75,8.03,3.57),(21.25,8.03,3.57)])
for j in range(16):box('granite_tile_04',23.5,10.8+j*.33,.15,3.24,.34,.164*(j+1))
export('Guideway')
begin()
for side in [-1,1]:
    y=7.76*side
    points=[-43,-25,-8,9,26,44]
    for a,b in zip(points,points[1:]):
        for j in range(6):
            h=5.62+j*.49
            def at(t):return (a+t*(b-a),y+side*((j%2)*.52+.2),h-.74*sin(pi*t))
            for k in range(10):line('cable',at(k/10),at((k+1)/10),.017 if j<3 else .011,4)
    for i in range(3):
        for k in range(12):
            def pt(t):return (-8.1+.26*i,15.8*(t-.5),7.64+.27*i-.97*sin(pi*t))
            line('cable',pt(k/12),pt((k+1)/12),.016,4)
    for x in [-9,9]:
        line('steel',(x,y,0),(x,y,6.9),.079,8)
        box('steel',x,y-side*2.74,6.5,.113,5.48,.13)
        box('alu',x,y-side*3.47,5.54,.14,3.98,1.1)
        panel('h12' if x<0 else 'h13',x-.079,y-side*3.47,5.57,3.88,1.04,'back')
        panel('h13',x+.079,y-side*3.47,5.57,3.88,1.04,'x')
export('Wires',False)
begin()
solid('signal',[1,.043,.008],.39,0,glow=8.2)
# Hanging signals, control cabinets, paired retaining straps and hooded lenses.
for side in (-1,1):
    y=4.26*side
    x=-9*side
    box('dark',x,y,4.87, .3,1.76,.49)
    for d in (-.56,.56):line('steel',(x,y+d,5.32),(x,y+d,4.91),.041)
    for j in range(3):
        dy=y+(j-1)*.55
        for vec in (-1,1):
            for n in range(16):
                a=n*pi/8;b=a+pi/8
                def rim(r,t,offset):return (x+vec*offset,dy+r*cos(t),5.115+r*sin(t))
                corners=[rim(0,a,.17),rim(.143,a,.17),rim(.143,b,.17),rim(0,b,.17)]
                face('signal' if j==0 and vec==-side else 'steel',corners if vec>0 else corners[::-1])
                if n<8:
                    hood=[rim(.18,a,.15),rim(.18,b,.15),rim(.18,b,.39),rim(.18,a,.39)]
                    face('dark',hood);face('dark',hood[::-1])
    box('steel',x,side*7.8,.16,.48,.49,1.16)
    for j in range(6):box('alu',x-.246,side*7.8,.82+.059*j,.024,.33,.019)
export('Signals',False)
begin()
# Stacked delivery baskets, a dropped newspaper and loose paper notices.
for i in range(3):
    x=.04*i;y=-.018*i;z=i*.247
    mat=('green','orange','green')[i]
    box(mat,x,y,z,.63,.45,.052)
    for side in [-1,1]:
        for j in range(8):box(mat,x-.287+.081*j,y+side*.209,z,.029,.025,.236)
        for j in range(6):box(mat,x+side*.297,y-.189+.075*j,z,.025,.029,.236)
        for h in [.112,.205]:
            box(mat,x,y+side*.21,z+h,.63,.034,.041)
            box(mat,x+side*.298,y,z+h,.035,.445,.041)
box('card',.11,.009,.751,.29,.28,.185)
export('Baskets')
begin()
for i in range(11):
    x=rnd(-1.1,1.1);y=rnd(-.78,.78);z=.003+i*.0015
    w=rnd(.15,.31);h=w*.56;a=rnd(.1,6.1)
    face('h17',[(x+u*cos(a)-v*sin(a), y+u*sin(a)+v*cos(a), z) for u,v in [(-w,-h),(w,-h),(w,h),(-w,h)]])
export('Notices',False)
begin()
for x in [-1.4,1.4]:box('bronze',x,0,.01,.08,.18,1.61)
box('dark',0,0,.66,3.23,.12,.91)
panel('h15',0,.067,.712,3.12,.81)
export('Quarantine')
begin()
for x in [-1.6,1.6]:
    box('steel',x,0,0,.089,.28,2.38)
box('orange',0,0,.82,3.7,.11,1.28)
panel('h16',0,.064,.88,3.61,1.16)
export('Detour')
begin()
box('card',0,0,0,.54,.02,.68)
panel('h17',0,.015,.15,.52,.32)
export('Poster',False)
begin()
box('bricks066',0,0,0,2.57,1.16,.48)
box('ground110',0,0,.48,2.38,1.04,.046)
export('Planter')
begin()
# Older apartment silhouette, tiled balconies and rooftop water tanks.
box('wall2',0,0,0,16,14,42,3)
for i in range(13):
    for j in range(6):
        box(pick(['glass','glass2','glass3','glass','glass','lit']),j*2.56-6.4,7.01,1.07+i*3.13,1.94,.10,1.71)
        box('glass',8.01,j*2.2-5.5,1.07+i*3.13,.1,1.82,1.71)
    box('concrete_wall_007',0,7.24,.72+i*3.13,15.8,.87,.26)
box('corrugatedsteel009',-3,0,42,8,9,2.8)
export('Highrise')
(dest/'street.json').write_text(json.dumps(manifest))
