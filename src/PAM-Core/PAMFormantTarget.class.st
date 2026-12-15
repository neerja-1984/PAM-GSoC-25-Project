"
## Overview
`PAMFormantTarget` is an immutable value object: the three formant frequencies (Hz) and the amplitude (0..1) a phoneme aims at.

## Usage
```language=Pharo
| a b |
a := PAMFormantTarget f1: 730 f2: 1090 f3: 2440 amp: 0.8.
b := PAMFormantTarget f1: 270 f2: 2290 f3: 3010 amp: 0.8.
a blendTo: b at: 0.5.   ""halfway between the two""
```
"
Class {
	#name : 'PAMFormantTarget',
	#superclass : 'Object',
	#instVars : [
		'f1',
		'f2',
		'f3',
		'amp'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'instance creation' }
PAMFormantTarget class >> f1: a1 f2: a2 f3: a3 amp: anAmp [

	^ self new
		  setF1: a1
		  f2: a2
		  f3: a3
		  amp: anAmp
]

{ #category : 'instance creation' }
PAMFormantTarget class >> silence [
	"A neutral resonance position with no amplitude."

	^ self
		  f1: 500
		  f2: 1500
		  f3: 2500
		  amp: 0
]

{ #category : 'comparing' }
PAMFormantTarget >> = other [

	^ self class = other class and: [ f1 = other f1 and: [ f2 = other f2 and: [ f3 = other f3 and: [ amp = other amp ] ] ] ]
]

{ #category : 'accessing' }
PAMFormantTarget >> amp [

	^ amp
]

{ #category : 'blending' }
PAMFormantTarget >> blendTo: another at: t [
	"Linear interpolation; t = 0 answers the receiver, t = 1 answers another."

	^ self class
		  f1: (self lerp: f1 to: another f1 at: t)
		  f2: (self lerp: f2 to: another f2 at: t)
		  f3: (self lerp: f3 to: another f3 at: t)
		  amp: (self lerp: amp to: another amp at: t)
]

{ #category : 'accessing' }
PAMFormantTarget >> f1 [

	^ f1
]

{ #category : 'accessing' }
PAMFormantTarget >> f2 [

	^ f2
]

{ #category : 'accessing' }
PAMFormantTarget >> f3 [

	^ f3
]

{ #category : 'comparing' }
PAMFormantTarget >> hash [

	^ f1 hash bitXor: (f2 hash bitXor: (f3 hash bitXor: amp hash))
]

{ #category : 'blending' }
PAMFormantTarget >> lerp: a to: b at: t [

	^ a + (b - a * t)
]

{ #category : 'printing' }
PAMFormantTarget >> printOn: aStream [

	aStream nextPutAll: 'F1=' , f1 printString , ' F2=' , f2 printString , ' F3=' , f3 printString , ' amp=' , amp printString
]

{ #category : 'initialization' }
PAMFormantTarget >> setF1: a1 f2: a2 f3: a3 amp: anAmp [

	f1 := a1.
	f2 := a2.
	f3 := a3.
	amp := anAmp
]

{ #category : 'blending' }
PAMFormantTarget >> withAmp: anAmp [

	^ self class
		  f1: f1
		  f2: f2
		  f3: f3
		  amp: anAmp
]
