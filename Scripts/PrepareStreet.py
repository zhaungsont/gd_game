from pathlib import Path
import bpy,sys,json,mathutils,math,struct,re
wt,qa=map(Path,sys.argv[-2:])
src=wt/'SourceAssets/assets'
def assets():
    for p in list(sorted((wt/'SourceAssets/UE01/Downloads').glob('*.glb')))+list(sorted(src.rglob('*.glb')))+list(sorted(src.rglob('*.fbx'))):
        if not ('characters' in p.parts or 'first_person' in p.parts): yield p
def load(p):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if p.suffix=='.fbx':
        bpy.ops.import_scene.fbx(filepath=str(p),use_anim=False,use_image_search=False)
    else:
        bpy.ops.import_scene.gltf(filepath=str(p),import_pack_images=True)
    bpy.context.view_layer.update()
    return [o for o in bpy.context.scene.objects if o.type=='MESH' and len(o.data.polygons)]
def bounds(objs):
    pts=[o.matrix_world @ mathutils.Vector(c) for o in objs for c in o.bound_box]
    lo,hi=[mathutils.Vector([f(v[j] for v in pts) for j in range(3)]) for f in [min,max]]
    return lo,hi
def dims(objs):
    a,b=bounds(objs)
    return [round(x,4) for x in b-a]

from mathutils import Vector,Matrix
import hashlib,traceback
dest=wt/'SourceAssets/UE01'
dest.mkdir(exist_ok=True)
images=dest/'maps'
images.mkdir(exist_ok=True)
info={}
def texture(node,channel):
    # Find the texture assigned upstream of a Principled socket.
    if not node or channel not in node.inputs: return
    links=list(node.inputs[channel].links)
    while links:
        n=links.pop(0).from_node
        if n.type=='TEX_IMAGE' and n.image and n.image.packed_file:
            data=n.image.packed_file.data
            ext='jpg' if data[:2]==b'\xff\xd8' else ('png' if data[:4]==b'\x89PNG' else 'webp')
            file=images/('T_'+hashlib.sha1(data).hexdigest()[:16]+'.'+ext)
            if not file.exists():file.write_bytes(data)
            return 'UE01/maps/'+file.name
        for socket in n.inputs:links.extend(socket.links)
