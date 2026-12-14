extends Node
## Short, original sound cues. Generate each sample once and allow overlapping steps.
const RATE := 22050
const CUES := {
	# Frequency, length, noise fraction, gain

	"jump": [158, 0.145, 0.70, 0.14],
	"hurt": [67, 0.30, 0.24, 0.38],
	"ping": [1060, 0.13, 0.03, 0.12],
	"gate": [660, 0.16, 0.0, 0.09],
	"finish": [900, 0.55, 0.0, 0.16],
}
var sounds := {}
var voices: Array[AudioStreamPlayer] = []
var next := 0
var left_step := false
const STEPS := {
	"run_a": preload("res://assets/audio/city/run_a.wav"),
	"run_b": preload("res://assets/audio/city/run_b.wav"),
	"sprint_a": preload("res://assets/audio/city/sprint_a.wav"),
	"sprint_b": preload("res://assets/audio/city/sprint_b.wav"),
	"stride": preload("res://assets/audio/city/stride.wav")
}

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 420
	for key in CUES:
		sounds[key] = _create_sound(CUES[key], rng)
	for i in 6:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	get_parent().cue.connect(_on_cue)

func step_key(sprint: bool, pace: float) -> String:
	if sprint:
		return "sprint_a" if left_step else "sprint_b"
	if pace < 3.6:
		return "stride"
	return "run_a" if left_step else "run_b"

func _on_cue(key: String) -> void:
	var voice := voices[next]
	next = (next + 1) % voices.size()
	if key == "step":
		var actor = get_parent()
		left_step = not left_step
		voice.stream = STEPS[step_key(actor.sprinting, actor.speed)]
		voice.volume_db = -14.0 if actor.sprinting else -18.0
		voice.pitch_scale = randf_range(0.92, 1.06)
	else:
		voice.stream = sounds[key]
		voice.volume_db = 0
		voice.pitch_scale = 1.0
	voice.play()

func _create_sound(spec: Array, rng: RandomNumberGenerator) -> AudioStreamWAV:
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	var samples := int(RATE * spec[1])
	var data := PackedByteArray()
	data.resize(samples * 2)
	var noise := 0.0
	for i in samples:
		var phase := float(i) / samples
		var envelope := minf(1, phase * 30) * pow(1 - phase, 3) * float(spec[3])
		var tone := sin(TAU * spec[0] * i / RATE * (1 - phase * 0.16))
		noise = lerpf(noise, rng.randf_range(-1, 1), 0.33)
		data.encode_s16(i * 2, int(32767 * envelope * lerpf(tone, noise, spec[2])))
	clip.data = data
	return clip
