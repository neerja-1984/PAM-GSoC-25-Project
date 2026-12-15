"
## Overview
`PAMFormantDspBuilder` is the *Builder* of the formant DSP graph. It writes the Faust program, a Klatt-style cascade synthesizer:

- **glottal source**: a Rosenberg pulse (open phase 42%, closing 12% of the period), differentiated to include lip radiation, with 0.6% jitter. Not a sawtooth.
- **aspiration**: noise added *before* the cascade (parameter `Aspiration`), so the formants shape it
- **cascade**: F1, F2, F3 (parameters) then fixed F4 = 3300 and F5 = 3750 Hz, as low-pass resonators with fixed bandwidths (80, 110, 170, 250, 300 Hz)
- **frication**: noise through a band-pass at F2 in parallel (`NoiseAmt`): fricatives and bursts
- level compensation by F1, amplitude, a `tanh` soft limiter, parameter smoothing, stereo output

Parameters (all set through `setValue:parameter:`): `Pitch` `Voiced` `NoiseAmt` `Aspiration` `Amp` `F1` `F2` `F3`.

The output gain was calibrated by simulating the source and cascade numerically (vowel RMS about 0.2 before the limiter), not by ear.

## Usage
```language=Pharo
PAMFormantDspBuilder new faustSource.
PAMFormantDspBuilder new build.   ""a started DSP; the caller must stop and destroy it""
```
"
Class {
	#name : 'PAMFormantDspBuilder',
	#superclass : 'Object',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'building' }
PAMFormantDspBuilder >> build [
	"Compile, initialise and start the DSP. The caller owns it: stop, then destroy."

	| dsp |
	dsp := DSP create: self faustSource.
	dsp init.
	dsp start.
	^ dsp
]

{ #category : 'building' }
PAMFormantDspBuilder >> faustSource [
	"Klatt-style cascade formant synthesizer:
	- glottal source: Rosenberg pulse, differentiated (lip radiation), with slight jitter
	- aspiration noise is added before the cascade, so the formants shape it
	- F1-F3 follow the parameters, F4 and F5 are fixed (Klatt 1980); bandwidths are fixed
	- frication noise runs in parallel through a band-pass at F2 (fricatives, bursts)
	Output level calibrated by simulation (vowel RMS ~0.2); a soft limiter guards the peaks. Resonator Q is capped at 6 and the voiced path is attenuated when F1 is high (stop bursts, fricatives): without it a /d/ release rang 7x louder than a vowel."

	^ 'import("stdfaust.lib");
smPitch(x) = x : si.smooth(ba.tau2pole(0.02));
smForm(x) = x : si.smooth(ba.tau2pole(0.012));
smFast(x) = x : si.smooth(ba.tau2pole(0.004));
pitch = hslider("Pitch", 120, 40, 600, 0.01) : smPitch;
voiced = hslider("Voiced", 1, 0, 1, 0.001) : smFast;
noiseAmt = hslider("NoiseAmt", 0, 0, 1, 0.001) : smFast;
aspAmt = hslider("Aspiration", 0, 0, 1, 0.001) : smFast;
amp = hslider("Amp", 0, 0, 1, 0.001) : smFast;
f1 = hslider("F1", 500, 100, 9000, 0.1) : smForm;
f2 = hslider("F2", 1500, 100, 9000, 0.1) : smForm;
f3 = hslider("F3", 2500, 100, 9000, 0.1) : smForm;
fricF = hslider("FricF", 5500, 800, 9000, 1) : smFast;
f0 = pitch * (1 + 0.006 * no.lfnoise(9));
phase = os.lf_sawpos(f0);
openQ = 0.42;
closeQ = 0.12;
pulse(p) = ba.if(p < openQ, 0.5 * (1 - cos(ma.PI * p / openQ)), ba.if(p < openQ + closeQ, cos(0.5 * ma.PI * (p - openQ) / closeQ), 0));
diff(x) = x - x@1;
glottal = diff(pulse(phase)) * (closeQ * ma.SR / pitch) * (2 / ma.PI);
res(f, bw) = fi.resonlp(f, min(6, max(0.7, f / bw)), 1);
cascade = res(f1, 80) : res(f2, 110) : res(f3, 170) : res(3300, 250) : res(3750, 300);
excitation = glottal * voiced + no.noise * aspAmt * 0.5 + no.noise * voiced * 0.01;
voice = excitation : cascade : *(0.35 * sqrt(500 / max(200, f1)) * min(1, 1000 / f1));
fricHP = min(8000, max(1200, fricF * 0.7));
fricLP = min(11000, max(3000, fricF * 1.8));
pulseMod = 1 - (voiced * 0.6 * (0.5 + 0.5 * cos(2 * ma.PI * phase)));
frication = no.noise * noiseAmt * 2.2 : fi.highpass(4, fricHP) : fi.lowpass(2, fricLP) : *(pulseMod);
voiceBar = glottal * voiced * noiseAmt : fi.lowpass(2, 700) : *(0.5);
process = (voice + frication + voiceBar) * amp : ma.tanh <: _, _;'
]

{ #category : 'building' }
PAMFormantDspBuilder >> parameterNames [

	^ #( 'Pitch' 'Voiced' 'NoiseAmt' 'Aspiration' 'Amp' 'F1' 'F2' 'F3' 'FricF' )
]
