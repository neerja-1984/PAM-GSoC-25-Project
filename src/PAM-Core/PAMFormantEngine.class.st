"
Adapter around PAMFormantDsp (synthesized voice).
"
Class {
	#name : 'PAMFormantEngine',
	#superclass : 'PAMSpeechEngine',
	#instVars : [
		'formantDsp'
	],
	#category : 'PAM-Core-Engine',
	#package : 'PAM-Core',
	#tag : 'Engine'
}

{ #category : 'speaking' }
PAMFormantEngine >> cleanUp [

	formantDsp cleanUp
]

{ #category : 'speaking' }
PAMFormantEngine >> formantDsp [

	^ formantDsp
]

{ #category : 'speaking' }
PAMFormantEngine >> initialize [

	super initialize.
	formantDsp := PAMFormantDsp new
]

{ #category : 'speaking' }
PAMFormantEngine >> sayText: aString asChild: isChild [

	formantDsp sayText: aString asChild: isChild
]
