extends Node
## Retro sound effects generated in code (no audio files needed).
## Each sound is a list of segments: [start Hz, end Hz, seconds, wave, volume].
## Waves: "square", "saw", "sine", "noise".

const RATE := 22050

var muted := false
var _streams := {}
var _players := []
var _next := 0


func _ready() -> void:
	_streams["click"] = _make([[660.0, 990.0, 0.04, "square", 0.22]])
	_streams["buy"] = _make([
		[523.0, 523.0, 0.06, "square", 0.25],
		[659.0, 659.0, 0.06, "square", 0.25],
		[784.0, 784.0, 0.12, "square", 0.25]])
	_streams["error"] = _make([[150.0, 110.0, 0.2, "square", 0.25]])
	_streams["crash"] = _make([[1800.0, 120.0, 0.7, "noise", 0.45]])
	_streams["event"] = _make([
		[988.0, 988.0, 0.08, "sine", 0.45],
		[0.0, 0.0, 0.04, "sine", 0.0],
		[988.0, 988.0, 0.08, "sine", 0.45],
		[740.0, 740.0, 0.14, "sine", 0.45]])
	_streams["overclock"] = _make([[220.0, 1200.0, 0.35, "saw", 0.22]])
	_streams["clean"] = _make([[6000.0, 1500.0, 0.3, "noise", 0.25]])
	_streams["win"] = _make([
		[523.0, 523.0, 0.1, "square", 0.25],
		[659.0, 659.0, 0.1, "square", 0.25],
		[784.0, 784.0, 0.1, "square", 0.25],
		[1047.0, 1047.0, 0.4, "square", 0.25]])
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.volume_db = -6.0
		add_child(p)
		_players.append(p)


func play(sound: String, pitch := 1.0) -> void:
	if muted or not _streams.has(sound):
		return
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[sound]
	p.pitch_scale = pitch
	p.play()


func _make(segments: Array) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	var phase := 0.0
	var noise_value := 0.0
	for seg in segments:
		var f0: float = seg[0]
		var f1: float = seg[1]
		var n := int(float(seg[2]) * RATE)
		var wave: String = seg[3]
		var vol: float = seg[4]
		for i in n:
			var k := float(i) / float(n)
			var step := lerpf(f0, f1, k) / RATE
			phase += step
			var wrapped := phase >= 1.0
			phase = fmod(phase, 1.0)
			var v := 0.0
			match wave:
				"square":
					v = 1.0 if phase < 0.5 else -1.0
				"saw":
					v = phase * 2.0 - 1.0
				"sine":
					v = sin(phase * TAU)
				"noise":
					# sample-and-hold noise: the frequency sets how often it changes
					if wrapped:
						noise_value = randf_range(-1.0, 1.0)
					v = noise_value
			var attack := minf(1.0, float(i) / (0.004 * RATE))
			samples.append(v * vol * attack * (1.0 - k))
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	return stream
