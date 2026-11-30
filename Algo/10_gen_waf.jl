#!/usr/bin/env julia

using WAV

t_sig = 5

# Audio: 20Hz - 20kHz
# sample rate: 44.1kHz 48kHz

f_smpl = 48000


T_smpl = 1/f_smpl


t_sig = 0.5

t = collect(0.0:T_smpl:t_sig)


sum = zeros(length(t))

for (f, A) in [
	(1000, 0.5),
	(6000, 0.1),
	(9000, 0.1),
	(12000, 0.1),
]
	y = A .* sin.(2π*t*f)

	global sum
	sum += y
end

wavwrite(
	sum,
	"data/scream.wav",
	Fs=f_smpl
)