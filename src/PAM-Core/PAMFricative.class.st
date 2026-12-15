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
	"Attack, steady hiss, decay: no hard edges on the noise (tames 's')."

	| attack decay steady |
	attack := duration * 0.2.
	decay := duration * 0.3.
	steady := duration - attack - decay.
	^ {
		  ((self steadyFrame withDuration: attack) withAmpFactor: 0.4).
		  (self steadyFrame withDuration: steady).
		  ((self steadyFrame withDuration: decay) withAmpFactor: 0.35) }
]

{ #category : 'testing' }
PAMFricative >> vowelLengtheningFactor [

	^ voiced = 0
		  ifTrue: [ 1 ]
		  ifFalse: [ 1.2 ]
]
