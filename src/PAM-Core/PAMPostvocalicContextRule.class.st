"
## Overview
Klatt rule: a vowel is longer before a voiced consonant and shorter before a voiceless one, which is a main cue to the voicing of the consonant (`bet` vs `bed`). The factor comes from the *following* phoneme through `PAMPhoneme>>vowelLengtheningFactor` (voiceless stop 0.7, nasal 0.85, voiced stop/fricative 1.2, otherwise 1), so there is no type test here.
"
Class {
	#name : 'PAMPostvocalicContextRule',
	#superclass : 'PAMDurationRule',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'rules' }
PAMPostvocalicContextRule >> factorFor: aPhoneme in: aContext [

	^ aPhoneme isSyllabic
		  ifTrue: [ aContext next vowelLengtheningFactor ]
		  ifFalse: [ 1 ]
]
