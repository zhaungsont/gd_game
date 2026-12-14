"""UE01 independent greybox, created once. Refuse to overwrite any existing level."""
from pathlib import Path
import os,json,math,random
import unreal as u
lib=u.EditorAssetLibrary
api=u.get_editor_subsystem(u.EditorActorSubsystem)
levels=u.get_editor_subsystem(u.LevelEditorSubsystem)
root='/Game/Taipei/PrivateLibrary/Street'
world=root+'/'+os.environ.get('STREET_LEVEL','L_TaipeiStreet')
rng=random.Random(187)
rand=rng.uniform
pick=rng.choice
if lib.does_asset_exist(world):
    raise RuntimeError('Choose a new STREET_LEVEL name. Existing maps are never regenerated in place.')
stage=Path(u.Paths.convert_relative_path_to_full(u.Paths.project_dir()))/'SourceAssets/UE01'
expected=set()
for fn in ['models','street']:
    expected.update(json.loads((stage/(fn+'.json')).read_text(encoding='utf8')))
missing=[name for name in expected if not lib.does_asset_exist(root+'/Meshes/'+name)]
if missing:raise RuntimeError('Import the missing meshes first: '+str(missing))
if not levels.new_level(world): raise RuntimeError(world)
counts={}
meshes={}
serial=0
def vec(x,y,z):return u.Vector(x*100,y*100,z*100)
def spawn(cls,x,y,z,yaw=0,pitch=0,roll=0):
    a=api.spawn_actor_from_class(cls,vec(x,y,z),u.Rotator(roll=roll,pitch=pitch,yaw=yaw))
    if not a:raise ValueError(str(cls))
    a.set_actor_location_and_rotation(vec(x,y,z),u.Rotator(roll=roll,pitch=pitch,yaw=yaw),False,True)
    return a
def label(a,name,folder):
    global serial
    serial+=1
    a.set_actor_label(name+'_'+str(serial))
    a.set_folder_path('Street/'+folder)
def add(key,x=0,y=0,z=0,yaw=0,s=1,group='Street furniture',solid=True,tilt=0,roll=0):
    if key not in meshes:
        name=root+'/Meshes/'+key
        if not lib.does_asset_exist(name):raise RuntimeError(name)
        meshes[key]=lib.load_asset(name)
    a=spawn(u.StaticMeshActor,x,y,z,yaw,tilt,roll)
    c=a.static_mesh_component
    c.set_static_mesh(meshes[key])
    if not solid:c.set_collision_enabled(u.CollisionEnabled.NO_COLLISION)
    if s!=1:a.set_actor_scale3d(u.Vector(*s) if type(s)==tuple else u.Vector(s,s,s))
    label(a,key,group)
    counts[key]=counts.get(key,0)+1
    return a

start=spawn(u.PlayerStart,-32.7,1.14,1.05,-2.8,-3)
label(start,'West approach','Route')
sun=spawn(u.DirectionalLight,-5,1,22,177,-28)
label(sun,'Sun','Light')
dc=sun.get_component_by_class(u.DirectionalLightComponent)
dc.set_mobility(u.ComponentMobility.MOVABLE)
dc.set_intensity(15.0)
dc.set_light_color(u.LinearColor(1,.69,.395,1))
dc.set_editor_property('atmosphere_sun_light',True)
dc.set_editor_property('light_source_angle',1.42)
sky=spawn(u.SkyAtmosphere,0,0,0)
label(sky,'Atmosphere','Light')
fog=spawn(u.ExponentialHeightFog,0,0,-1)
fc=fog.get_component_by_class(u.ExponentialHeightFogComponent)
fc.set_mobility(u.ComponentMobility.MOVABLE)
fc.set_editor_property('fog_density',.023)
fc.set_editor_property('fog_height_falloff',.19)
fc.set_editor_property('enable_volumetric_fog',True)
fc.set_editor_property('volumetric_fog_distance',11500.)
label(fog,'Haze','Light')
sk=spawn(u.SkyLight,0,0,26)
sc=sk.get_component_by_class(u.SkyLightComponent)
sc.set_mobility(u.ComponentMobility.MOVABLE)
sc.set_editor_property('real_time_capture',True)
sc.set_intensity(2.15)
label(sk,'Sky capture','Light')
cloud=spawn(u.VolumetricCloud,0,0,0)
label(cloud,'Clouds','Light')
def bulb(x,y,z,color,power,r,tag='Shop'):
    actor=spawn(u.PointLight,x,y,z)
    li=actor.get_component_by_class(u.PointLightComponent)
    li.set_mobility(u.ComponentMobility.MOVABLE)
    li.set_cast_shadows(False)
    li.set_light_color(u.LinearColor(*color,1))
    li.set_intensity(power)
    li.set_attenuation_radius(r*100)
    li.set_editor_property('source_radius',16.)
    label(actor,tag,'Light')
