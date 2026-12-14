"""Import the local UE02 characters, first person animations, effects and game audio."""
import unreal as u, sys, json, re, os
from pathlib import Path
folder=Path(u.Paths.convert_relative_path_to_full(u.Paths.project_dir()))
sys.path.insert(0,str(folder/'Scripts'))
import ImportStreet as shared
root=folder/'SourceAssets/UE02'
out='/Game/Taipei/PrivateLibrary/Encounter'
shared.out=out
lib=shared.lib
tools=shared.tools
api=shared.api

def character(name):
    task=u.AssetImportTask()
    task.filename=str(root/(name+'.fbx'))
    task.destination_path=out+'/'+name
    task.destination_name=name
    task.automated=True
    task.replace_existing=True
    task.save=False
    c=u.FbxImportUI()
    c.set_editor_property('automated_import_should_detect_type',False)
    c.mesh_type_to_import=u.FBXImportType.FBXIT_SKELETAL_MESH
    c.import_as_skeletal=True
    c.import_animations=True
    c.import_materials=False
    c.import_textures=False
    c.create_physics_asset=name in ('Visitor','Walker')
    c.anim_sequence_import_data.set_editor_property('use_default_sample_rate',True)
    task.options=c
    tools.import_asset_tasks([task])
    imported=task.get_objects()
    for a in imported:u.log('STREET PASS '+str(a))
    mesh=next(a for a in imported if isinstance(a,u.SkeletalMesh))
    values=json.loads((root/(name+'.json')).read_text())
    slots=mesh.get_editor_property('materials')
    for i,slot in enumerate(slots):
        match=re.search('Slot([0-9]+)',str(slot.get_editor_property('material_slot_name')))
        index=int(match[1]) if match else i
        slot.set_editor_property('material_interface',shared.material(values[index]))
        slots[i]=slot
    mesh.set_editor_property('materials',slots)
    u.log('STREET PASS '+name+' '+str(mesh.get_bounds())+' '+str(mesh.get_editor_property('physics_asset')))
    for a in imported:lib.save_loaded_asset(a,False)
    lib.save_directory(task.destination_path,False,True)
    u.log('STREET PASS Saved '+str(lib.list_assets(task.destination_path)))

for name in os.getenv('ENCOUNTER_PICK','Walker,Visitor,Field,Side').split(','):
    if name and not lib.does_asset_exist(out+'/'+name+'/'+name):character(name)

import wave, struct, math, random, zlib
from math import sin,cos,pi
audio=out+'/Audio'
for kind,duration in [('alert',.82),('hurt',.32),('down',1.22)]:
    sound=root/(kind+'.wav')
    with wave.open(str(sound),'wb') as w:
        w.setparams((1,2,22050,0,'NONE',''))
        rng=random.Random(174)
        phase=breath=0
        samples=[]
        for i in range(int(22050*duration)):
            t=i/22050/duration
            phase+=2*pi*(91+19*sin(t*5)+6*sin(t*42)-t*(37 if kind=='down' else 9))/22050
            breath+=.21*(rng.uniform(-1,1)-breath)
            amp=sin(t*pi)*(.52*sin(phase)+.26*sin(2.05*phase)+.14*sin(4.1*phase)+.59*breath)
            samples.append(int(13800*amp))
        w.writeframes(struct.pack('<%dh'%len(samples),*samples))
sounds=list(root.glob('*.wav'))+list((root.parent/'assets/audio/city').glob('*.wav'))+list((root.parent/'assets/first_person/sidearms/liminalprops').glob('*.wav'))
for sound in sounds:
    path='Audio/'+sound.stem
    if not shared.get(out+'/'+path):lib.save_loaded_asset(shared.bring(sound,path,u.SoundWave),False)

