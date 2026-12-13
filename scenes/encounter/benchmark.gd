extends Node
## Opt-in exported-build sweep. Only wall-clock samples are used for frame time.
const CASES := [
	[0,0],[10,0],[30,0],[50,0],[80,0],[80,3],[80,4],
	[100,3],[100,4],[150,3],[150,4],[210,0],[210,4],
	[80,4,"no_motion"],[80,4,"no_mesh"],[80,4,"repeat"]
]
const WARMUP := 2.0
const LEG := 1.6
var street
var cases := CASES.duplicate(true)
var row := -1
var last := 0
var start := 0
var segment := -1
var samples: Array[float] = []
var cpu: Array[float] = []
var gpu: Array[float] = []
var legs: Array = [[],[],[]]
var screen: RID
var output: FileAccess
var mode := "all"

func _ready() -> void:
	street = get_parent()
	if OS.get_cmdline_user_args().has("--stress-only"):
		cases = [[80,0],[80,4],[150,3],[150,4],[210,0],[210,4],[210,4,"no_motion"],[210,4,"repeat"]]
	screen = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(screen,true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	street.hud.hide()
	var path := "user://street_benchmark_%d.csv" % Time.get_unix_time_from_system()
	output = FileAccess.open(path,FileAccess.WRITE)
	_line("walkers,weather,mode,frames,median_ms,p95_ms,over_16_67_pct,over_33_33_pct,viewport_cpu_ms,viewport_gpu_ms,vram_mib,arcade_p95,crossing_p95,above_p95")
	print("BENCHMARK FILE ", ProjectSettings.globalize_path(path))

func _line(s: String) -> void:
	print("MEASURE ",s)
	if output:
		output.store_line(s)
		output.flush()

func _next() -> void:
	row += 1
	if row >= cases.size():
		if output:
			output.close()
		get_tree().quit()
		set_process(false)
		return
	var config: Array = cases[row]
	mode = config[2] if config.size()>2 else "all"
	street.population = config[0]
	street.set_weather(config[1])
	street.reset_encounter()
	street.player.set_physics_process(false)
	street.player.position = Vector3(-21,0.02,-6.6)
	street.set_view(1)
	street.hands.show()
	for actor in street.walkers:
		if mode == "no_motion":
			actor.set_physics_process(false)
		elif mode == "no_mesh":
			actor.pose.hide()
	street.noise(street.player.position,"benchmark",95)
	segment = -1
	samples.clear()
	cpu.clear()
	gpu.clear()
	legs = [[],[],[]]
	start = Time.get_ticks_usec()
	last = start

func _process(_delta: float) -> void:
	if row < 0:
		if street.active:
			_next()
		return
	var now := Time.get_ticks_usec()
	var t := (now-start)*0.000001-WARMUP
	var ms := (now-last)*0.001
	last = now
	var index := clampi(floori(t/LEG),0,2)
	var part := clampf(t/LEG-index,0,1)
	var cam: Camera3D = street.viewpoint
	if segment != index:
		segment = index
		cam.reset_physics_interpolation()
		street.hands.visible = index < 2
	if index == 0:
		cam.position = Vector3(-25+6*part,1.62,-6.6)
		cam.look_at(Vector3(1,1.7,-6.3))
	elif index == 1:
		cam.position = Vector3(0.1+2.0*part,1.62,0.27)
		cam.look_at(Vector3(-20,1.8,-2.1))
	else:
		cam.position = street.ROOF+Vector3(3*part,0,0)
		cam.look_at(Vector3(-9,2.8,-1))
	if t < 0:
		return
	samples.append(ms)
	legs[index].append(ms)
	cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(screen))
	gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(screen))
	if t >= LEG*3:
		_line("%d,%s,%s,%d,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.1f,%.2f,%.2f,%.2f" % [
			street.population,street.NAMES[street.mode],mode,samples.size(),_pct(samples,0.5),
			_pct(samples,0.95),_slow(1000.0/60),_slow(1000.0/30),_pct(cpu,0.5),_pct(gpu,0.5),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)/1048576.0,
			_pct(legs[0],0.95),_pct(legs[1],0.95),_pct(legs[2],0.95)])
		_next()

func _pct(values: Array,q: float) -> float:
	if values.is_empty():
		return -1
	values.sort()
	return values[ceili(values.size()*q)-1]

func _slow(limit: float) -> float:
	var count := 0
	for ms in samples:
		if ms > limit:
			count += 1
	return 100.0*count/samples.size()