for key in ['Boulevard','Guideway','Scatter','Wires','Signals']:
    add(key,group='Infrastructure',solid=key in ['Boulevard','Guideway'])
for i in range(-2,3):add('taipei_mrt_matra_val_256',28,-2+i*9.68,8.685,180 if i<0 else 0,group='MRT')
# The independently selectable buildings have open, covered footways at ground level.
for side,seq in [(-1,[4,2,6,0,3,7,1,5]),(1,[7,4,1,5,6,3,2,0])]:
    for j,x in enumerate([-42.3,-32.3,-22.3,-12.3,12.3,22.3,32.3,42.3]):
        if side==1 and x==22.3:continue
        if side==-1 and x==22.3:continue
        if (side==-1 and x==-42.3) or (side==1 and x==42.3):continue
        v=seq[j]
        add('Arcade'+str(v),x,11.22*side,0,180 if side>0 else 0,group='Shophouses')
        bulb(x,side*9.85,3.34,(1,.53,.23) if j%2 else (.47,.86,1),21,4.2)
        if v in [0,1,2,3,5]:
            bulb(x+side*2.4,side*13.16,3.1,(1,.69,.41),42,4.8)
        if j%2:add('Poster',x+4.85*side,side*8.05,1.04,180 if side>0 else 0,group='Notices',solid=False)
    for j,x in enumerate([-43,-25,-8.05,8.1,25.8,44]):
        add('tw_pole',x,side*7.75,.13,90 if side>0 else -90,group='Power')
        if j%2==0:add('tw_transformer',x+.82,side*7.95,.16,0,group='Power')
    for x in [-34,-16,15,36]:
        add('bridge_street_light_3',x,side*7.49,.06,side*90,group='Power')
    for x in [-36,-19,13,31]:
        add('hydrant',x,side*7.99,.17,pick([0,180]),.76)
    for j in range(3):
        add('Highrise',-37+j*32,side*32,0,0 if side<0 else 180,(1,1,rand(.67,1.35)),'Skyline')
    for j,x in enumerate([-30,-12,12,28,44]):
        add('asia_building',x,side*24.8,0,pick([0,90,180]),rand(.68,.87),'Second row')
    for i in [-1,1]:
        add('mall_building_fbx',i*18,side*35,0,90*i,1.04,'Side streets')
    add('traffic_light',side*7.83,-side*7.92,.15,side*90)
    add('tw_recycling_bins',-14+side*1.4,side*8.55,.17,180 if side>0 else 0)
    add('tw_recycling_bins',16,side*8.49,.17,180 if side>0 else 0)
    for j,k in enumerate(['noentry','nopark','crossing']):
        add(k,[-25,-8.05,8.1][j]-.18,side*7.63,2.52,90,solid=False)
add('house_in_taipei_street',-42.9,-13.6,0,0,group='Shophouses')
add('house_in_taipei_street',42.9,13.52,0,180,group='Shophouses')
add('house_in_taipei_street',19.2,19.5,0,-90,group='MRT')
add('asian',-4,-46,0,0,1,'Side streets')
add('asian',53,1,0,90,.98,'East terminus')
add('Highrise',76,17,0,90,(1.5,1,.75),'Skyline')
add('Highrise',68,-18,0,90,(1.1,1.4,1.34),'Skyline')
add('Highrise',-65,1,0,-90,(1.4,1.1,1.18),'Skyline')
for i,(x,y,angle) in enumerate([(22.3,-12,90),(-52,-8,10),(-53,2,115),(-52,13,150),(4,40,180),(-4,42,20),(-3,-30,90),(7,-35,0),(29,22,90)]):
    add('ruin'+str(i),x,y,-.14,angle,1.28,'Collapse')
