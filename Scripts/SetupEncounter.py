import unreal as u
lib=u.EditorAssetLibrary
base='/Game/Taipei/PrivateLibrary/Encounter/'
for name in ('Walker','Visitor'):
    actor=lib.load_asset(base+name+'/'+name)
    n=u.StreetImportLibrary.fit_walker_physics(actor)
    if n<8:raise RuntimeError('Missing articulated physics for '+name+' '+str(n))
    lib.save_loaded_asset(actor.get_editor_property('physics_asset'),False)
    lib.save_loaded_asset(actor,False)
    u.log('STREET PASS '+name+' '+str(n)+' bodies')
levels=u.get_editor_subsystem(u.LevelEditorSubsystem)
actors=u.get_editor_subsystem(u.EditorActorSubsystem)
if not levels.load_level('/Game/Taipei/PrivateLibrary/Street/L_TaipeiStreet'):raise RuntimeError('street')
nav=next((a for a in actors.get_all_level_actors() if isinstance(a,u.NavMeshBoundsVolume)),None)
if not nav:
    nav=actors.spawn_actor_from_class(u.NavMeshBoundsVolume,u.Vector(0,0,130))
    nav.set_actor_label('Street walkable area')
    nav.set_actor_scale3d(u.Vector(52,33,3))
u.log('STREET PASS nav '+str(nav.get_actor_bounds(False)))
if nav.get_actor_bounds(False)[1].x<4500: raise RuntimeError('Brush construction required')
# Named actors are created once, leaving subsequent hand edits intact.
labels={a.get_actor_label() for a in actors.get_all_level_actors()}
def overlay(name,i,x,y,z,half,rot):
    label='UE02_'+name+'_'+str(i)
    if label in labels:return
    mat=lib.load_asset(base+'FX/'+name)
    if not mat:raise ValueError(name)
    actor=actors.spawn_actor_from_class(u.DecalActor,u.Vector(x*100,y*100,z),u.Rotator(pitch=-90,yaw=rot))
    actor.set_actor_label(label)
    actor.set_folder_path('Street/Surface detail')
    comp=actor.get_component_by_class(u.DecalComponent)
    comp.set_editor_property('decal_size',u.Vector(3,half,half))
    comp.set_editor_property('sort_order',2 if name=='Manhole' else 1)
    comp.set_decal_material(mat)
for i,x in enumerate([-51,-38,-25,-12,12,25,38,51]):
    overlay('Manhole',i,x,2.32 if x>0 else -2.32,2.1,58,13*i)
for i,(x,y) in enumerate([(-30,-1.12),(-27,4.75),(-14,-1.38),(-4.73,12.03),(1.91,-13.5),(11,4.2),(22.77,1.43),(32.3,-4.56),(39,2.2)]):
    overlay('Asphalt',i,x,y,.65,96+i%3*13,88+i%2*173)
for i,(x,y) in enumerate([(-20.6,-2.62),(-15.7,-5.22),(-29.1,7.1),(-17.8,6.44),(11.6,-5.97),(20,-6.25),(22.88,-7.12),(23.63,-5.24),(-3,-28.6),(30,-6.84)]):
    overlay('Rubble',i,x,y,1.5,100+i%4*16,i*105)
if not levels.save_current_level():raise RuntimeError('Street not saved')
