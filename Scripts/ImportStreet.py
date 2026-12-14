"""Import staged street assets with shared parameterized materials. Run with Unreal Python."""
from pathlib import Path
import unreal as u
import re,json,hashlib,os,traceback
base=Path(u.Paths.convert_relative_path_to_full(u.Paths.project_dir()))/'SourceAssets'
root=base/'UE01'
out='/Game/Taipei/PrivateLibrary/Street'
lib=u.EditorAssetLibrary
api=u.MaterialEditingLibrary
tools=u.AssetToolsHelpers.get_asset_tools()
cache={}
def digest(s):return hashlib.sha1(s.encode()).hexdigest()[:14]
def get(name):
    return lib.load_asset(name) if lib.does_asset_exist(name) else None

def bring(file,name,kind,complex_mesh=False):
    if not file.is_file():raise RuntimeError(str(file))
    task=u.AssetImportTask()
    task.filename=file.as_posix()
    task.destination_path=out+'/'+name.rsplit('/',1)[0]
    task.destination_name=name.split('/')[-1]
    task.automated=True
    task.replace_existing=True
    task.save=False
    if kind==u.StaticMesh:
        c=u.FbxImportUI()
        c.set_editor_property('automated_import_should_detect_type',False)
        c.mesh_type_to_import=u.FBXImportType.FBXIT_STATIC_MESH
        c.import_as_skeletal=False
        c.import_animations=False
        c.import_materials=False
        c.import_textures=False
        c.static_mesh_import_data.combine_meshes=True
        c.static_mesh_import_data.auto_generate_collision=False
        if complex_mesh:
            c.static_mesh_import_data.set_editor_property('build_nanite',True)
        task.options=c
    tools.import_asset_tasks([task])
    items=[t for t in task.get_objects() if isinstance(t,kind)]
    if len(items)!=1:raise RuntimeError('Import failed '+str(file))
    return items[0]

def texture(path,mode):
    key='Textures/T'+mode+'_'+digest(path)
    if key not in cache:
        t=get(out+'/'+key)
        if not t:
            t=bring(base/path,key,u.Texture2D)
            t.set_editor_property('max_texture_size',2048 if 'UE02/' in path or 'materials/' in path or 'signs/' in path or 'art/' in path else 1024)
            if mode=='n':
                t.set_editor_property('compression_settings',u.TextureCompressionSettings.TC_NORMALMAP)
                t.set_editor_property('flip_green_channel',not path.endswith('_Normal.jpg'))
            if mode=='l':t.set_editor_property('compression_settings',u.TextureCompressionSettings.TC_MASKS)
            if mode=='c':t.set_editor_property('compression_settings',u.TextureCompressionSettings.TC_DEFAULT)
            t.set_editor_property('srgb',mode=='c')
            lib.save_loaded_asset(t,False)
        cache[key]=t
    return cache[key]