add('road_traffic_sign',-1,23,0,90,1,'Side streets')
add('speed_bump',19,0,.011,90,1,'MRT')
# Collided vehicles, with gaps wide enough for the player on both kerbs.
def vehicle(k,x,y,h,sc=1):add(k,x,y,.024,h,sc,'Vehicles')
for k,x,y,h in [('destroyed_bus_01',-17.7,-4.21,8),('tw_delivery_truck',-21.65,5.32,117),
        ('sedan',-10.4,1.55,-29),('ambulance',-2.5,4.38,-64),('toyota_alphard_2025',-4,-12.75,91),
        ('generic_sedan_car',7.6,-2.84,74),('toyota_fortuner_2021',11.84,5.09,-103),
        ('2022_suzuki_ertiga',-38.2,-5.38,91),('tw_delivery_truck',20.85,-5.18,-73),
        ('sedan',25,1,-17),('generic_sedan_car',-3,17,-16),('ambulance',33.6,-2.04,168),
        ('toyota_alphard_2025',39.3,3.66,172),('sedan',-2,-24.75,69),('2022_suzuki_ertiga',34.18,5,89)]:
    vehicle(k,x,y,h)
for side in [-1,1]:
    for i,x in enumerate([-35.3,-33.7,-31.7,-30.3,-29.26,-28.18,-26.95,-25.84,-11,-9.6,10.22,15.7,16.96,18.04,23,29,31.4]):
        if (side<0 and -27<x<-9) or (side==1 and x in [-31.7,10.22]) or i==1:continue
        if x>14 and rng.random()<.23:continue
        k=['tw_scooter3','tw_electric_scooter','ola_electric_scooter_black_color','tw_scooter3','scooter'][i%5]
        vehicle(k,x,side*rand(5.72,6.24),(-90 if k=='scooter' else 0)+rand(-24,19)+(180 if side==1 else 0))
    for j in range(7):
        add('bollard',side*7.51,side*(9.22+j*1.55),.13,0)
    for i in range(12):
        xx=pick([-37,-26,-16,11,15,28,39])+rand(-1.6,1.6)
        add(pick(['trash','trash2','cardboard','boxes','garbage_bags']),xx,side*7.15,.01,rand(0,360),rand(.38,.74),'Litter')
for i in range(6):add('cone',-25.15+1.14*i,-2.37+.16*i,.016,rand(0,90),1.2,'Cordons')
for k,x,y,h,s in [
 ('tw_plastic_chair0',-23.1,8.86,27,1),('tw_plastic_chair1',-22.28,9.18,13,1),('tw_plastic_chair2',-20.98,8.7,170,1),
 ('bin',-17.22,8.52,18,1),('first_aid',-3.58,1.19,62,1),('body_bag',-1.58,1.89,-56,1),('body_bag',-.89,2.56,-63,.96),
 ('carton',-20.18,3.13,-19,1),('carton',-19.19,3.91,37,.9),('jerry_can',-17.55,3.78,42,1),('tarp',-16.59,5.4,16,.78),
 ('crate',-32,-4.41,7,.89),('sack',-30.02,-4.27,-16,.91),('boxes',-19,5.12,34,.85),('gas_bottle_red',-15.03,3.96,49,1),
 ('oil_barrel',-18.39,3.8,0,1),('tires',-11.82,-2.11,-45,.9),('drum',-26.5,-3.27,0,.86),
 ('bent_barrier',-5.1,-3.44,15,1),('ped_barrier',-6.5,4.98,19,1),('barrel',-8.12,3.7,-20,1),
 ('barricade',-11.75,4.41,-29,1),('concrete_barrier',-11.54,5.58,12,1.1),('full_cone',-19,2.75,28,1),
 ('concrete_barrier',-24,2.59,-18,1),('barricade',-19.81,-1.53,41,1),('full_cone',-13.26,3.5,61,1),
 ('wooden_barrier',13.3,-3.06,85,.74),('steel_obstacle',14.36,-.72,47,1),('steel_obstacle',15.5,1.19,8,1),
 ('sandbags',17.48,-3.27,90,.78),('Quarantine',14,-4.3,93,1),('Detour',-4.65,-8,8,.78),
 ('barbed_wire',17.52,-3.27,90,1),('pile',-12,-4,0,.77),('construction',21.34,-6.11,42,1.3),
 ('rubble',22.33,-7.31,0,1.15),('a_pile_of_clay',25,-5.7,90,.8),('rubble',9,-5.61,115,.72),
 ('trash',-24.16,6.18,138,.64),('boxes',-26.38,7.73,-9,.78)]:
    add(k,x,y,1.02 if k=='barbed_wire' else (.167 if abs(y)>7.65 else .022),h,s,'Aftermath')