def make_flash():
    rng=random.Random(7181)
    data=bytearray()
    def chunk(kind,data):
        return struct.pack('>I',len(data))+kind+data+struct.pack('>I',zlib.crc32(kind+data))
    rays=[(rng.uniform(-pi,pi),rng.uniform(55,119),rng.uniform(.03,.21)) for i in range(17)]
    for y in range(256):
        data.append(0)
        for x in range(256):
            r=math.hypot(x-128,y-128)
            q=math.atan2(y-128,x-128)
            strength=1.12*math.exp(-r*r/380)+.19*math.exp(-r*r/1210)
            for a,b,w in rays:
                strength+=max(0,1-r/b)**1.3*math.exp(-max(0,1-cos(q-a))/(w*w))*.87
            v=min(1,strength*(.74+.26*rng.random()))
            data.extend((255,int(113+142*v),int(20+167*v**2),int(255*v)))
    image=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>2I5B',256,256,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(data))+chunk(b'IEND',b'')
    (root/'Flash.png').write_bytes(image)
make_flash()
fx=out+'/FX'
def effect(name,paths,decal=False,glow=1.0,tint=None):
    if shared.get(fx+'/'+name):return
    m=tools.create_asset(name,fx,u.Material,u.MaterialFactoryNew())
    def node(cls,x,y,**values):
        n=api.create_material_expression(m,getattr(u,'MaterialExpression'+cls),x,y)
        for k,v in values.items():n.set_editor_property(k,v)
        return n
    def connect(o,p,ch=''):
        if not api.connect_material_property(o,ch,getattr(u.MaterialProperty,'MP_'+p)):raise RuntimeError(name+' '+p)
    def product(a,b):
        n=node('Multiply',-350,-120)
        api.connect_material_expressions(a,'RGB',n,'A')
        api.connect_material_expressions(b,'',n,'B')
        return n
    if decal:m.set_editor_property('material_domain',u.MaterialDomain.MD_DEFERRED_DECAL)
    else:
        m.set_editor_property('two_sided',True)
        m.set_editor_property('shading_model',u.MaterialShadingModel.MSM_UNLIT)
    m.set_editor_property('blend_mode',u.BlendMode.BLEND_ADDITIVE if name=='Flash' else u.BlendMode.BLEND_TRANSLUCENT)
    maps={}
    for i,(channel,p) in enumerate(paths.items()):
        mode={'c':'c','n':'n'}.get(channel,'l')
        tex=shared.texture(p,mode)
        samp={'c':'COLOR','n':'NORMAL','l':'MASKS'}[mode]
        maps[channel]=node('TextureSample',-900,i*265-250,texture=tex,sampler_type=getattr(u.MaterialSamplerType,'SAMPLERTYPE_'+samp))
    connect(maps['opacity'] if 'opacity' in maps else maps['c'],'OPACITY','R' if 'opacity' in maps else 'A')
    if decal:
        if tint:connect(product(maps['c'],node('Constant3Vector',-610,-338,constant=u.LinearColor(*tint,1))),'BASE_COLOR')
        else:connect(maps['c'],'BASE_COLOR','RGB')
        if 'n' in maps:connect(maps['n'],'NORMAL','RGB')
        if 'r' in maps:connect(maps['r'],'ROUGHNESS','R')
    else:
        connect(product(maps['c'],node('Constant3Vector',-645,-332,constant=u.LinearColor(*(tint or [glow]*3),1))),'EMISSIVE_COLOR')
    lib.save_loaded_asset(m,False)
effect('Flash',dict(c='UE02/Flash.png'),glow=21)
effect('Chip',dict(c='assets/effects/impacts/chip.png'),True,tint=[.39,.37,.34])
effect('Mist',dict(c='assets/effects/impacts/mist.png'),tint=[.135,.003,.002])
for i in range(3):
    effect('Spray'+str(i),dict(c='assets/effects/impacts/splash'+str(i)+'.png'),glow=.92)
for name,prefix,tint in [('Blood','high_velocity',[.64,.25,.22]),('Asphalt','asphalt_patch',[.55,.55,.55]),('Manhole','round_manhole',None),('Rubble','tile_rubble',None)]:
    folder=next((root/'Details').glob(prefix+'*'))
    maps={k:next(folder.glob('*_'+v+'.jpg')).relative_to(root.parent).as_posix() for k,v in [('c','BaseColor'),('n','Normal'),('r','Roughness'),('opacity','Opacity')]}
    effect(name,maps,True,tint=tint)
u.log('STREET DONE encounter art and audio')
