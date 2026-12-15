"
## Overview
Locus of k, g and ŋ. Velar consonants have no single locus: F2 and F3 converge (the ""velar pinch"") at a frequency that depends on the vowel. Before a front vowel (F2 >= 1500 Hz) they start high and close together, before a back vowel they start low.

Strategy variant of `PAMLocus`: only `f2For:` and `f3For:` differ.

## Usage
```language=Pharo
(PAMVelarLocus transition: 0.05) f2For: (PAMFormantTarget f1: 270 f2: 2290 f3: 3010 amp: 0.8).   ""2200""
```
"
Class {
	#name : 'PAMVelarLocus',
	#superclass : 'PAMLocus',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'instance creation' }
PAMVelarLocus class >> transition: seconds [

	^ self f2: 0 f3: 0 transition: seconds
]

{ #category : 'accessing' }
PAMVelarLocus >> f2For: aVowelTarget [
	"Front vowel: start high; back vowel: start low."

	^ aVowelTarget f2 >= 1500
		  ifTrue: [ 2200 ]
		  ifFalse: [ 1300 ]
]

{ #category : 'accessing' }
PAMVelarLocus >> f3For: aVowelTarget [

	^ aVowelTarget f2 >= 1500
		  ifTrue: [ 2700 ]
		  ifFalse: [ 2400 ]
]
