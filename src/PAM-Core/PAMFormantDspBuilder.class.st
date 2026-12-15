"
## Overview
`PAMFormantDspBuilder` is the *Builder* of the formant DSP graph. It writes the Faust program: a voiced sawtooth buzz plus noise, three parallel band-pass resonators (F1, F2, F3), an amplitude, smoothing on every parameter and a stereo output. `build` compiles it with `DSP create:`.

Parameters (all set through `setValue:parameter:`): `Pitch` `Voiced` `NoiseAmt` `Amp` `F1` `F2` `F3`.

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

	^ 'import("stdfaust.lib");
smSlow(x) = x : si.smooth(ba.tau2pole(0.02));
smFast(x) = x : si.smooth(ba.tau2pole(0.004));
pitch = hslider("Pitch", 120, 40, 600, 0.01) : smSlow;
voiced = hslider("Voiced", 1, 0, 1, 0.001) : smFast;
noiseAmt = hslider("NoiseAmt", 0, 0, 1, 0.001) : smFast;
amp = hslider("Amp", 0, 0, 1, 0.001) : smFast;
f1 = hslider("F1", 500, 100, 9000, 0.1) : smSlow;
f2 = hslider("F2", 1500, 100, 9000, 0.1) : smSlow;
f3 = hslider("F3", 2500, 100, 9000, 0.1) : smSlow;
buzz = os.sawtooth(pitch) * voiced * 0.5;
hiss = no.noise * noiseAmt * 1.5;
formants = (buzz + hiss) <: (fi.resonbp(f1, 6, 1), fi.resonbp(f2, 8, 0.7), fi.resonbp(f3, 10, 0.5)) :> _;
process = formants * amp * 0.8 <: _, _;'
]

{ #category : 'building' }
PAMFormantDspBuilder >> parameterNames [

	^ #( 'Pitch' 'Voiced' 'NoiseAmt' 'Amp' 'F1' 'F2' 'F3' )
]