for i in range(14):
    x=rand(-22,24);y=rand(-5,5)
    if -1<y<1:continue
    add(pick(['trash2','cardboard','rubble','construction','tires']),x,y,.02,rand(0,358),rand(.15,.41),'Litter',False)
for i,(x,y) in enumerate([(-29.2,-8.43),(-18.51,8.44),(12.6,-8.43),(14.13,8.47),(21,-8.67),(30,8.54)]):
    add('Planter',x,y,.16)
    for j in range(4):add('potato_plants_collection'+str(j),x-.86+j*.54,y,.66,rand(0,360),rand(.91,1.32),'Planting',False)
for x,y in [(-30,8.98),(-14.5,-8.92),(-18.6,5.84),(17.46,8.96),(27.9,-9.62),(-26.44,-7.94),(-32.32,-9.1)]:
    add('Baskets',x,y,.16 if abs(y)>7.5 else .017,rand(-22,22),group='Deliveries')
for x,y in [(-30,2.02),(-27.56,-2.82),(-18.79,1.67),(-16,5.92),(-4.37,-2.82),(3.74,3.38),(9,-3),(14,5),(20,-1),(32,5.24)]:
    add('Notices',x,y,.029,rand(0,360),rand(.61,1.05),'Litter',False)
# Localized lamps. The streetlight pools define the route under the elevated tracks.
for x,y in [(-29,-4.6),(-25.6,5.45),(-6.7,5.14),(7.2,-4.12),(24.8,-3),(31.4,4.42)]:
    bulb(x,y,5.97,(.26,.55,1) if x<0 or y>0 else (1,.43,.17),76,9.1,'Road lamp')
bulb(-2.9,4.25,2.99,(1,.023,.007),34,3.68,'Ambulance')
bulb(-4.4,1.72,1.57,(.073,.31,1),14,3.13,'Ambulance')
bulb(23.5,9.68,3.24,(.4,.91,1),32,5.2,'Metro')
bulb(-17.74,-4.18,1.64,(1,.32,.065),22,3.55,'Bus')
# The sourced grunge is a projected material. Keep the projection too shallow to cover cars.
def mark(x,y,z,w,h,mat,pitch=-90,yaw=0,roll=0):
    a=spawn(u.DecalActor,x,y,z,yaw,pitch,roll)
    comp=a.get_component_by_class(u.DecalComponent)
    comp.set_editor_property('decal_size',vec(.08,w,h))
    comp.set_decal_material(lib.load_asset(root+'/Masters/'+mat))
    label(a,mat,'Stains')
for x,y in [(-29.7,3.1),(-29,-5),(-23.45,-3.42),(-24.5,4.25),(-26,1.23),(-17.68,1.38),(-19.96,-2.21),(-11,2.4),(-8,-1.17),(-1,2),(-3,4),(1.73,2.83),(12,2.1),(22.46,-6.33),(26.5,-4.6),(22.4,1.26),(36,2.6)]:
    mark(x,y,.028,rand(.4,1.7),rand(.91,2.6),'RoadSoot',yaw=rand(0,359))
for side in [-1,1]:
    for x in [-35,-30.4,-26,-16.89,-8.72,12,20,24.93,28,39]:
        mark(x,side*7.4,.019,.79,2.6,'RoadSoot',yaw=90)
    for x in [-32.3,-22.3,-12.3,12.3,32.3]:
        mark(x,side*8.07,.732,.22,.61,'ConcreteStain',0,90*side)
# Aim the editor viewport down the boulevard too.
if not getattr(u,"is_running_commandlet",lambda: True)():
    u.get_editor_subsystem(u.UnrealEditorSubsystem).set_level_viewport_camera_info(vec(-32.7,1.14,1.72),u.Rotator(pitch=-3,yaw=-2.8))
if not levels.save_current_level():raise RuntimeError('Could not save study')
u.log(f'STREET DONE {world} {serial} actors, {len(counts)} distinct meshes')
path=Path(u.Paths.convert_relative_path_to_full(u.Paths.project_saved_dir()))/'StreetCounts.json'
path.write_text(json.dumps(counts,sort_keys=True,indent=2))
