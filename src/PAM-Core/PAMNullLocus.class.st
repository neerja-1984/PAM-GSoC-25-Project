"
## Overview
Null Object for phonemes that have no locus (vowels, glides, h, silence...). `hasTransition` is false and both glide frame sequences are empty, so callers never test for nil.

## Usage
```language=Pharo
PAMLocus none hasTransition.   ""false""
```
"
Class {
	#name : 'PAMNullLocus',
	#superclass : 'PAMLocus',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'accessing' }
PAMNullLocus >> hasTransition [

	^ false
]

{ #category : 'accessing' }
PAMNullLocus >> offsetFramesFrom: aVowelTarget voiced: aVoiced [

	^ #(  )
]

{ #category : 'accessing' }
PAMNullLocus >> onsetFramesInto: aVowelTarget voiced: aVoiced [

	^ #(  )
]

{ #category : 'accessing' }
PAMNullLocus >> transition [

	^ 0
]

{ #category : 'accessing' }
PAMNullLocus >> virtualTargetFor: aVowelTarget [

	^ aVowelTarget
]
