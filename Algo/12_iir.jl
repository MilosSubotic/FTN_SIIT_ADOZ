#!/usr/bin/env julia

using Plots
using FFTW
using DSP

# Audio: 20Hz - 20kHz
# sample rate: 44.1kHz 48kHz

f_smpl = 48000


p_t_domain = plot(
	title = "Time domain",
	xlabel = "Time [ms]",
	ylabel = "Amp [V]",
	#ylim = [-1.2, 1.2],
	size = (1000, 800),
)


p_f_domain_amp = plot(
	title = "Freq Amplitude",
	xlabel = "Freq [kHz]",
	ylabel = "Amp [V]",
	size = (1000, 800),
)

p_f_domain_amp_dB = plot(
	title = "Freq Amplitude",
	xlabel = "Freq [kHz]",
	ylabel = "Amp [dB]",
	size = (1000, 800),
)

p_f_domain_phs = plot(
	title = "Freq Phase",
	xlabel = "Freq [kHz]",
	ylabel = "Phase [deg]",
	size = (1000, 800),
)

A_to_dB(A) = 20*log10(A)

L = 1024
dirac = zeros(L)
dirac[1] = 1

rf_fft = range(0.0, 0.5, length = L)
f_fft = rf_fft * f_smpl

for	order in [4, 6]

	for f_cut in [5000, 15000] 
		@show f_cut
		rf_cut = f_cut/f_smpl # [rel]
		@show rf_cut

		nf_cut = 2*rf_cut # [rel nyqist]
		@show nf_cut

		resp = Lowpass(nf_cut)
		method = Butterworth(4)
		global filt_coefs
		filt_coefs = digitalfilter(resp, method)


		filt_resp = filt(filt_coefs, dirac)
		
		filt_resp_fft = fft(filt_resp)
		filt_resp_mag = abs.(filt_resp_fft)
		filt_resp_phs = rad2deg.(angle.(filt_resp_fft))


		plot!(
			p_t_domain,
			filt_resp_fft,
			label = "f_cut = $f_cut Hz, order = $order",
		)

		plot!(
			p_f_domain_amp_dB,
			f_fft/1000,
			A_to_dB.(filt_resp_mag),
			label = "f_cut = $f_cut Hz, order = $order",
		)

		plot!(
			p_f_domain_phs,
			f_fft/1000,
			filt_resp_phs,
			label = "f_cut = $f_cut Hz, order = $order",
		)
	end
end
gui(p_t_domain)
#gui(p_f_domain_amp_dB)
#gui(p_f_domain_phs)

