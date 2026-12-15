"
## Overview
`PAMLocus` is the *place of articulation* of a consonant, expressed as the F2/F3 the formants appear to start from (or head towards) when the consonant meets a vowel. Listeners identify b/d/g and m/n mostly from these transitions, not from the steady vowel. A locus is a *virtual* target: the glide moves towards it but never fully reaches it.

It is a Value Object and the Strategy for ""where do F2/F3 go for this vowel"": `f2For:` and `f3For:` answer the locus frequency given the neighbouring vowel's `PAMFormantTarget`. This fixed locus ignores the vowel; `PAMVelarLocus` depends on it and `PAMNullLocus` (Null Object) does nothing.

`transition` is the glide time in seconds. `reach` is the fraction (0..1) of the way from the vowel to the locus that the glide covers.

## Usage
```language=Pharo
| locus vowel |
locus := PAMLocus f2: 720 f3: 2100 transition: 0.04.   ""labial""
vowel := PAMFormantTarget f1: 730 f2: 1090 f3: 2440 amp: 0.85.
locus onsetFramesInto: vowel voiced: 1.    ""frames gliding from the locus into the vowel""
locus offsetFramesFrom: vowel voiced: 1.   ""frames gliding from the vowel towards the locus""
```
"
Class {
	#name : 'PAMLocus',
	#superclass : 'Object',
	#instVars : [
		'f2',
		'f3',
		'transition'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'instance creation' }
PAMLocus class >> f2: aF2 f3: aF3 transition: seconds [

	^ self new setF2: aF2 f3: aF3 transition: seconds
]

{ #category : 'instance creation' }
PAMLocus class >> glideStep [
	"Seconds per generated glide frame; equals the default PAMFrameSchedule step so the schedule passes these frames through untouched."

	^ 0.01
]

{ #category : 'instance creation' }
PAMLocus class >> none [
	"Null Object: the locus of a phoneme that has none."

	^ PAMNullLocus new
]

{ #category : 'accessing' }
PAMLocus >> f2 [
	"The fixed locus F2 (Hz). Vowel-dependent loci (PAMVelarLocus) answer f2For:."

	^ f2
]

{ #category : 'accessing' }
PAMLocus >> f2For: aVowelTarget [
	"The F2 (Hz) this consonant glides from/to next to a vowel with aVowelTarget."

	^ f2
]

{ #category : 'accessing' }
PAMLocus >> f3 [

	^ f3
]

{ #category : 'accessing' }
PAMLocus >> f3For: aVowelTarget [

	^ f3
]

{ #category : 'accessing' }
PAMLocus >> glideCount [

	^ (transition / self class glideStep) rounded max: 1
]

{ #category : 'accessing' }
PAMLocus >> hasTransition [

	^ true
]

{ #category : 'accessing' }
PAMLocus >> offsetFramesFrom: aVowelTarget voiced: aVoiced [
	"Frames carrying the formants from aVowelTarget towards this locus; amplitude falls as the tract closes."

	| virtual n |
	virtual := self virtualTargetFor: aVowelTarget.
	n := self glideCount.
	^ (1 to: n) collect: [ :i |
			  | t |
			  t := i / n.
			  PAMFrame
				  duration: self class glideStep
				  target: ((aVowelTarget blendTo: virtual at: t) withAmp: aVowelTarget amp * (1 - (0.5 * t)))
				  voiced: aVoiced
				  noise: 0 ]
]

{ #category : 'accessing' }
PAMLocus >> onsetFramesInto: aVowelTarget voiced: aVoiced [
	"Frames carrying the formants from this locus into aVowelTarget; amplitude rises as the vowel takes over."

	| virtual n |
	virtual := self virtualTargetFor: aVowelTarget.
	n := self glideCount.
	^ (0 to: n - 1) collect: [ :i |
			  | t |
			  t := i / n.
			  PAMFrame
				  duration: self class glideStep
				  target: ((virtual blendTo: aVowelTarget at: t) withAmp: aVowelTarget amp * (0.5 + (0.5 * t)))
				  voiced: aVoiced
				  noise: 0 ]
]

{ #category : 'accessing' }
PAMLocus >> printOn: aStream [

	aStream nextPutAll: self class name , ' F2=' , f2 printString , ' F3=' , f3 printString , ' ' , transition printString , 's'
]

{ #category : 'accessing' }
PAMLocus >> reach [
	"Fraction of the way from the vowel to the locus that a glide covers. The locus is virtual, so it is not fully reached."

	^ 0.7
]

{ #category : 'accessing' }
PAMLocus >> setF2: aF2 f3: aF3 transition: seconds [

	f2 := aF2.
	f3 := aF3.
	transition := seconds
]

{ #category : 'accessing' }
PAMLocus >> targetFor: aVowelTarget [
	"The virtual locus target: low F1 (a closed vocal tract), the locus F2/F3, the vowel's amplitude."

	^ PAMFormantTarget
		  f1: (aVowelTarget f1 * 0.5 max: 200)
		  f2: (self f2For: aVowelTarget)
		  f3: (self f3For: aVowelTarget)
		  amp: aVowelTarget amp
]

{ #category : 'accessing' }
PAMLocus >> transition [

	^ transition
]

{ #category : 'accessing' }
PAMLocus >> virtualTargetFor: aVowelTarget [
	"Where the formants head to next to this consonant: the vowel pulled `reach` of the way towards the locus."

	^ aVowelTarget blendTo: (self targetFor: aVowelTarget) at: self reach
]
