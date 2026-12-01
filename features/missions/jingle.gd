class_name MissionJingle
extends RefCounted
## A short "mission passed" fanfare, synthesised at load time.
##
## The web version plays yekm_gta_sa.ogg, a cover of the GTA San Andreas theme,
## which cannot be shipped with the game; this is an original rising arpeggio
## ending on a held major chord.

const RATE := 22050

## Notes as [frequency in Hz, start in s, length in s].
const NOTES := [
	[523.25, 0.00, 0.14], [659.25, 0.12, 0.14], [783.99, 0.24, 0.14], [1046.5, 0.36, 0.22],
	[783.99, 0.56, 0.10], [1046.5, 0.66, 0.90],
	[659.25, 0.66, 0.90], [523.25, 0.66, 0.90],
]


static func make() -> AudioStreamWAV:
	var length := 1.7
	var samples := PackedFloat32Array()
	samples.resize(int(length * RATE))
	for note in NOTES:
		var freq: float = note[0]
		var start := int(note[1] * RATE)
		var count := int(note[2] * RATE)
		for i in count:
			var t := float(i) / RATE
			var env := minf(1.0, t / 0.01) * exp(-3.0 * t / note[2])
			# A square-ish tone (fundamental plus odd harmonics) for a chiptune feel.
			var s := sin(TAU * freq * t) + sin(TAU * freq * 3.0 * t) / 3.0 + sin(TAU * freq * 5.0 * t) / 5.0
			if start + i < samples.size():
				samples[start + i] += s * env * 0.22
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