def mat_data(m):
    name=m.name.lower()
    if path.suffix=='.fbx':
        dd=src/'materials/taiwan'/name
        if dd.is_dir():
            return {k:(dd/(ch+'.png')).relative_to(src.parent).as_posix() for k,ch in [('c','color'),('n','normal'),('r','roughness'),('m','metallic')] if (dd/(ch+'.png')).exists()}
        return dict(base=[.55,.048,.024] if 'a' in name else [.035,.21,.21],rough=.68)
    node=next((n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None) if m.node_tree else None
    if not node: return dict(base=[.26]*3)
    base=list(node.inputs['Base Color'].default_value)[:3]
    c=texture(node,'Base Color')
    d={'base':[round(x,3) for x in base],'rough':max(.19,round(node.inputs['Roughness'].default_value,2)),'metal':round(node.inputs['Metallic'].default_value,2)}
    if c:d.update(c=c,base=[1]*3)
    if any(t in name for t in ['glass','windscreen','window_glass','windshield']) or node.inputs['Alpha'].default_value<.75:
        if nm not in ['potato_plants_collection','house_in_taipei_street','asia_building','asian_buildings_set']:
            return dict(base=[.021,.037,.044],rough=.16,metal=.48)
    n=texture(node,'Normal')
    if n:d.update(n=n)
    r=texture(node,'Roughness')
    if r:d.update(orm=r)
    if nm=='potato_plants_collection':d['mask']=True
    return d
scales={'mall_building_fbx':10,'asia_building':.11,'tires':.01,'gas_bottle_red':8.5,'jerry_can':.14,'first_aid':.088,'body_bag':.69,'barbed_wire':32,'steel_obstacle':.032,'bridge_street_light_3':.024,'ped_barrier':.37,'hydrant':.44,'full_cone':.48,'drum':.48,'bin':.64,'bent_barrier':.62,'road_traffic_sign':.022,'sedan':.001,'potato_plants_collection':.031}
def groups(nm,objs):
    if nm=='ambulance':return [('ambulance',[o for o in objs if o.name!='Object_4'])]
    if nm=='destroyed_buildings':
        return [('ruin'+str(i),[o]) for i,o in enumerate(sorted(objs,key=lambda o:o.name)[::5])]
    if nm=='asian_buildings_set':
        # Keep the contiguous street frontage and shop accessories. Discard the demonstration ground slabs.
        def point(o):
            lo,hi=bounds([o]);return (lo+hi)*.5
        return [('asian', [o for o in objs if -4.1<point(o).y<12 and -8<point(o).x<41 and point(o).z>.31])]
    if nm=='chinese_road_signs_32_road_signs_and_more':
        return [(k,[o for o in objs if o.active_material and o.active_material.name.lower()==m]) for k,m in [('noentry','no_entry_for_vehicular_traffic'),('nopark','no_parking'),('crossing','crosswalk')]]
    if nm=='cargo_asset_set':return [(k,[o for o in objs if x in o.name]) for x,k in [('ind_wooden_crates_02','tarp'),('ind_crate_03_closed','crate'),('prop_sack_02','sack'),('prop_cardboard_box_03','carton')]]
    if nm=='potato_plants_collection' or nm=='tw_plastic_chair':return [(nm+str(i),[o]) for i,o in enumerate(objs)]
    if nm=='speed_bump':return [(nm,[o for o in objs if 'Cloner' in o.name])]
    if nm=='toyota_alphard_2025':objs=[o for o in objs if max(o.dimensions)>.14 or len(o.data.polygons)<350]
    return [(nm,objs)]
def export(key,os):
    if not os:return
    os=list(os);fac=scales.get(nm,1)
    # Bake world transforms and origin before exporting one asset per prefab.
    for o in os:
        world=o.matrix_world.copy()
        if o.data.users>1:o.data=o.data.copy()
        o.parent=None
        o.animation_data_clear()
        o.matrix_world=Matrix.Identity(4)
        o.modifiers.clear()
        o.data.transform(world)
        if world.to_3x3().determinant()<0:o.data.flip_normals()
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action='DESELECT')
    for o in os:o.select_set(True)
    bpy.context.view_layer.objects.active=os[0]
    if len(os)>1:bpy.ops.object.join()
    o=os[0]
    o.data.update()
    bpy.context.view_layer.update()
    low,high=bounds([o]);center=(low+high)/2;center.z=low.z
    o.data.transform(Matrix.Scale(fac,4) @ Matrix.Translation(-center))
    o.name=o.data.name=key
    # Quantize nearly identical plain finishes to reduce small draw calls.
    unique={};lut=[]
    for m in o.data.materials:
        d=mat_data(m) if m else {'base':[.2]*3}
        if 'c' not in d and 'n' not in d and len(o.data.materials)>16:
            d=dict(base=[round(x*10)*.1 if x>.08 else .03 for x in d['base']],rough=.4,metal=.3)
        lut.append(unique.setdefault(json.dumps(d,sort_keys=True),len(unique)))
    if not unique:unique[json.dumps({'base':[.25]*3})]=0
    import numpy as np
    inds=np.zeros(len(o.data.polygons),dtype=np.int32)
    o.data.polygons.foreach_get('material_index',inds)
    o.data.materials.clear()
    for i in range(len(unique)):o.data.materials.append(bpy.data.materials.new(f'Slot{i:03}'))
    if lut:o.data.polygons.foreach_set('material_index',np.array(lut,dtype=np.int32)[np.minimum(inds,len(lut)-1)])
    # Keep detailed scans, cap especially heavy vehicle topology.
    tris=sum(len(p.vertices)-2 for p in o.data.polygons)
    if tris>450000 and nm.startswith(('toyota','2022')):
        modifier=o.modifiers.new('Budget','DECIMATE');modifier.ratio=max(.19,350000/tris)
    bpy.ops.export_scene.fbx(filepath=str(dest/(key+'.fbx')),use_selection=True,object_types={'MESH'},add_leaf_bones=False,bake_anim=False,axis_forward='-Y',axis_up='Z',mesh_smooth_type='FACE',use_mesh_modifiers=True,apply_unit_scale=True)
    info[key]=dict(file=path.name,size=[round(z*fac,3) for z in high-low],tris=tris,materials=[json.loads(x) for x in unique])
    (dest/'models.json').write_text(json.dumps(info,ensure_ascii=False))
    print('UE01 '+key+' '+str(tris),flush=True)
failures=[]
for path in sorted(assets(),key=lambda p:p.stat().st_size):
    nm=path.stem
    try:
        for key,objs in groups(nm,load(path)):export(key,objs)
    except Exception:
        failures.append(path.name)
        traceback.print_exc()
if failures:raise RuntimeError('Review source models: '+str(failures))
