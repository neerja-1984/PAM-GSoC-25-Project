"
Adapter interface: sample-based and formant voices answer the same sayText:asChild: / cleanUp protocol.
"
Class {
	#name : 'PAMSpeechEngine',
	#superclass : 'Object',
	#category : 'PAM-Core-Engine',
	#package : 'PAM-Core',
	#tag : 'Engine'
}

{ #category : 'speaking' }
PAMSpeechEngine >> cleanUp [

	self subclassResponsibility
]

{ #category : 'speaking' }
PAMSpeechEngine >> sayText: aString [

	self sayText: aString asChild: false
]

{ #category : 'speaking' }
PAMSpeechEngine >> sayText: aString asChild: isChild [

	self subclassResponsibility
]