def master(d):
    flags=[k for k in ('c','n','orm','r','m','mask','coverage','glow','fx','two') if d.get(k)]
    typ='M_Street_'+'_'.join(flags or ['solid'])
    if typ in cache:return cache[typ]
    m=get(out+'/Masters/'+typ)
    if not m:
        m=tools.create_asset(typ,out+'/Masters',u.Material,u.MaterialFactoryNew())
        def node(cl,x,y,**kw):
            obj=api.create_material_expression(m,getattr(u,'MaterialExpression'+cl),x,y)
            for k,v in kw.items():obj.set_editor_property(k,v)
            return obj
        def con(a,b,name='',ch=''):
            if not api.connect_material_expressions(a,ch,b,name):raise ValueError(name)
        def prop(a,ch,p):
            if not api.connect_material_property(a,ch,getattr(u.MaterialProperty,'MP_'+p)):raise ValueError(p)
        def number(name,x,y,v):return node('ScalarParameter',x,y,parameter_name=name,default_value=v)
        def multiply(x,y,a,b,c=''):
            o=node('Multiply',x,y);con(a,o,'A',c);con(b,o,'B');return o
        if d.get('mask') or d.get('two') or d.get('fx'):m.set_editor_property('two_sided',True)
        if d.get('mask') or d.get('coverage'):m.set_editor_property('blend_mode',u.BlendMode.BLEND_MASKED)
        if d.get('fx'):
            m.set_editor_property('blend_mode',u.BlendMode.BLEND_TRANSLUCENT)
            m.set_editor_property('shading_model',u.MaterialShadingModel.MSM_UNLIT)
        tex={}
        for i,k in enumerate(('c','n','orm','r','m','coverage')):
            if k not in flags:continue
            mode={'c':'c','n':'n'}.get(k,'l')
            t=texture(d[k],mode)
            sample={'c':'COLOR','n':'NORMAL','l':'MASKS'}[mode]
            tex[k]=node('TextureSampleParameter2D',-1050,i*310-370,parameter_name='Map_'+k,texture=t,sampler_type=getattr(u.MaterialSamplerType,'SAMPLERTYPE_'+sample))
        tint=node('VectorParameter',-730,-600,parameter_name='Tint',default_value=u.LinearColor(1,1,1,1))
        color=multiply(-500,-225,tex['c'],tint,'RGB') if 'c' in tex else tint
        if 'fx' not in flags:
            prop(color,'','BASE_COLOR')
            if 'n' in tex:prop(tex['n'],'RGB','NORMAL')
            if 'orm' in tex:
                prop(tex['orm'],'G','ROUGHNESS');prop(tex['orm'],'B','METALLIC')
            else:
                for k,p,val in [('r','ROUGHNESS',.67),('m','METALLIC',0.)]:
                    if k in tex:prop(tex[k],'R',p)
                    else:prop(number(p,-410,180 if k=='r' else 355,val),'',p)
        if 'coverage' in flags:prop(tex['coverage'],'R','OPACITY_MASK')
        if 'mask' in flags:prop(tex['c'],'A','OPACITY_MASK')
        if 'fx' in flags:prop(multiply(-385,-620,tex['c'],number('Opacity',-620,-740,1.),'A'),'','OPACITY')
        if 'glow' in flags or 'fx' in flags:prop(multiply(-200,-180,color,number('Glow',-510,-470,1.)),'','EMISSIVE_COLOR')
        if 'fx' not in flags:
            api.set_material_usage(m,u.MaterialUsage.MATUSAGE_SKELETAL_MESH if out.endswith('/Encounter') else u.MaterialUsage.MATUSAGE_NANITE)
        lib.save_loaded_asset(m,False)
    cache[typ]=m
    return m

def material(d):
    name='MI_'+digest(json.dumps(d,sort_keys=True))
    if name in cache:return cache[name]
    mi=get(out+'/Materials/'+name)
    if not mi:
        parent=master(d)
        mi=tools.create_asset(name,out+'/Materials',u.MaterialInstanceConstant,u.MaterialInstanceConstantFactoryNew())
        api.set_material_instance_parent(mi,parent)
        api.set_material_instance_vector_parameter_value(mi,'Tint',u.LinearColor(*d.get('base',[1,1,1]),1))
        for key in ['c','n','orm','r','m','coverage']:
            if key in d:
                t=texture(d[key],key if key in ['c','n'] else 'l')
                api.set_material_instance_texture_parameter_value(mi,'Map_'+key,t)
        for key,prop in [('rough','ROUGHNESS'),('metal','METALLIC'),('glow','Glow'),('alpha','Opacity')]:
            if key in d:api.set_material_instance_scalar_parameter_value(mi,prop,d[key])
        api.update_material_instance(mi)
        lib.save_loaded_asset(mi,False)
    cache[name]=mi
    return mi

