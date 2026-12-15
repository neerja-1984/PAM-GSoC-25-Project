"
## Overview
`PAMFricative` is noise shaped by its formant target. Voiced fricatives (z ʒ v ð) add the buzz.
"
Class {
	#name : 'PAMFricative',
	#superclass : 'PAMPhoneme',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'as yet unclassified' }
PAMFricative >> bodyFrames [
	"Short attack and decay, steady hiss in between: SAM's sibilants are near rectangular bursts."

	| attack decay steady |
	attack := duration * 0.12.
	decay := duration * 0.15.
	steady := duration - attack - decay.
	^ {
		  ((self steadyFrame withDuration: attack) withAmpFactor: 0.7).
		  (self steadyFrame withDuration: steady).
		  ((self steadyFrame withDuration: decay) withAmpFactor: 0.6) }
]

{ #category : 'testing' }
PAMFricative >> vowelLengtheningFactor [

	^ voiced = 0
		  ifTrue: [ 1 ]
		  ifFalse: [ 1.2 ]
]
