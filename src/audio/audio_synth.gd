class_name AudioSynth
extends RefCounted
## Placeholder sound synthesis (audio.md rule 12: placeholder tracks swapped later by file).
## Turns a data recipe into an [AudioStreamWAV] (16-bit mono). Pure functions; safe on a worker.
##
## Recipe kinds:
##   tone  {freq, freq_end?, dur, wave?, attack?, decay?, vol?, vibrato?}
##   noise {dur, smooth?, attack?, decay?, vol?, tremolo_hz?}
##   seq   {notes: [[freq_or_0, dur], ...], wave?, vol?, decay?}
##   mix   {layers: [recipe, ...]}
##   bed   {dur, smooth?, vol?, chirps?: {freq, rate_hz, vol}}  (looped)

const RATE := 22050


## Builds a stream from [param recipe]; [param loop] sets a forward loop over the whole buffer.
static func build(recipe: Dictionary, loop: bool = false, seed: int = 1) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var samples := render(recipe, rng)
	if loop:
		_crossfade_loop(samples)
	return to_stream(samples, loop)


static func to_stream(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = bytes
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = samples.size()
	return s


static func render(r: Dictionary, rng: RandomNumberGenerator) -> PackedFloat32Array:
	match String(r.get("kind", "tone")):
		"tone":
			return _tone(r)
		"noise":
			return _noise(r, rng)
		"seq":
			return _seq(r)
		"mix":
			return _mix(r, rng)
		"bed":
			return _bed(r, rng)
		"music":
			return _music(r, rng)
	return PackedFloat32Array()


static func _env(i: int, n: int, attack: float, decay: float) -> float:
	var t := float(i) / RATE
	var total := float(n) / RATE
	var a := 1.0 if attack <= 0.0 else minf(1.0, t / attack)
	var d := 1.0 if decay <= 0.0 else minf(1.0, (total - t) / decay)
	return a * maxf(0.0, d)


static func _wave(kind: String, phase: float) -> float:
	var p := fposmod(phase, 1.0)
	match kind:
		"square":
			return 1.0 if p < 0.5 else -1.0
		"tri":
			return 4.0 * absf(p - 0.5) - 1.0
		"saw":
			return 2.0 * p - 1.0
	return sin(TAU * p)


static func _tone(r: Dictionary) -> PackedFloat32Array:
	var n := int(float(r.get("dur", 0.2)) * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var f0 := float(r.get("freq", 440.0))
	var f1 := float(r.get("freq_end", f0))
	var wave := String(r.get("wave", "sine"))
	var vol := float(r.get("vol", 0.5))
	var vib := float(r.get("vibrato", 0.0))
	var att := float(r.get("attack", 0.005))
	var dec := float(r.get("decay", 0.08))
	var phase := 0.0
	for i in n:
		var k := float(i) / maxf(1.0, n - 1.0)
		var f := lerpf(f0, f1, k) * (1.0 + vib * sin(TAU * 6.0 * float(i) / RATE))
		phase += f / RATE
		out[i] = _wave(wave, phase) * vol * _env(i, n, att, dec)
	return out


static func _noise(r: Dictionary, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(float(r.get("dur", 0.2)) * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var smooth := clampf(float(r.get("smooth", 0.0)), 0.0, 0.995)
	var vol := float(r.get("vol", 0.4))
	var trem := float(r.get("tremolo_hz", 0.0))
	var att := float(r.get("attack", 0.005))
	var dec := float(r.get("decay", 0.08))
	var y := 0.0
	for i in n:
		y = y * smooth + rng.randf_range(-1.0, 1.0) * (1.0 - smooth)
		var g := 1.0 if trem <= 0.0 else 0.6 + 0.4 * sin(TAU * trem * float(i) / RATE)
		out[i] = y * vol * g * _env(i, n, att, dec) * (1.0 + smooth * 6.0)
	return out


static func _seq(r: Dictionary) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for note: Array in r.get("notes", []):
		var part := _tone({"freq": float(note[0]), "dur": float(note[1]), "wave": r.get("wave", "square"),
			"vol": 0.0 if float(note[0]) <= 0.0 else float(r.get("vol", 0.3)), "decay": float(r.get("decay", 0.05)), "attack": 0.004})
		out.append_array(part)
	return out


static func _mix(r: Dictionary, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for layer: Dictionary in r.get("layers", []):
		var s := render(layer, rng)
		var off := int(float(layer.get("at", 0.0)) * RATE)
		if out.size() < s.size() + off:
			out.resize(s.size() + off)
		for i in s.size():
			out[i + off] += s[i]
	return out


## A looping ambience bed: smoothed noise (wind / water) plus optional chirps (birds, crickets).
static func _bed(r: Dictionary, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var dur := float(r.get("dur", 6.0))
	var base := _noise({"dur": dur, "smooth": r.get("smooth", 0.97), "vol": r.get("vol", 0.12), "tremolo_hz": r.get("swell_hz", 0.15), "attack": 0.0, "decay": 0.0}, rng)
	var ch: Dictionary = r.get("chirps", {})
	if not ch.is_empty():
		var rate := float(ch.get("rate_hz", 2.0))
		var count := int(dur * rate)
		for c in count:
			var at := int(rng.randf_range(0.0, dur - 0.3) * RATE)
			var f := float(ch.get("freq", 4000.0)) * rng.randf_range(0.9, 1.1)
			var chirp := _tone({"freq": f, "freq_end": f * float(ch.get("glide", 1.0)), "dur": float(ch.get("dur", 0.06)), "vol": float(ch.get("vol", 0.05)), "attack": 0.005, "decay": 0.03})
			for i in chirp.size():
				if at + i < base.size():
					base[at + i] += chirp[i]
	return base


## Placeholder area soundtrack: a slow chord loop with a plucked melody (rule 12).
static func _music(r: Dictionary, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var bpm := float(r.get("bpm", 76.0))
	var beat := 60.0 / bpm
	var chords: Array = r.get("chords", [[220.0, 277.18, 329.63], [196.0, 246.94, 293.66], [174.61, 220.0, 261.63], [196.0, 246.94, 293.66]])
	var beats_per_chord := 4
	var n := int(chords.size() * beats_per_chord * beat * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var vol := float(r.get("vol", 0.18))
	for ci in chords.size():
		var start := int(ci * beats_per_chord * beat * RATE)
		var len := int(beats_per_chord * beat * RATE)
		for f: float in chords[ci]:
			var pad := _tone({"freq": f * 0.5, "dur": float(len) / RATE, "wave": "tri", "vol": vol * 0.35, "attack": 0.4, "decay": 0.5})
			for i in pad.size():
				if start + i < n:
					out[start + i] += pad[i]
		for b in beats_per_chord * 2:
			if rng.randf() < 0.55:
				var f2: float = chords[ci][rng.randi_range(0, chords[ci].size() - 1)] * (2.0 if rng.randf() < 0.5 else 1.0)
				var pluck := _tone({"freq": f2, "dur": beat * 0.5, "wave": String(r.get("lead", "sine")), "vol": vol * 0.5, "attack": 0.003, "decay": beat * 0.45})
				var at := start + int(b * beat * 0.5 * RATE)
				for i in pluck.size():
					if at + i < n:
						out[at + i] += pluck[i]
	return out


## Smooths the loop seam: the last 50 ms fade into the first.
static func _crossfade_loop(s: PackedFloat32Array) -> void:
	var m := mini(int(0.05 * RATE), s.size() / 4)
	for i in m:
		var k := float(i) / m
		var end_i := s.size() - m + i
		s[end_i] = s[end_i] * (1.0 - k) + s[i] * k