def build(key,rec):
    path='Meshes/'+key
    obj=get(out+'/'+path)
    if obj and not os.getenv('STREET_REIMPORT'):return obj
    obj=bring(root/(key+'.fbx'),path,u.StaticMesh,rec['tris']>55000 and not key.startswith('potato'))
    slots=obj.get_editor_property('static_materials')
    for index,slot in enumerate(slots):
        nm=str(slot.get_editor_property('material_slot_name'))
        match=re.search(r'Slot(\d{3})',nm)
        number=int(match[1]) if match else index
        mat=material(rec['materials'][number])
        slot.set_editor_property('material_interface',mat)
        slots[index]=slot
    # Commit the array once. Per-slot edits trigger repeated static mesh and Nanite builds.
    obj.set_editor_property('static_materials',slots)
    if rec.get('collision',True):
        body=obj.get_editor_property('body_setup')
        body.set_editor_property('collision_trace_flag',u.CollisionTraceFlag.CTF_USE_COMPLEX_AS_SIMPLE)
    lib.save_loaded_asset(obj,False)
    return obj
def extras():
    for name in ['run_a','run_b','sprint_a','sprint_b']:
        if not get(out+'/Audio/'+name):
            wav=bring(base/('assets/audio/city/'+name+'.wav'),'Audio/'+name,u.SoundWave)
            lib.save_loaded_asset(wav,False)
    for name,tint in [('RoadSoot',(.013,.009,.007)),('ConcreteStain',(.075,.048,.019))]:
        if get(out+'/Masters/'+name):continue
        m=tools.create_asset(name,out+'/Masters',u.Material,u.MaterialFactoryNew())
        m.set_editor_property('material_domain',u.MaterialDomain.MD_DEFERRED_DECAL)
        m.set_editor_property('blend_mode',u.BlendMode.BLEND_TRANSLUCENT)
        dirt=texture('assets/materials/surfaceimperfections001/surfaceimperfections001_alpha.png','l')
        ts=api.create_material_expression(m,u.MaterialExpressionTextureSample,-530,260)
        ts.set_editor_property('texture',dirt)
        ts.set_editor_property('sampler_type',u.MaterialSamplerType.SAMPLERTYPE_MASKS)
        col=api.create_material_expression(m,u.MaterialExpressionConstant3Vector,-360,0)
        col.set_editor_property('constant',u.LinearColor(*tint,1.))
        for node,ch,p in [(col,'',u.MaterialProperty.MP_BASE_COLOR),(ts,'R',u.MaterialProperty.MP_OPACITY)]:
            if not api.connect_material_property(node,ch,p):raise RuntimeError(name)
        lib.save_loaded_asset(m,False)

def main():
    manifest=os.getenv('STREET_MODELS','models')
    data=json.loads((root/(manifest+'.json')).read_text(encoding='utf8'))
    limit=os.environ.get('STREET_PICK','').split(',')
    bad=[]
    if manifest=='street':extras()
    if os.getenv('STREET_FIX_MATERIALS'):
        for path in lib.list_assets(out+'/Masters',recursive=False):
            if '/M_Street_' not in path or '_fx' in path:continue
            m=lib.load_asset(path)
            api.set_material_usage(m,u.MaterialUsage.MATUSAGE_NANITE)
            lib.save_loaded_asset(m,False)
            u.log('STREET PASS Nanite '+m.get_name())
        for path in lib.list_assets(out+'/Materials',recursive=False):
            mi=lib.load_asset(path)
            api.update_material_instance(mi)
            lib.save_loaded_asset(mi,False)
    for k,v in data.items():
        if limit[0] and k not in limit:continue
        try:
            mesh=build(k,v)
            u.log('STREET PASS '+k+' '+str(mesh.get_bounds().box_extent)+' '+mesh.get_path_name())
        except Exception:
            u.log_error('STREET ERROR '+k+' '+traceback.format_exc())
            bad.append(k)
    if bad:raise RuntimeError('STREET missing '+str(bad))
    u.log('STREET Import done')

if __name__=='__main__':main()
