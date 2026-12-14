"""Bake the supplied GLBs to skinned centimetre FBX clips for the street encounter."""
from pathlib import Path
import bpy, math,sys,json,hashlib,re,os
from mathutils import Matrix as M, Vector as V, Quaternion
from math import sin,cos,pi
wt=Path(sys.argv[sys.argv.index('--')+1])
src=wt/'SourceAssets/assets'
dest=wt/'SourceAssets/UE02'
images=dest/'maps'
images.mkdir(exist_ok=True,parents=True)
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
            return 'UE02/maps/'+file.name
        for socket in n.inputs:links.extend(socket.links)

def finish(m):
    n=next((n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'),None) if m.node_tree else None
    if not n:return dict(base=[.25]*3)
    result=dict(rough=.6,metal=0.0)
    for k,key in [('Base Color','c'),('Normal','n'),('Roughness','orm')]:
        img=texture(n,k)
        if img:result[key]=img
    if 'c' not in result:result['base']=list(n.inputs['Base Color'].default_value)[:3]
    if m.name=='PackedMaterial1':result['two']=True
    return result
def xrot(a):return M.Rotation(a,4,'X')
def yrot(a):return M.Rotation(a,4,'Y')
def zrot(a):return M.Rotation(a,4,'Z')
def ramp(a,b,v):
    f=max(0,min(1,(v-a)/(b-a)))
    return f*f*(3-2*f)
def skin(o):
    o.vertex_groups.clear()
    g=[o.vertex_groups.new(name=n) for n in names]
    for v in o.data.vertices:
        x,y,z=v.co;x=abs(x)
        a,b,w=0,1,ramp(101,125,z)
        if z>129 and x>13:
            arm=3 if v.co.x<0 else 5
            a,b,w=(1,arm,ramp(13,21.6,x)) if x<30 else (arm,arm+1,ramp(39,51,x))
        elif z>140:a,b,w=1,2,ramp(142.5,153,z)
        elif z<94:
            leg=7 if v.co.x<0 else 10
            if z>65:a,b,w=0,leg,1-ramp(77,94,z)
            elif z>20:a,b,w=leg,leg+1,1-ramp(42.5,56,z)
            else:a,b,w=leg+1,leg+2,1-ramp(5.8,14,z)
        if w<1:g[a].add([v.index],1-w,'REPLACE')
        if w>0:g[b].add([v.index],w,'REPLACE')

def rigged(parts,bone_data,frames):
    # All local bone frames use the same rest basis.
    bpy.ops.object.select_all(action='DESELECT')
    rig=bpy.data.objects.new('Armature',bpy.data.armatures.new('Armature'))
    sc.collection.objects.link(rig)
    rig.select_set(True);bpy.context.view_layer.objects.active=rig
    bpy.ops.object.mode_set(mode='EDIT')
    for name,loc,parent in bone_data:
        b=rig.data.edit_bones.new(name);b.head=V(loc);b.tail=V(loc)+V((0,4,0))
        if parent:b.parent=rig.data.edit_bones[parent]
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.ops.object.select_all(action='DESELECT')
    desc={}
    for obj in parts:
        obj.select_set(True)
        for i,m in enumerate(obj.data.materials):
            if not m:continue
            if m.name not in desc:desc[m.name]=(bpy.data.materials.new('Slot%03d'%len(desc)),finish(m))
            obj.data.materials[i]=desc[m.name][0]
    bpy.context.view_layer.objects.active=parts[0]
    if len(parts)>1:bpy.ops.object.join()
    mesh=parts[0];mesh.name=key+'Geo'
    mod=mesh.modifiers.new('Skin','ARMATURE');mod.object=rig;mesh.parent=rig
    rig.select_set(True)
    sc.unit_settings.system='METRIC';sc.unit_settings.scale_length=.01
    sc.render.fps=30;sc.frame_start=0;sc.frame_end=len(frames)-1
    for fi,frame in enumerate(frames):
        for name,transform in frame.items():
            b=rig.pose.bones[name]
            b.matrix_basis=transform
            for prop in ['location','rotation_quaternion','scale']:b.keyframe_insert(data_path=prop,frame=fi)
    print('ENCOUNTER',key,len(mesh.data.vertices),len(bone_data),list(desc.keys()),flush=True)
    sc.frame_set(0)
    bpy.ops.export_scene.fbx(filepath=str(dest/(key+'.fbx')),use_selection=True,object_types={'ARMATURE','MESH'},
        axis_forward='-Y',axis_up='Z',use_mesh_modifiers=True,add_leaf_bones=False,bake_anim=True,
        bake_anim_use_nla_strips=False,bake_anim_use_all_actions=False,bake_anim_simplify_factor=0,
        mesh_smooth_type='FACE',apply_unit_scale=True)
    (dest/(key+'.json')).write_text(json.dumps([d for m,d in desc.values()]))

names=['Hips','Chest','Head','LUpper','LLower','RUpper','RLower','LThigh','LShin','LFoot','RThigh','RShin','RFoot']
parents=[-1,0,1,1,3,1,5,0,7,8,0,10,11]
def undead(male):
    pivots=[(0,0,91),(0,0,113),(0,0,149),(-16,4,140),(-45,5,139),(16,4,140),(45,5,139),
        (-8,0,89),(-7,3.5,49.5),(-7,6.6,9),(8,0,89),(7,3.5,49.5),(7,6.6,9)]
    if male:
        transform=M.Translation((0,0,111.0))@M.Scale(43,4)@xrot(-pi/2)
        arm=next(o for o in sc.objects if o.type=='ARMATURE')
        keys=['Hips','Spine1','Head','RightArm','RightForeArm','LeftArm','LeftForeArm','RightUpLeg','RightLeg','RightFoot','LeftUpLeg','LeftLeg','LeftFoot']
        pivots=[transform@arm.matrix_world@next(b.head_local for b in arm.data.bones if ':'+n+'_' in b.name) for n in keys]
    for o in parts:
        world=o.matrix_world.copy()
        o.parent=None;o.modifiers.clear();o.matrix_world=M.Identity(4)
        o.data.transform(transform@world if male else world)
        print('ENCOUNTER bounds',key,[(round(min(v.co[j] for v in o.data.vertices),1),round(max(v.co[j] for v in o.data.vertices),1)) for j in range(3)])
        if not male:skin(o)
        else:
            table=[]
            for group in o.vertex_groups:
                n=group.name.split(':')[-1].split('_')[0]
                idx=keys.index(n) if n in keys else (4 if 'RightHand' in n else 6 if 'LeftHand' in n else 9 if 'RightToe' in n else 12 if 'LeftToe' in n else 2 if 'Head' in n else 1)
                table.append(idx)
            new=[o.vertex_groups.new(name=n) for n in names]
            for v in o.data.vertices:
                weights={}
                for w in v.groups:
                    i=table[w.group];weights[i]=weights.get(i,0)+w.weight
                for k,w in (weights or {1:1}).items():new[k].add([v.index],w,'REPLACE')
            for g in list(o.vertex_groups)[:len(table)]:o.vertex_groups.remove(g)
    frames=[]
    for frame in range(151):
        # Stagger, shamble, strike, recoil and throw are contiguous segments.
        p=2*pi*(frame-31)/36
        walk=31<=frame<=67
        swing=sin(p) if walk else 0
        sway=sin(frame*(pi/15))
        hit=max(0,sin((frame-69)*pi/27)) if 69<=frame<=96 else 0
        flinch=sin((frame-98)*pi/14) if 98<=frame<=112 else 0
        toss=sin((frame-114)*pi/36) if frame>=114 else 0
        pose={'Hips':M.Translation((2.3*swing,0,-1.9*abs(swing)+.47*sway))@zrot(swing*.085),
            'Chest':xrot(.174+.055*sway+.38*hit-.46*flinch-.19*toss)@zrot(-.16*swing-.35*toss),
            'Head':xrot(-.13+.048*sway)@yrot(-.15+.08*swing)@zrot(.12*sway)}
        for j,side in enumerate([-1,1]):
            sw=swing*side
            bend=(max(0,side*cos(p))*.43 if walk else 0)+.06
            pitch=.43*sw-.38*bend
            i=7+j*3
            pose[names[i]]=xrot(pitch)@yrot(side*.17 if male else 0)
            pose[names[i+1]]=xrot(bend)
            pose[names[i+2]]=xrot(-pitch-.5*bend)
            i=3+j*2
            droop=.59+side*.215+.18*sw-.71*hit-.15*flinch-(1.57*toss if j==0 else 0)
            pose[names[i]]=zrot(-side*(1.36+.08*sway))@yrot(side*(droop-(.96 if male else 0)))
            pose[names[i+1]]=yrot(-side*(.27+.11*sway+.35*hit))
        frames.append(pose)
    rigged(parts,[(n,pivots[i],names[parents[i]] if i else None) for i,n in enumerate(names)],frames)
def firstperson(longarm):
    def select(name):
        a=bpy.data.actions[name]
        for ob in sc.objects:
            d=ob.animation_data
            if not d:continue
            for track in d.nla_tracks:track.mute=True
            sl=next((s for s in a.slots if s.identifier[2:]==ob.name),None)
            if sl:
                d.action=a;d.action_slot=sl
    select('Draw' if longarm else 'Idle')
    sc.frame_set(240 if longarm else 1)
    if longarm:
        camera=zrot(pi/2)@M.Translation((-.020,-.113,-1.559))
    else:
        view=next(o for o in sc.objects if o.type=='CAMERA')
        camera=M(((0,0,-1,0),(-1,0,0,0),(0,1,0,0),(0,0,0,1)))@view.matrix_world.inverted()
    to_cm=M.Scale(100,4)@camera
    frames=[]
    data=[('Anchor',(0,0,0),None)]
    tracks={}
    # Sample skinning transforms directly. Keep separate rigid props on their own tracks.
    world={ob:ob.matrix_world.copy() for ob in parts}
    for i,ob in enumerate(parts):
        bound=next((m.object for m in ob.modifiers if m.type=='ARMATURE' and m.object),None)
        if bound and len(ob.vertex_groups):
            for g in ob.vertex_groups:
                if g.name not in bound.data.bones:continue
                b=bound.data.bones[g.name]
                label='B_'+bound.name+'_'+b.name
                if label not in tracks:
                    tracks[label]=(bound,b.name,(to_cm@bound.matrix_world@b.matrix_local).inverted_safe())
                    data.append((label,to_cm@bound.matrix_world@b.head_local,'Anchor'))
                g.name=label
        else:
            label='Item'+str(i)
            ob.vertex_groups.clear()
            ob.vertex_groups.new(name=label).add(list(range(len(ob.data.vertices))),1.0,'REPLACE')
            mat=to_cm@world[ob]
            tracks[label]=(ob,None,mat.inverted_safe())
            data.append((label,mat.translation.copy(),'Anchor'))
    # Timeline in frames at 30 Hz: ready 0, fire 1..22, reload 23..163, draw 164..194.
    for action,start,end,count in ([('Draw',240,240,1),('Fire',182,199,22),('Reload',1,88,141),('Draw',216,240,31)]
            if longarm else [('Idle',1,1,1),('Fire',1,16,22),('Reload_Full',1,113,141),('Equip',1,20,31)]):
        select(action)
        for i in range(count):
            ti=start+(end-start)*i/max(1,count-1)
            sc.frame_set(int(ti),subframe=ti-int(ti))
            pose={}
            for name,pos,parent in data[1:]:
                ob,bone,inv=tracks[name]
                mat=to_cm@ob.matrix_world
                if bone:mat=mat@ob.pose.bones[bone].matrix
                local=M.Translation(-pos)@mat@inv@M.Translation(pos)
                pose[name]=local
            frames.append(pose)
    for ob in parts:
        ob.animation_data_clear();ob.parent=None;ob.modifiers.clear();ob.constraints.clear()
        if ob.data.users>1:ob.data=ob.data.copy()
        ob.data.transform(to_cm@world[ob]);ob.matrix_world=M.Identity(4)
        if ob.name.startswith(('Main','Glove','TT33_Frame')):
            print('ENCOUNTER rest',ob.name,[(round(min(v.co[j] for v in ob.data.vertices),1),round(max(v.co[j] for v in ob.data.vertices),1)) for j in range(3)])
    rigged(parts,data,frames)

for key,filename in [('Walker','zombie_woman'),('Visitor','zombie'),('Field','field'),('Side','TT33')]:
    which=os.getenv('ENCOUNTER_PICK')
    if which and key not in which.split(','):continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    path=next(src.rglob(filename+'.glb'))
    bpy.ops.import_scene.gltf(filepath=str(path),import_pack_images=True)
    sc=bpy.context.scene
    parts=[o for o in sc.objects if o.type=='MESH' and o.active_material and not o.name.startswith('Nail')]
    if key in ('Walker','Visitor'):undead(key=='Visitor')
    else:firstperson(key=='Field')
