"
## Overview
Klatt rule: a consonant next to another consonant (a cluster, as in `str`, `lk`) is shortened (factor 0.8) so clusters do not drag.
"
Class {
	#name : 'PAMClusterShortening',
	#superclass : 'PAMDurationRule',
	#category : 'PAM-Core-Formant',
	#package : 'PAM-Core',
	#tag : 'Formant'
}

{ #category : 'rules' }
PAMClusterShortening >> factorFor: aPhoneme in: aContext [

	^ (aPhoneme isConsonantal and: [ aContext previous isConsonantal or: [ aContext next isConsonantal ] ])
		  ifTrue: [ self shortening ]
		  ifFalse: [ 1 ]
]

{ #category : 'rules' }
PAMClusterShortening >> shortening [

	^ 0.8
]
