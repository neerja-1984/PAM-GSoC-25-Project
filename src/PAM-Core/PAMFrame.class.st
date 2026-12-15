"
## Overview
`PAMFrame` is an immutable value object and the *Command* of the formant pipeline: a `PAMFormantTarget` held for `duration` seconds, with a `voiced` buzz level, a `noise` level (frication/burst noise made at a constriction), an `aspiration` level (glottal noise shaped by the formants) and a `pitchRatio` (multiplier on the speaker pitch). All levels are 0..1 except `pitchRatio`, which is 1 for no change.

`applyTo:` writes it into a formant DSP; `applyTo:pitch:` also sets the pitch.

## Usage
```language=Pharo
| frame |
frame := PAMFrame duration: 0.1 target: (PAMFormantTarget f1: 730 f2: 1090 f3: 2440 amp: 0.8) voiced: 1 noise: 0.
frame blendTo: (PAMFrame silenceFor: 0.1) at: 0.3.
(frame withAspiration: 0.5) withPitchRatio: 0.9.
```
"
Class {
	#name : 'PAMFrame',
	#superclass : 'Object',
	#instVars : [
		'duration',
		'target',
		'voiced',
		'noise',
		'aspiration',
		'pitchRatio'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'instance creation' }
PAMFrame class >> duration: seconds target: aTarget voiced: aVoiced noise: aNoise [

	^ self new
		  setDuration: seconds
		  target: aTarget
		  voiced: aVoiced
		  noise: aNoise
]

{ #category : 'instance creation' }
PAMFrame class >> silenceFor: seconds [

	^ self
		  duration: seconds
		  target: PAMFormantTarget silence
		  voiced: 0
		  noise: 0
]

{ #category : 'comparing' }
PAMFrame >> = other [

	^ self class = other class and: [
			  duration = other duration and: [
					  target = other target and: [
						  voiced = other voiced and: [
							  noise = other noise and: [ aspiration = other aspiration and: [ pitchRatio = other pitchRatio ] ] ] ] ] ]
]

{ #category : 'applying' }
PAMFrame >> applyTo: aDsp [
	"Command: write this frame into a formant DSP (see PAMFormantDsp). The pitch is not touched, see applyTo:pitch:. The frication filter has its own frequency, written only while there is hiss, so it never sweeps between a vowel's F2 and the hiss band."

	aDsp setValue: target f1 parameter: 'F1'.
	aDsp setValue: target f2 parameter: 'F2'.
	aDsp setValue: target f3 parameter: 'F3'.
	noise > 0.05 ifTrue: [ aDsp setValue: target f2 parameter: 'FricF' ].
	aDsp setValue: target amp parameter: 'Amp'.
	aDsp setValue: voiced parameter: 'Voiced'.
	aDsp setValue: noise parameter: 'NoiseAmt'.
	aDsp setValue: aspiration parameter: 'Aspiration'
]

{ #category : 'applying' }
PAMFrame >> applyTo: aDsp pitch: basePitch [
	"As applyTo:, and also sets the pitch to basePitch times this frame's pitchRatio."

	self applyTo: aDsp.
	aDsp setValue: basePitch * pitchRatio parameter: 'Pitch'
]

{ #category : 'accessing' }
PAMFrame >> aspiration [
	"Glottal noise (0..1) injected before the formant filters, so it is shaped by them. Distinct from noise, which is frication/burst noise made at a constriction."

	^ aspiration
]

{ #category : 'blending' }
PAMFrame >> blendTo: another at: t [
	"Linear interpolation of target, voiced, noise, aspiration and pitch ratio; the duration is the receiver's. Noisy frames do not glide: sliding formants under hiss sound like a filter sweep, so the formants jump to (or stay at) the noisy frame's own values while amplitude, voicing and noise still fade smoothly."

	| blended noisyTarget |
	blended := target blendTo: another target at: t.
	noisyTarget := self isNoisy
		               ifTrue: [ target ]
		               ifFalse: [
				               another isNoisy
					               ifTrue: [ another target ]
					               ifFalse: [ nil ] ].
	noisyTarget ifNotNil: [ blended := noisyTarget withAmp: blended amp ].
	^ (self class
		   duration: duration
		   target: blended
		   voiced: voiced + (another voiced - voiced * t)
		   noise: noise + (another noise - noise * t))
		  setAspiration: aspiration + (another aspiration - aspiration * t);
		  setPitchRatio: pitchRatio + (another pitchRatio - pitchRatio * t);
		  yourself
]

{ #category : 'accessing' }
PAMFrame >> duration [

	^ duration
]

{ #category : 'comparing' }
PAMFrame >> hash [

	^ duration hash bitXor:
		  (target hash bitXor: (voiced hash bitXor: (noise hash bitXor: (aspiration hash bitXor: pitchRatio hash))))
]

{ #category : 'blending' }
PAMFrame >> isNoisy [
	"Frication or a burst: noise dominates the frame."

	^ noise >= 0.5
]

{ #category : 'accessing' }
PAMFrame >> noise [

	^ noise
]

{ #category : 'accessing' }
PAMFrame >> pitchRatio [
	"Multiplier on the speaker's base pitch for this frame: 1 = no change (the pitch contour, see PAMPitchContour)."

	^ pitchRatio
]

{ #category : 'printing' }
PAMFrame >> printOn: aStream [

	aStream nextPutAll:
		'Frame ' , duration printString , 's [' , target printString , '] voiced=' , voiced printString , ' noise=' , noise printString
		, ' aspiration=' , aspiration printString , ' pitch x' , pitchRatio printString
]

{ #category : 'initialization' }
PAMFrame >> setAspiration: aLevel [

	aspiration := aLevel
]

{ #category : 'initialization' }
PAMFrame >> setDuration: seconds [

	duration := seconds
]

{ #category : 'initialization' }
PAMFrame >> setDuration: seconds target: aTarget voiced: aVoiced noise: aNoise [

	duration := seconds.
	target := aTarget.
	voiced := aVoiced.
	noise := aNoise.
	aspiration := 0.
	pitchRatio := 1
]

{ #category : 'initialization' }
PAMFrame >> setPitchRatio: aRatio [

	pitchRatio := aRatio
]

{ #category : 'initialization' }
PAMFrame >> setTarget: aTarget [

	target := aTarget
]

{ #category : 'accessing' }
PAMFrame >> target [

	^ target
]

{ #category : 'accessing' }
PAMFrame >> voiced [

	^ voiced
]

{ #category : 'blending' }
PAMFrame >> withAmpFactor: aFactor [

	^ self copy setTarget: (target withAmp: target amp * aFactor)
]

{ #category : 'blending' }
PAMFrame >> withAspiration: aLevel [

	^ self copy setAspiration: aLevel
]

{ #category : 'blending' }
PAMFrame >> withDuration: seconds [

	^ self copy setDuration: seconds
]

{ #category : 'blending' }
PAMFrame >> withPitchRatio: aRatio [

	^ self copy setPitchRatio: aRatio
]
