extends SceneTree
## Standalone trial of delayed effects and propagation over ordinary scenery.
var site
var player
var bottle
var checks := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		print("FAIL   ",label)
		failed += 1

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func trial() -> void:
	change_scene_to_file("res://scenes/environment/interaction.tscn")
	await ticks(30)
	site = current_scene
	player = site.player
	bottle = site.bottles[0]

func _run() -> void:
	await trial()
	check(site.bottles.size()==1 and bottle.name=="RedBottle","one red model")
	player.reset_at(Vector3(-20.67,0.01,-3.19))
	player.eye.rotation.x = -0.32
	await ticks(5)
	site._resolve()
	check(site.burning.has(bottle),"direct hit starts burning")
	if not site.burning.has(bottle):
		quit(1)
		return
	await ticks(63)
	var age: float = site.burning[bottle].age
	site._resolve()
	check(site.burning[bottle].age==age,"second hit does not extend countdown")
	check(site.surfaces.patches.size()==1,"pavement lights beneath source")
	site.travel()
	await ticks(3)
	var paused: float = site.burning[bottle].age
	var ground: float = site.surfaces.patches.values()[0].age
	await ticks(225)
	check(bottle.visible and site.burning[bottle].age==paused,"distance pauses countdown")
	check(site.surfaces.patches.values()[0].age==ground,"distance pauses pavement")
	site.travel()
	await ticks(110)
	check(site.surfaces.patches.size()>8,"grows outward on scenery")
	check(bottle.visible and site.burning[bottle].age<3,"no early explosion")
	for i in 16:
		if not site.burning.has(bottle):
			break
		age = site.burning[bottle].age
		await ticks(1)
	check(absf(age+1.0/60-3.0)<0.001,"three active seconds")
	check(not bottle.visible and bottle.collision_layer==0 and not site.burning.has(bottle),"bottle consumed")
	check(player.hp==55,"nearby player takes a single burst")
	check(not site.windows[0].visible and site.alarm_used,"exposed shop glass and alarm react")
	check(site.walkers[0].memory>0,"walkers hear the event")
	site._hit(bottle)
	check(not site.burning.has(bottle),"spent prop cannot explode twice")
	site.travel()
	await ticks(3)
	site.travel()
	await ticks(3)
	check(not bottle.visible and bottle.freeze,"return keeps spent prop inert")

	await trial()
	check(bottle.visible and not site.burning and not site.surfaces.patches,"reset removes all fires")
	player.reset_at(Vector3(-28,0.02,0))
	site.surfaces.seed_at(Vector3(-20.67,0,-4.2))
	await ticks(35)
	check(not site.burning.has(bottle),"distant flame takes time to reach prop")
	await ticks(99)
	check(site.burning.has(bottle),"approaching surface fire ignites bottle")
	await ticks(187)
	check(not bottle.visible and player.hp==100,"fire route triggers explosion at a distance")
	await ticks(625)
	check(site.surfaces.patches.is_empty(),"waves expire without feeding back forever")

	await trial()
	var ground_fire = site.surfaces
	player.reset_at(Vector3(-26,0.02,0))
	ground_fire.seed_at(Vector3(-26,0,0))
	var start = ground_fire.patches.keys()[0]
	await ticks(20)
	check(player.hp==90,"ordinary street fire hurts on contact")
	player.reset_at(Vector3(-30,0.02,0))
	await ticks(146)
	check(ground_fire.patches.size()>12 and ground_fire.patches.size()<=41,"finite outward wave")
	var t: float = ground_fire.patches[start].age
	ground_fire.seed_at(Vector3(-26,0,0))
	check(ground_fire.patches[start].age==t,"repeat contact leaves patch age alone")
	await ticks(433)
	check(ground_fire.patches.has(start),"ground lasts for ten seconds")
	await ticks(1)
	check(not ground_fire.patches.has(start) and ground_fire.patches.size()>0,"each patch has independent expiry")
	await ticks(155)
	check(ground_fire.patches.is_empty(),"last ring extinguishes")

	await trial()
	player.reset_at(Vector3(-33.1,0.01,0))
	site.surfaces.seed_at(Vector3(-33.5,0,0))
	check(site.surfaces.patches.is_empty(),"no ignition inside shelter")
	site.surfaces.seed_at(Vector3(-31.1,0,0))
	await ticks(155)
	var outside := true
	for patch in site.surfaces.patches.values():
		outside = outside and not site.sheltered(patch.point)
	check(outside and player.hp==100,"shelter blocks spreading flames")
	bottle.freeze = true
	bottle.position = Vector3(-31,0.46,0)
	site.ignite(bottle)
	await ticks(190)
	check(not bottle.visible and player.hp==100,"safehouse protects against nearby explosion")

	await trial()
	player.reset_at(Vector3(-22.3,0.02,-9.6))
	site.surfaces.seed_at(Vector3(-22.3,0,-7.0))
	await ticks(155)
	var blocked := true
	for patch in site.surfaces.patches.values():
		blocked = blocked and patch.point.z > -8.12
	check(blocked and player.hp==100,"closed storefront blocks propagation")
	site.surfaces.seed_at(Vector3(-21.14,0,-11.9))
	await ticks(3)
	var raised := false
	for patch in site.surfaces.patches.values():
		raised = raised or patch.point.y > 0.75
	check(raised,"ordinary tabletop can burn")

	await trial()
	player.reset_at(Vector3(-17.9,0.02,-9.0))
	bottle.freeze = true
	bottle.position = Vector3(-16.82,0.46,-10.87)
	site.ignite(site.crates[0])
	await ticks(53)
	check(site.burning.has(bottle),"direct spread from a crate")
	bottle.position = Vector3(-33.0,0.46,0)
	await ticks(185)
	check(not site.burning.has(bottle) and bottle.visible and not bottle.has_meta("spent"),"shelter extinguishes a burning prop")
	print("FIRE TRIAL    ",checks," checks    ",failed," failed")
	quit(1 if failed else 0)
