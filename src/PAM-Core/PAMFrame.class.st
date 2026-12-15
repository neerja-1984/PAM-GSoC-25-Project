"
## Overview
`PAMFrame` is an immutable value object and the *Command* of the formant pipeline: a `PAMFormantTarget` held for `duration` seconds, with a `voiced` buzz level and a `noise` level (both 0..1). `applyTo:` writes it into a formant DSP.

## Usage
```language=Pharo
| frame |
frame := PAMFrame duration: 0.1 target: (PAMFormantTarget f1: 730 f2: 1090 f3: 2440 amp: 0.8) voiced: 1 noise: 0.
frame blendTo: (PAMFrame silenceFor: 0.1) at: 0.3.
```
"
Class {
	#name : 'PAMFrame',
	#superclass : 'Object',
	#instVars : [
		'duration',
		'target',
		'voiced',
		'noise'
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
		  duration = other duration and: [ target = other target and: [ voiced = other voiced and: [ noise = other noise ] ] ] ]
]

{ #category : 'applying' }
PAMFrame >> applyTo: aDsp [
	"Command: write this frame into a formant DSP (see PAMFormantDsp)."

	aDsp setValue: target f1 parameter: 'F1'.
	aDsp setValue: target f2 parameter: 'F2'.
	aDsp setValue: target f3 parameter: 'F3'.
	aDsp setValue: target amp parameter: 'Amp'.
	aDsp setValue: voiced parameter: 'Voiced'.
	aDsp setValue: noise parameter: 'NoiseAmt'
]

{ #category : 'blending' }
PAMFrame >> blendTo: another at: t [
	"Linear interpolation of target, voiced and noise; the duration is the receiver's. Noisy frames do not glide: sliding formants under hiss sound like a filter sweep, so the formants jump to (or stay at) the noisy frame's own values while amplitude, voicing and noise still fade smoothly."

	| blended noisyTarget |
	blended := target blendTo: another target at: t.
	noisyTarget := self isNoisy
		               ifTrue: [ target ]
		               ifFalse: [
				               another isNoisy
					               ifTrue: [ another target ]
					               ifFalse: [ nil ] ].
	noisyTarget ifNotNil: [ blended := noisyTarget withAmp: blended amp ].
	^ self class
		  duration: duration
		  target: blended
		  voiced: voiced + (another voiced - voiced * t)
		  noise: noise + (another noise - noise * t)
]

{ #category : 'accessing' }
PAMFrame >> duration [

	^ duration
]

{ #category : 'comparing' }
PAMFrame >> hash [

	^ duration hash bitXor: (target hash bitXor: (voiced hash bitXor: noise hash))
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

{ #category : 'printing' }
PAMFrame >> printOn: aStream [

	aStream nextPutAll:
		'Frame ' , duration printString , 's [' , target printString , '] voiced=' , voiced printString , ' noise=' , noise printString
]

{ #category : 'initialization' }
PAMFrame >> setDuration: seconds target: aTarget voiced: aVoiced noise: aNoise [

	duration := seconds.
	target := aTarget.
	voiced := aVoiced.
	noise := aNoise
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

	^ self class
		  duration: duration
		  target: (target withAmp: target amp * aFactor)
		  voiced: voiced
		  noise: noise
]

{ #category : 'blending' }
PAMFrame >> withDuration: seconds [

	^ self class
		  duration: seconds
		  target: target
		  voiced: voiced
		  noise: noise
]
