extends Node3D

const SKY := [
	# Sky, horizon, ambient, strength, sun, power, altitude, fog.
	["4287bd","d1e3e7","c6d8f8",0.65,"ffe6c6",1.6,-48,0.0035],
	["849199","c4c6c6","e2e6ed",0.82,"fff6e4",0.27,-61,0.007],
	["666994","ffa773","b4b6ed",0.5,"ff9e52",1.65,-11,0.006],
	["0f172c","30415d","94a7ce",0.12,"8cabf7",0.105,-53,0.007],
	["101822","354455","a4b9d8",0.125,"93b9d5",0.055,-57,0.016],
]
var env: Environment
var sun: DirectionalLight3D
var asphalt: ShaderMaterial
var rain := GPUParticles3D.new()

func setup(world: Environment, source: DirectionalLight3D, surface: ShaderMaterial) -> void:
	env = world
	sun = source
	asphalt = surface
	env.glow_enabled = true
	env.glow_intensity = 0.52
	env.ssao_enabled = true
	env.ssao_radius = 0.64
	env.ssao_intensity = 1.6
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(23,0.1,4.72)
	process.direction = Vector3(-0.15,-1,0)
	process.spread = 1
	process.initial_velocity_min = 16.0
	process.initial_velocity_max = 21.0
	process.gravity = Vector3(0,-9.8,0)
	var streak := BoxMesh.new()
	streak.size = Vector3(0.005,0.19,0.005)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("afc6e056")
	mat.proximity_fade_enabled = true
	mat.proximity_fade_distance = 0.7
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	streak.material = mat
	rain.amount = 11500
	rain.lifetime = 1.15
	rain.preprocess = 1.14
	rain.process_material = process
	rain.draw_pass_1 = streak
	rain.visibility_aabb = AABB(Vector3(-29,-24,-6),Vector3(58,27,12))
	rain.emitting = false
	add_child(rain)

func follow(pos: Vector3) -> void:
	rain.position = Vector3(pos.x,19,0)

func apply(index: int) -> void:
	var preset: Array = SKY[index]
	var sky: ProceduralSkyMaterial = env.sky.sky_material
	sky.sky_top_color = Color(preset[0])
	sky.sky_horizon_color = Color(preset[1])
	sky.ground_horizon_color = Color(preset[1])
	env.ambient_light_color = Color(preset[2])
	env.ambient_light_energy = preset[3]
	sun.light_color = Color(preset[4])
	sun.light_energy = preset[5]
	sun.rotation_degrees = Vector3(preset[6],-66,0)
	env.fog_light_color = Color(preset[1])
	env.fog_density = preset[7]
	env.ssr_enabled = index == 4
	asphalt.set_shader_parameter("wetness",1.0 if index == 4 else 0.0)
	rain.visible = index == 4
	rain.emitting = rain.visible
	if rain.emitting:
		rain.restart()
