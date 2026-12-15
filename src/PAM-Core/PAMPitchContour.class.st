"
## Overview
Strategy that turns stress and position into a pitch multiplier (`PAMFrame>>pitchRatio`). A flat voice is much harder to follow, so three simple rules are applied:

- **declination**: pitch falls steadily across the utterance (default 18% from start to end)
- **accent**: a stressed syllable (stress above neutral) is raised (default +12%)
- **final fall**: during the clause-final syllable pitch falls further (default 25%), marking the end

`ratioAt: fraction context: aContext finalProgress: progress` answers the multiplier at `fraction` (0..1) of the utterance. `progress` (0..1) is how far into the final syllable it is, 0 elsewhere.

`PAMFlatPitchContour` is the Null Object: always 1.

## Usage
```language=Pharo
PAMPitchContour default ratioAt: 0.5 context: PAMPhonemeContext alone finalProgress: 0.
```
"
Class {
	#name : 'PAMPitchContour',
	#superclass : 'Object',
	#instVars : [
		'declination',
		'accent',
		'finalFall'
	],
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'instance creation' }
PAMPitchContour class >> declination: aDeclination accent: anAccent finalFall: aFall [

	^ self new setDeclination: aDeclination accent: anAccent finalFall: aFall
]

{ #category : 'instance creation' }
PAMPitchContour class >> default [

	^ self declination: 0.12 accent: 0.12 finalFall: 0.18
]

{ #category : 'instance creation' }
PAMPitchContour class >> flat [
	"Null Object: constant pitch."

	^ PAMFlatPitchContour new
]

{ #category : 'contour' }
PAMPitchContour >> ratioAt: fraction context: aContext finalProgress: progress [
	"Pitch multiplier at fraction (0..1) of the utterance; progress (0..1) is the position within the clause-final syllable, 0 elsewhere."

	| ratio |
	ratio := 1 - (declination * fraction).
	aContext isStressed ifTrue: [ ratio := ratio * (1 + accent) ].
	^ ratio * (1 - (finalFall * progress))
]

{ #category : 'contour' }
PAMPitchContour >> setDeclination: aDeclination accent: anAccent finalFall: aFall [

	declination := aDeclination.
	accent := anAccent.
	finalFall := aFall
]
